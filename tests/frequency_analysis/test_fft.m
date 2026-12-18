function results = test_fft()
% TEST_FFT  Spec tests for docs/8 - Frequency-Domain Analysis and Filtering.md, Section 2.1.
%
% Interface under test:
%   [X, info] = fast_fourier_transform(x, fs)
% info fields: method, samples, sampling_frequency, frequencies,
%              single_sided_frequencies, amplitude_spectrum, stages, status

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Frequency-Domain Analysis / Radix-2 FFT (TRD Section 2.1)");

    base_hint = ["Implement [X, info] = fast_fourier_transform(x, fs) in " ...
        "src/frequency_analysis/fast_fourier_transform.m per docs/8 " ...
        "Frequency-Domain Analysis and Filtering.md section 2.1. Use an " ...
        "explicit radix-2 Cooley-Tukey decomposition (not fft as the " ...
        "primary computation), require power-of-two lengths, and report " ...
        "stages plus the single-sided amplitude spectrum."];

    tf_run_test("matches fft for power-of-two lengths", base_hint, @case_matches_fft);
    tf_run_test("N = 1 returns the sample unchanged", base_hint, @case_n_equals_1);
    tf_run_test("DC signal concentrates energy in bin 0", base_hint, @case_dc_signal);
    tf_run_test("stages equals log2(N)", base_hint, @case_stages);
    tf_run_test("single-sided amplitude spectrum normalisation", base_hint, @case_single_sided);
    tf_run_test("frequency axis is k*fs/N", base_hint, @case_frequency_axis);
    tf_run_test("output orientation matches input", base_hint, @case_orientation);
    tf_run_test("info structure fields", base_hint, @case_info_structure);
    tf_run_test("empty input rejected", base_hint, @case_empty_input);
    tf_run_test("matrix input rejected", base_hint, @case_matrix_input);
    tf_run_test("non-power-of-two length rejected", base_hint, @case_non_power_of_two);
    tf_run_test("non-finite samples rejected", base_hint, @case_nonfinite_samples);
    tf_run_test("invalid sampling frequency rejected", base_hint, @case_invalid_fs);
    tf_run_test("complex input rejected", base_hint, @case_complex_input);

    results = tf_summary("Frequency-Domain Analysis / Radix-2 FFT");
end

function case_matches_fft()
    for N = [1 2 4 8 16 32 64]
        rng(0);
        x = randn(N, 1);
        fs = 1000;
        [X, ~] = fast_fourier_transform(x, fs);
        tf_close(X, fft(x), 1e-10, sprintf("radix-2 FFT matches fft for N = %d", N));
    end
end

function case_n_equals_1()
    x = 7;
    [X, info] = fast_fourier_transform(x, 100);
    tf_close(X, 7, 1e-12, "N = 1 returns the sample unchanged");
    tf_check(info.stages == 0, "stages = log2(1) = 0", ...);
end

function case_dc_signal()
    x = ones(32, 1) * 4;
    [X, ~] = fast_fourier_transform(x, 1);
    tf_close(X(1), 128, 1e-10, "DC bin equals N*4");
    tf_check(max(abs(X(2:end))) < 1e-10, "non-DC bins are zero for a DC signal", ...);
end

function case_stages()
    [~, info8] = fast_fourier_transform(zeros(8, 1), 1);
    [~, info64] = fast_fourier_transform(zeros(64, 1), 1);
    tf_check(info8.stages == 3, "stages for N=8", ...);
    tf_check(info64.stages == 6, "stages for N=64", ...);
end

function case_single_sided()
    x = ones(8, 1);
    [~, info] = fast_fourier_transform(x, 8);
    expected_len = floor(8 / 2) + 1;
    tf_check(numel(info.amplitude_spectrum) == expected_len, ...
        "single-sided spectrum length floor(N/2)+1", ...);
end

function case_frequency_axis()
    fs = 1000;
    N = 32;
    x = zeros(N, 1);
    [~, info] = fast_fourier_transform(x, fs);
    expected = (0:N-1)' * (fs / N);
    tf_close(info.frequencies, expected, 1e-12, "frequencies equal k*fs/N");
end

function case_orientation()
    x_col = randn(32, 1);
    [X_col, ~] = fast_fourier_transform(x_col);
    tf_check(iscolumn(X_col), "column input returns column output", ...);
    x_row = x_col.';
    [X_row, ~] = fast_fourier_transform(x_row);
    tf_check(isrow(X_row), "row input returns row output", ...);
    tf_close(X_row.', X_col, 1e-12, "row and column outputs are transposes");
end

function case_info_structure()
    x = randn(16, 1);
    [X, info] = fast_fourier_transform(x, 1000);
    tf_struct_fields(info, {"method", "samples", "sampling_frequency", "frequencies", ...
        "single_sided_frequencies", "amplitude_spectrum", "stages", "status"}, "info");
    tf_check(strcmp(info.method, "fast_fourier_transform"), "method name", ...);
    tf_check(info.samples == numel(x), "samples equals N", ...);
    tf_check(info.stages == log2(16), "stages equals log2(N)", ...);
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...);
end

function case_empty_input()
    tf_error(@() fast_fourier_transform([]), "empty|non-empty", "empty x rejected");
end

function case_matrix_input()
    tf_error(@() fast_fourier_transform(ones(4)), "vector|matrix", "matrix input rejected");
end

function case_non_power_of_two()
    tf_error(@() fast_fourier_transform(zeros(12, 1)), "power|two|2^m", "N = 12 rejected");
    tf_error(@() fast_fourier_transform(zeros(100, 1)), "power|two|2^m", "N = 100 rejected");
end

function case_nonfinite_samples()
    tf_error(@() fast_fourier_transform([1 NaN 3 4]), "finite|non-finite", "NaN samples rejected");
end

function case_invalid_fs()
    tf_error(@() fast_fourier_transform(ones(4, 1), 0), "positive|sampling", "zero fs rejected");
    tf_error(@() fast_fourier_transform(ones(4, 1), -10), "positive|sampling", "negative fs rejected");
end

function case_complex_input()
    tf_error(@() fast_fourier_transform([1 1i 3 4]), "real|non-real", "complex input rejected");
end
