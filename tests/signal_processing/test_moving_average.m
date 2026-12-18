function results = test_moving_average()
% TEST_MOVING_AVERAGE  Spec tests for docs/7 - Signal Processing.md, Section 2.2.
%
% Interface under test:
%   [y, info] = moving_average(x, M)
% info fields: method, window_length, coefficients, delay, status

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Signal Processing / Moving Average (TRD Section 2.2)");

    base_hint = ["Implement [y, info] = moving_average(x, M) in " ...
        "src/signal_processing/moving_average.m per docs/7 Signal " ...
        "Processing.md section 2.2. Average the current sample and the " ...
        "preceding M-1 samples with a partial window at startup, validate " ...
        "inputs, and report window_length, coefficients and delay."];

    tf_run_test("constant signal passes through unchanged", base_hint, @case_constant);
    tf_run_test("impulse response has unit area", base_hint, @case_impulse_response);
    tf_run_test("partial window at startup", base_hint, @case_partial_window);
    tf_run_test("window larger than the signal", base_hint, @case_window_larger);
    tf_run_test("output length and orientation match input", base_hint, @case_orientation);
    tf_run_test("group delay is (M-1)/2", base_hint, @case_delay);
    tf_run_test("coefficients are (1/M)*ones(1,M)", base_hint, @case_coefficients);
    tf_run_test("info structure fields", base_hint, @case_info_structure);
    tf_run_test("empty input rejected", base_hint, @case_empty_input);
    tf_run_test("matrix input rejected", base_hint, @case_matrix_input);
    tf_run_test("non-finite samples rejected", base_hint, @case_nonfinite_samples);
    tf_run_test("invalid window length rejected", base_hint, @case_invalid_M);

    results = tf_summary("Signal Processing / Moving Average");
end

function case_constant()
    x = 5 * ones(10, 1);
    [y, ~] = moving_average(x, 3);
    tf_close(y, 5 * ones(10, 1), 1e-12, "constant signal passes through unchanged");
end

function case_impulse_response()
    x = zeros(8, 1);
    x(1) = 1;
    [y, ~] = moving_average(x, 4);
    % Causal partial-window average: y[n] = mean(x[0:n]) for n < M-1.
    expected = [1; 0.5; (1+0+0)/3; (1+0+0+0)/4; zeros(4, 1)];
    tf_close(y, expected, 1e-12, "causal impulse response with partial window");
end

function case_partial_window()
    x = [10; 20; 30; 40; 50];
    [y, ~] = moving_average(x, 3);
    expected = [10; (10+20)/2; (10+20+30)/3; (20+30+40)/3; (30+40+50)/3];
    tf_close(y, expected, 1e-12, "startup uses the available samples only");
end

function case_window_larger()
    x = [1; 2; 3];
    [y, ~] = moving_average(x, 10);
    tf_close(y, [1; 1.5; 2], 1e-12, "M > N averages all samples available so far");
end

function case_orientation()
    x_col = [1; 2; 3; 4];
    [y_col, ~] = moving_average(x_col, 2);
    tf_check(iscolumn(y_col), "column input returns column output", ...);
    x_row = x_col.';
    [y_row, ~] = moving_average(x_row, 2);
    tf_check(isrow(y_row), "row input returns row output", ...);
    tf_close(y_row.', y_col, 1e-12, "row and column outputs are transposes");
end

function case_delay()
    [~, info] = moving_average([1 2 3], 5);
    tf_close(info.delay, 2, 1e-12, "group delay is (M-1)/2 = 2");
end

function case_coefficients()
    [~, info] = moving_average([1 2 3], 4);
    tf_close(info.coefficients, 0.25 * ones(1, 4), 1e-12, ...
        "coefficients equal (1/M)*ones(1,M)");
end

function case_info_structure()
    [y, info] = moving_average([1 2 3 4], 2);
    tf_struct_fields(info, {"method", "window_length", "coefficients", "delay", "status"}, "info");
    tf_check(strcmp(info.method, "moving_average"), "method name", ...);
    tf_check(info.window_length == 2, "window_length value", ...);
    tf_check(isnumeric(info.coefficients) && all(isfinite(info.coefficients)), ...
        "coefficients are finite numeric", ...);
    tf_close(info.delay, 0.5, 1e-12, "delay equals (M-1)/2");
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...);
end

function case_empty_input()
    tf_error(@() moving_average([], 3), "empty|non-empty", "empty x rejected");
end

function case_matrix_input()
    tf_error(@() moving_average(ones(3, 3), 2), "vector|matrix", "matrix input rejected");
end

function case_nonfinite_samples()
    tf_error(@() moving_average([1 NaN 3], 2), "finite|non-finite", "NaN samples rejected");
    tf_error(@() moving_average([1 Inf 3], 2), "finite|non-finite", "Inf samples rejected");
end

function case_invalid_M()
    tf_error(@() moving_average([1 2 3], 0), "positive|integer|window", "M = 0 rejected");
    tf_error(@() moving_average([1 2 3], -2), "positive|integer|window", "negative M rejected");
    tf_error(@() moving_average([1 2 3], 2.5), "positive|integer|window", "non-integer M rejected");
    tf_error(@() moving_average([1 2 3], NaN), "finite|positive|window", "NaN M rejected");
end
