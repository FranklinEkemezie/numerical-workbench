function results = test_low_pass_filter()
% TEST_LOW_PASS_FILTER  Spec tests for docs/8 - Frequency-Domain Analysis and Filtering.md, Section 2.2.
%
% Interface under test:
%   [y, info] = low_pass_filter(x, fs, fc, y0)
% info fields: method, sampling_frequency, cutoff_frequency, sampling_period,
%              time_constant, alpha, initial_output, b, a, status

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Frequency-Domain Analysis / Low-Pass Filter (TRD Section 2.2)");

    base_hint = ["Implement [y, info] = low_pass_filter(x, fs, fc, y0) in " ...
        "src/frequency_analysis/low_pass_filter.m per docs/8 " ...
        "Frequency-Domain Analysis and Filtering.md section 2.2. Use the " ...
        "backward-Euler difference equation y[n] = alpha*x[n] + " ...
        "(1-alpha)*y[n-1], validate fs/fc (Nyquist) and y0, and report " ...
        "alpha, b, a and the initial output used."];

    tf_run_test("default y0 makes y(1) = x(1)", base_hint, @case_default_y0);
    tf_run_test("constant signal converges toward the constant", base_hint, @case_constant);
    tf_run_test("alpha and coefficients match the formula", base_hint, @case_alpha);
    tf_run_test("Nyquist condition fc < fs/2 is enforced", base_hint, @case_nyquist);
    tf_run_test("output length and orientation match input", base_hint, @case_orientation);
    tf_run_test("supplied y0 is used as the initial state", base_hint, @case_supplied_y0);
    tf_run_test("info structure fields", base_hint, @case_info_structure);
    tf_run_test("empty input rejected", base_hint, @case_empty_input);
    tf_run_test("matrix input rejected", base_hint, @case_matrix_input);
    tf_run_test("non-finite samples rejected", base_hint, @case_nonfinite_samples);
    tf_run_test("invalid fs or fc rejected", base_hint, @case_invalid_fs_fc);
    tf_run_test("invalid y0 rejected", base_hint, @case_invalid_y0);

    results = tf_summary("Frequency-Domain Analysis / Low-Pass Filter");
end

function case_default_y0()
    x = [10; 20; 30; 40];
    [y, info] = low_pass_filter(x, 100, 10);
    tf_close(y(1), x(1), 1e-12, "with default y0=x(1), the first output is x(1)");
    tf_check(info.initial_output == x(1), "initial_output defaults to x(1)", ...);
end

function case_constant()
    x = 5 * ones(20, 1);
    [y, ~] = low_pass_filter(x, 100, 10);
    tf_close(y, x, 1e-10, "a constant input passes through unchanged");
end

function case_alpha()
    fs = 1000;
    fc = 100;
    Ts = 1 / fs;
    tau = 1 / (2 * pi * fc);
    expected_alpha = Ts / (tau + Ts);
    [~, info] = low_pass_filter([1 2 3], fs, fc);
    tf_close(info.alpha, expected_alpha, 1e-12, "alpha = Ts/(tau + Ts)");
    tf_close(info.b, expected_alpha, 1e-12, "b = alpha");
    tf_close(info.a, [1, -(1 - expected_alpha)], 1e-12, "a = [1, -(1-alpha)]");
    tf_close(info.time_constant, tau, 1e-12, "tau = 1/(2*pi*fc)");
    tf_close(info.sampling_period, Ts, 1e-12, "Ts = 1/fs");
end

function case_nyquist()
    tf_error(@() low_pass_filter([1 2 3], 100, 50), "Nyquist|fc.*fs", "fc = fs/2 rejected");
    tf_error(@() low_pass_filter([1 2 3], 100, 60), "Nyquist|fc.*fs", "fc > fs/2 rejected");
end

function case_orientation()
    x_col = [1; 2; 3; 4];
    [y_col, ~] = low_pass_filter(x_col, 100, 10);
    tf_check(iscolumn(y_col), "column input returns column output", ...);
    x_row = x_col.';
    [y_row, ~] = low_pass_filter(x_row, 100, 10);
    tf_check(isrow(y_row), "row input returns row output", ...);
    tf_close(y_row.', y_col, 1e-12, "row and column outputs are transposes");
end

function case_supplied_y0()
    x = [10; 20; 30];
    [y_custom, ~] = low_pass_filter(x, 100, 10, 0);
    [y_default, ~] = low_pass_filter(x, 100, 10, x(1));
    tf_check(~isequal(y_custom, y_default), "supplied y0 changes the output", ...);
end

function case_info_structure()
    [y, info] = low_pass_filter([1 2 3 4], 100, 10);
    tf_struct_fields(info, {"method", "sampling_frequency", "cutoff_frequency", ...
        "sampling_period", "time_constant", "alpha", "initial_output", "b", "a", "status"}, "info");
    tf_check(strcmp(info.method, "low_pass_filter"), "method name", ...);
    tf_check(info.sampling_frequency == 100, "sampling_frequency", ...);
    tf_check(info.cutoff_frequency == 10, "cutoff_frequency", ...);
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...);
end

function case_empty_input()
    tf_error(@() low_pass_filter([], 100, 10), "empty|non-empty", "empty x rejected");
end

function case_matrix_input()
    tf_error(@() low_pass_filter(ones(3, 3), 100, 10), "vector|matrix", "matrix input rejected");
end

function case_nonfinite_samples()
    tf_error(@() low_pass_filter([1 NaN 3], 100, 10), "finite|non-finite", "NaN samples rejected");
end

function case_invalid_fs_fc()
    tf_error(@() low_pass_filter([1 2 3], 0, 10), "positive|sampling", "non-positive fs rejected");
    tf_error(@() low_pass_filter([1 2 3], 100, 0), "positive|cutoff", "non-positive fc rejected");
    tf_error(@() low_pass_filter([1 2 3], 100, NaN), "finite|cutoff", "NaN fc rejected");
end

function case_invalid_y0()
    tf_error(@() low_pass_filter([1 2 3], 100, 10, NaN), "finite|y0", "NaN y0 rejected");
    tf_error(@() low_pass_filter([1 2 3], 100, 10, Inf), "finite|y0", "Inf y0 rejected");
end
