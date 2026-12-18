function results = test_dft()
% TEST_DFT  Spec tests for docs/7 - Signal Processing.md, Sections 2.1, 3-5.
%
% Interface under test:
%   [X, info] = discrete_fourier_transform(x, fs)
% info fields: method, samples, sampling_frequency, frequencies,
%              single_sided_frequencies, amplitude_spectrum, status

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Signal Processing / Discrete Fourier Transform (TRD Section 2.1)");

    base_hint = ["Implement [X, info] = discrete_fourier_transform(x, fs) in " ...
        "src/signal_processing/discrete_fourier_transform.m per docs/7 " ...
        "Signal Processing.md sections 2.1 and 3. Use the direct O(N^2) DFT " ...
        "definition (not fft as the primary computation), validate inputs, " ...
        "and report frequencies plus the normalised single-sided amplitude " ...
        "spectrum."];

    tf_run_test("matches fft for a real signal", base_hint, @case_matches_fft);
    tf_run_test("DC signal concentrates energy in bin 0", base_hint, @case_dc_signal);
    tf_run_test("unit impulse has flat magnitude spectrum", base_hint, @case_unit_impulse);
    tf_run_test("sinusoid peak at the expected bin", base_hint, @case_sinusoid_peak);
    tf_run_test("single-sided amplitude spectrum normalisation", base_hint, @case_single_sided);
    tf_run_test("frequency axis is k*fs/N", base_hint, @case_frequency_axis);
    tf_run_test("output orientation matches input", base_hint, @case_orientation);
    tf_run_test("info structure fields", base_hint, @case_info_structure);
    tf_run_test("empty input rejected", base_hint, @case_empty_input);
    tf_run_test("matrix input rejected", base_hint, @case_matrix_input);
    tf_run_test("non-finite samples rejected", base_hint, @case_nonfinite_samples);
    tf_run_test("invalid sampling frequency rejected", base_hint, @case_invalid_fs);
    tf_run_test("complex input rejected", base_hint, @case_complex_input);

    results = tf_summary("Signal Processing / Discrete Fourier Transform");
end

function case_matches_fft()
    rng(0);
    x = randn(32, 1);
    fs = 1000;
    [X, ~] = discrete_fourier_transform(x, fs);
    tf_close(X, fft(x), 1e-10, "direct DFT matches the reference FFT");
end

function case_dc_signal()
    x = ones(16, 1) * 3;
    [X, info] = discrete_fourier_transform(x, 1);
    tf_close(X(1), 48, 1e-12, "DC bin equals N*3");
    tf_check(max(abs(X(2:end))) < 1e-10, "non-DC bins are zero for a DC signal", ...
        sprintf("Expected all non-DC bins ~0; max |X| = %.3e.", max(abs(X(2:end)))));
end

function case_unit_impulse()
    x = zeros(16, 1);
    x(1) = 1;
    [X, ~] = discrete_fourier_transform(x, 1);
    tf_check(max(abs(abs(X) - 1)) < 1e-12, "impulse has unit magnitude at all bins", ...
        "An impulse's DFT has magnitude 1 at every frequency bin.");
end

function case_sinusoid_peak()
    fs = 1000;
    N = 64;
    t = (0:N-1)' / fs;
    f0 = 62.5;   % exactly bin 4 for N=64, fs=1000
    x = sin(2 * pi * f0 * t);
    [X, info] = discrete_fourier_transform(x, fs);
    amps = info.amplitude_spectrum;
    [~, peak_bin] = max(amps);
    tf_check(peak_bin == 5, "sinusoid peak at bin 4 (1-based index 5)", ...
        sprintf("Expected peak single-sided bin 4 (1-based 5); got bin %d.", peak_bin - 1));
    tf_close(amps(peak_bin), 1, 1e-9, "peak amplitude normalised to 1");
end

function case_single_sided()
    x = ones(8, 1);
    [~, info] = discrete_fourier_transform(x, 8);
    expected_len = floor(8 / 2) + 1;
    tf_check(numel(info.amplitude_spectrum) == expected_len, ...
        "single-sided spectrum length floor(N/2)+1", ...
        sprintf("Expected %d bins; got %d.", expected_len, numel(info.amplitude_spectrum)));
    tf_check(numel(info.single_sided_frequencies) == expected_len, ...
        "single-sided frequency axis length", ...
        sprintf("Expected %d; got %d.", expected_len, numel(info.single_sided_frequencies)));
end

function case_frequency_axis()
    fs = 1000;
    N = 32;
    x = zeros(N, 1);
    [~, info] = discrete_fourier_transform(x, fs);
    expected = (0:N-1)' * (fs / N);
    tf_close(info.frequencies, expected, 1e-12, "frequencies equal k*fs/N");
    expected_single = (0:floor(N/2))' * (fs / N);
    tf_close(info.single_sided_frequencies, expected_single, 1e-12, ...
        "single-sided frequencies equal k*fs/N for bins 0..floor(N/2)");
end

function case_orientation()
    x_col = randn(24, 1);
    [X_col, ~] = discrete_fourier_transform(x_col);
    tf_check(iscolumn(X_col), "column input returns column output", ...
        "Expected a column output for a column input.");
    x_row = x_col.';
    [X_row, ~] = discrete_fourier_transform(x_row);
    tf_check(isrow(X_row), "row input returns row output", ...
        "Expected a row output for a row input.");
    tf_close(X_row.', X_col, 1e-12, "row and column outputs are transposes");
end

function case_info_structure()
    x = randn(16, 1);
    [X, info] = discrete_fourier_transform(x, 1000);
    tf_struct_fields(info, {"method", "samples", "sampling_frequency", "frequencies", ...
        "single_sided_frequencies", "amplitude_spectrum", "status"}, "info");
    tf_check(strcmp(info.method, "discrete_fourier_transform"), "method name", ...
        sprintf("Expected 'discrete_fourier_transform'; got %s.", tf_repr(info.method)));
    tf_check(info.samples == numel(x), "samples equals N", ...
        sprintf("Expected %d; got %s.", numel(x), tf_repr(info.samples)));
    tf_check(info.sampling_frequency == 1000, "sampling_frequency", ...
        sprintf("Expected 1000; got %s.", tf_repr(info.sampling_frequency)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Got %s.", tf_repr(info.status)));
end

function case_empty_input()
    tf_error(@() discrete_fourier_transform([]), "empty|non-empty", "empty x rejected");
end

function case_matrix_input()
    tf_error(@() discrete_fourier_transform(ones(4)), "vector|matrix", "matrix input rejected");
end

function case_nonfinite_samples()
    tf_error(@() discrete_fourier_transform([1 NaN 3]), "finite|non-finite", "NaN samples rejected");
    tf_error(@() discrete_fourier_transform([1 Inf 3]), "finite|non-finite", "Inf samples rejected");
end

function case_invalid_fs()
    tf_error(@() discrete_fourier_transform([1 2 3], 0), "positive|sampling", "zero fs rejected");
    tf_error(@() discrete_fourier_transform([1 2 3], -10), "positive|sampling", "negative fs rejected");
    tf_error(@() discrete_fourier_transform([1 2 3], NaN), "finite|sampling", "NaN fs rejected");
end

function case_complex_input()
    tf_error(@() discrete_fourier_transform([1 1i 3]), "real|non-real", "complex input rejected");
end
