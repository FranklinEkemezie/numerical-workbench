function results = test_rk4()
% TEST_RK4  Spec tests for docs/4 - Ordinary Differential Equations (ODEs).md, Section 4.3.
%
% Interface under test:
%   [t, Y, info] = rk4(f, tspan, y0, n)
% info: method, step_size, steps, evaluations, status, history
% history: t, y, k1, k2, k3, k4, y_next (n rows)

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("ODEs / Classical RK4 (TRD Section 4.3)");

    base_hint = ["Implement [t, Y, info] = rk4(f, tspan, y0, n) in src/ode/rk4.m " ...
        "per docs/4 - Ordinary Differential Equations (ODEs).md sections 3 and 4.3. " ...
        "Compute the four sequential stages k1..k4 with correct intermediate " ...
        "states/times, update y_{k+1}=y_k+(h/6)(k1+2k2+2k3+k4), support scalar/" ...
        "vector states and backward integration, and return info with " ...
        "evaluations=4n and history fields t, y, k1, k2, k3, k4, y_next."];

    tf_run_test("exponential growth and four-stage formula", base_hint, @case_exponential_growth);
    tf_run_test("exponential decay accuracy", base_hint, @case_exponential_decay);
    tf_run_test("constant derivative is exact", base_hint, @case_constant_derivative);
    tf_run_test("coupled system and output dimensions", base_hint, @case_system);
    tf_run_test("backward integration", base_hint, @case_backward);
    tf_run_test("fourth-order error reduction with step size", base_hint, @case_convergence);
    tf_run_test("output structure and stage history", base_hint, @case_info_history);
    tf_run_test("invalid function handle, tspan, y0 and n", base_hint, @case_invalid_inputs);
    tf_run_test("derivative dimension mismatch and non-finite evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("ODEs / Classical RK4");
end

function case_exponential_growth()
    f = @(t, y) y;
    tspan = [0 1];
    n = 10;
    h = 0.1;
    [t, Y, info] = rk4(f, tspan, 1, n);

    expected = zeros(1, n + 1);
    yk = 1;
    expected(1) = yk;
    for k = 1:n
        k1 = yk;
        k2 = yk + (h / 2) * k1;
        k3 = yk + (h / 2) * k2;
        k4 = yk + h * k3;
        yk = yk + (h / 6) * (k1 + 2 * k2 + 2 * k3 + k4);
        expected(k + 1) = yk;
    end

    tf_check(isequal(size(t), [n + 1, 1]), "t is (n+1)-by-1 column", ...
        sprintf("Expected t size [%d 1]; got %s.", n + 1, mat2str(size(t))));
    tf_check(isequal(size(Y), [n + 1, 1]), "Y is (n+1)-by-1 for scalar ODE", ...
        sprintf("Expected Y size [%d 1]; got %s.", n + 1, mat2str(size(Y))));
    tf_close(t, linspace(0, 1, n + 1)', 1e-12, "time vector");
    tf_close(Y, expected', 1e-10, "RK4 four-stage recurrence");
    tf_check(abs(Y(end) - exp(1)) < 1e-4, "fourth-order accuracy near exp(1)", ...
        sprintf("Expected |Y(end)-e| < 1e-4 for n=10; got %.3e.", abs(Y(end) - exp(1))));
    tf_check(info.evaluations == 4 * n, "4n derivative evaluations", ...
        sprintf("RK4 uses four derivative evaluations per step; expected %d, got %d.", 4 * n, info.evaluations));
end

function case_exponential_decay()
    f = @(t, y) -2 * y;
    n = 20;
    [t, Y, ~] = rk4(f, [0 1], 1, n);

    exact = exp(-2 * t);
    tf_check(max(abs(Y - exact)) < 1e-4, "decay accuracy with n=20", ...
        sprintf("Expected max abs error < 1e-4; got %.3e.", max(abs(Y - exact))));
end

function case_constant_derivative()
    f = @(t, y) 3 * ones(size(y));
    n = 4;
    [t, Y, ~] = rk4(f, [0 2], 2, n);

    tf_close(Y, 2 + 3 * t, 1e-12, "constant derivative is integrated exactly");
end

function case_system()
    f = @(t, y) [y(1); -2 * y(2)];
    tspan = [0 1];
    y0 = [1; 1];
    n = 20;
    h = (tspan(2) - tspan(1)) / n;
    [t, Y, info] = rk4(f, tspan, y0, n);

    tf_check(isequal(size(Y), [n + 1, 2]), "Y rows are time points and columns are states", ...
        sprintf("Expected Y size [%d 2]; got %s.", n + 1, mat2str(size(Y))));
    tf_close(Y(1, :), y0', 1e-15, "initial state row");

    y = y0;
    expected = zeros(2, n + 1);
    expected(:, 1) = y;
    for k = 1:n
        k1 = f(t(k), y);
        k2 = f(t(k) + h / 2, y + (h / 2) * k1);
        k3 = f(t(k) + h / 2, y + (h / 2) * k2);
        k4 = f(t(k) + h, y + h * k3);
        y = y + (h / 6) * (k1 + 2 * k2 + 2 * k3 + k4);
        expected(:, k + 1) = y;
    end
    tf_close(Y, expected', 1e-12, "RK4 system recurrence");
    tf_check(abs(Y(end, 1) - exp(1)) < 1e-5, "first state accurate", ...
        sprintf("Expected |Y(end,1)-e| < 1e-5; got %.3e.", abs(Y(end, 1) - exp(1))));
    tf_check(abs(Y(end, 2) - exp(-2)) < 1e-5, "second state accurate", ...
        sprintf("Expected |Y(end,2)-exp(-2)| < 1e-5; got %.3e.", abs(Y(end, 2) - exp(-2))));
    tf_check(info.evaluations == 4 * n, "evaluation count for system", ...
        sprintf("Expected %d derivative evaluations; got %d.", 4 * n, info.evaluations));
end

function case_backward()
    f = @(t, y) y;
    tspan = [1 0];
    n = 10;
    h = (tspan(2) - tspan(1)) / n;
    [t, Y, info] = rk4(f, tspan, 1, n);

    expected = zeros(1, n + 1);
    yk = 1;
    expected(1) = yk;
    for k = 1:n
        k1 = yk;
        k2 = yk + (h / 2) * k1;
        k3 = yk + (h / 2) * k2;
        k4 = yk + h * k3;
        yk = yk + (h / 6) * (k1 + 2 * k2 + 2 * k3 + k4);
        expected(k + 1) = yk;
    end

    tf_close(t(1), 1, 1e-15, "starts at t0=1");
    tf_close(t(end), 0, 1e-15, "ends at tf=0");
    tf_close(info.step_size, h, 1e-15, "backward step size is negative");
    tf_close(Y, expected', 1e-10, "backward RK4 recurrence");
    tf_check(abs(Y(end) - exp(-1)) < 1e-4, "backward solution close to exp(-1)", ...
        sprintf("Expected |Y(end)-exp(-1)| < 1e-4; got %.3e.", abs(Y(end) - exp(-1))));
end

function case_convergence()
    f = @(t, y) y;
    [~, Y4, ~] = rk4(f, [0 1], 1, 4);
    [~, Y8, ~] = rk4(f, [0 1], 1, 8);
    [~, Y16, ~] = rk4(f, [0 1], 1, 16);
    e4 = abs(Y4(end) - exp(1));
    e8 = abs(Y8(end) - exp(1));
    e16 = abs(Y16(end) - exp(1));

    tf_check(e8 < e4 / 5, "doubling n reduces RK4 error sharply", ...
        sprintf("Expected e8 (%.3e) < e4/5 (%.3e).", e8, e4 / 5));
    tf_check(e16 < e8 / 5, "further doubling continues error reduction", ...
        sprintf("Expected e16 (%.3e) < e8/5 (%.3e).", e16, e8 / 5));
end

function case_info_history()
    f = @(t, y) y;
    tspan = [0 1];
    n = 4;
    h = 0.25;
    [t, Y, info] = rk4(f, tspan, 1, n);

    tf_struct_fields(info, {"method", "step_size", "steps", "evaluations", "status", "history"}, "info");
    tf_check(strcmp(info.method, "rk4"), "method name", ...
        sprintf("Expected info.method == 'rk4'; got %s.", tf_repr(info.method)));
    tf_close(info.step_size, h, 1e-15, "info.step_size");
    tf_check(info.steps == n, "info.steps", sprintf("Expected steps=%d; got %s.", n, tf_repr(info.steps)));
    tf_check(info.evaluations == 4 * n, "info.evaluations", ...
        sprintf("Expected evaluations=%d; got %s.", 4 * n, tf_repr(info.evaluations)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));

    tf_history_fields(info, {"t", "y", "k1", "k2", "k3", "k4", "y_next"}, n);
    tf_equal(size(info.history.k1), [n 1], "history.k1 has n rows for scalar state");
    tf_equal(size(info.history.k2), [n 1], "history.k2 has n rows for scalar state");
    tf_equal(size(info.history.k3), [n 1], "history.k3 has n rows for scalar state");
    tf_equal(size(info.history.k4), [n 1], "history.k4 has n rows for scalar state");

    ek1 = zeros(n, 1); ek2 = zeros(n, 1); ek3 = zeros(n, 1); ek4 = zeros(n, 1); eyn = zeros(n, 1);
    yk = 1;
    for k = 1:n
        k1 = yk;
        k2 = yk + (h / 2) * k1;
        k3 = yk + (h / 2) * k2;
        k4 = yk + h * k3;
        yn = yk + (h / 6) * (k1 + 2 * k2 + 2 * k3 + k4);
        ek1(k) = k1; ek2(k) = k2; ek3(k) = k3; ek4(k) = k4; eyn(k) = yn;
        yk = yn;
    end

    tf_close(info.history.t(:), t(1:n), 1e-12, "history.t records current step times");
    tf_close(info.history.y(:), Y(1:n), 1e-12, "history.y records current states");
    tf_close(info.history.k1(:), ek1, 1e-12, "history.k1 records first stage");
    tf_close(info.history.k2(:), ek2, 1e-12, "history.k2 records second stage");
    tf_close(info.history.k3(:), ek3, 1e-12, "history.k3 records third stage");
    tf_close(info.history.k4(:), ek4, 1e-12, "history.k4 records fourth stage");
    tf_close(info.history.y_next(:), eyn, 1e-12, "history.y_next records next state");
end

function case_invalid_inputs()
    f = @(t, y) y;
    tf_error(@() rk4(42, [0 1], 1, 4), "function handle|handle", "non-handle f rejected");
    tf_error(@() rk4(f, [0], 1, 4), "tspan|two|2|length|element", "one-element tspan rejected");
    tf_error(@() rk4(f, [0 1 2], 1, 4), "tspan|two|2|length|element", "three-element tspan rejected");
    tf_error(@() rk4(f, [1 1], 1, 4), "different|distinct|equal|t0|tf", "equal tspan endpoints rejected");
    tf_error(@() rk4(f, [0 NaN], 1, 4), "tspan|finite|real", "NaN tspan rejected");
    tf_error(@() rk4(f, [0 Inf], 1, 4), "tspan|finite|real", "Inf tspan rejected");
    tf_error(@() rk4(f, [0 1], NaN, 4), "y0|initial|finite|real", "NaN y0 rejected");
    tf_error(@() rk4(f, [0 1], [1 Inf], 4), "y0|initial|finite|real", "Inf in y0 rejected");
    tf_error(@() rk4(f, [0 1], [], 4), "y0|initial|empty|finite", "empty y0 rejected");
    tf_error(@() rk4(f, [0 1], 1, 0), "n|step|positive|integer", "n=0 rejected");
    tf_error(@() rk4(f, [0 1], 1, -2), "n|step|positive|integer", "negative n rejected");
    tf_error(@() rk4(f, [0 1], 1, 2.5), "n|step|positive|integer", "non-integer n rejected");
    tf_error(@() rk4(f, [0 1], 1, NaN), "n|step|positive|integer|finite", "NaN n rejected");
end

function case_invalid_evaluations()
    tf_error(@() rk4(@(t, y) [y; 1], [0 1], 1, 4), "dimension|size|length|component|state", ...
        "derivative output dimension mismatch for scalar state rejected");
    tf_error(@() rk4(@(t, y) 1, [0 1], [1; 2], 4), "dimension|size|length|component|state", ...
        "scalar derivative for 2-state system rejected");
    tf_error(@() rk4(@(t, y) NaN, [0 1], 1, 4), "finite|real|derivative|evaluat", ...
        "NaN derivative evaluation rejected");
    tf_error(@() rk4(@(t, y) [1; Inf], [0 1], [1; 2], 4), "finite|real|derivative|evaluat", ...
        "Inf derivative component rejected");
end
