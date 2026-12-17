function results = test_euler()
% TEST_EULER  Spec tests for docs/4 - Ordinary Differential Equations (ODEs).md, Section 4.1.
%
% Interface under test:
%   [t, Y, info] = euler(f, tspan, y0, n)
% info: method, step_size, steps, evaluations, status, history
% history: t, y, dy, y_next (n rows; one column per state component)

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("ODEs / Euler's Method (TRD Section 4.1)");

    base_hint = ["Implement [t, Y, info] = euler(f, tspan, y0, n) in " ...
        "src/ode/euler.m per docs/4 - Ordinary Differential Equations (ODEs).md " ...
        "sections 3 and 4.1. Support scalar/vector states, forward/backward tspan, " ...
        "apply y_{k+1}=y_k+h*f(t_k,y_k), return t (n+1 by 1), Y ((n+1) by m), " ...
        "info with method='euler', step_size, steps, evaluations=n, status and " ...
        "history fields t, y, dy, y_next."];

    tf_run_test("exponential growth", base_hint, @case_exponential_growth);
    tf_run_test("exponential decay accuracy", base_hint, @case_exponential_decay);
    tf_run_test("constant derivative is exact", base_hint, @case_constant_derivative);
    tf_run_test("coupled system and output dimensions", base_hint, @case_system);
    tf_run_test("backward integration", base_hint, @case_backward);
    tf_run_test("smaller step size reduces error", base_hint, @case_convergence);
    tf_run_test("output structure and step history", base_hint, @case_info_history);
    tf_run_test("invalid function handle, tspan, y0 and n", base_hint, @case_invalid_inputs);
    tf_run_test("derivative dimension mismatch and non-finite evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("ODEs / Euler's Method");
end

function case_exponential_growth()
    f = @(t, y) y;
    tspan = [0 1];
    y0 = 1;
    n = 10;
    h = 0.1;
    [t, Y, info] = euler(f, tspan, y0, n);

    expected = (1 + h)^n;
    tf_check(isequal(size(t), [n + 1, 1]), "t is (n+1)-by-1 column", ...
        sprintf("Expected t size [%d 1]; got %s.", n + 1, mat2str(size(t))));
    tf_check(isequal(size(Y), [n + 1, 1]), "Y is (n+1)-by-1 for scalar ODE", ...
        sprintf("Expected Y size [%d 1]; got %s.", n + 1, mat2str(size(Y))));
    tf_close(t, linspace(tspan(1), tspan(2), n + 1)', 1e-12, "time vector");
    tf_close(Y(1), y0, 1e-15, "initial condition");
    tf_close(Y(end), expected, 1e-10, "Euler growth formula (1+h)^n");
    tf_check(abs(Y(end) - exp(1)) < 0.2, "Euler growth close to exp(1) within O(h) error", ...
        sprintf("Expected |Y(end)-e| < 0.2 for n=10; got %.3e.", abs(Y(end) - exp(1))));
    tf_check(info.converged ~= false, "successful integration status", ...
        "A valid finite integration must not report converged=false.");
    tf_check(info.evaluations == n, "n derivative evaluations", ...
        sprintf("Euler performs one derivative evaluation per step; expected %d, got %d.", n, info.evaluations));
end

function case_exponential_decay()
    f = @(t, y) -2 * y;
    tspan = [0 1];
    n = 100;
    [t, Y, ~] = euler(f, tspan, 1, n);

    exact = exp(-2 * t);
    tf_check(max(abs(Y - exact)) < 0.01, "decay accuracy with n=100", ...
        sprintf("Expected max abs error < 0.01; got %.3e.", max(abs(Y - exact))));
    tf_close(Y(end), (1 - 2 / n)^n, 1e-10, "Euler decay formula (1-2h)^n");
end

function case_constant_derivative()
    f = @(t, y) 3 * ones(size(y));
    tspan = [0 2];
    y0 = 2;
    n = 4;
    [t, Y, ~] = euler(f, tspan, y0, n);

    tf_close(Y, 2 + 3 * t, 1e-12, "constant derivative is integrated exactly");
end

function case_system()
    f = @(t, y) [y(1); -2 * y(2)];
    tspan = [0 1];
    y0 = [1; 1];
    n = 100;
    h = (tspan(2) - tspan(1)) / n;
    [t, Y, info] = euler(f, tspan, y0, n);

    tf_check(isequal(size(Y), [n + 1, 2]), "Y rows are time points and columns are states", ...
        sprintf("Expected Y size [%d 2]; got %s.", n + 1, mat2str(size(Y))));
    tf_close(Y(1, :), y0', 1e-15, "initial state row");

    y = y0;
    expected = zeros(2, n + 1);
    expected(:, 1) = y;
    for k = 1:n
        y = y + h * f(t(k), y);
        expected(:, k + 1) = y;
    end
    tf_close(Y, expected', 1e-12, "Euler system recurrence");
    tf_check(abs(Y(end, 1) - exp(1)) < 0.05, "first state close to exp(1)", ...
        sprintf("Expected |Y(end,1)-e| < 0.05; got %.3e.", abs(Y(end, 1) - exp(1))));
    tf_check(abs(Y(end, 2) - exp(-2)) < 0.01, "second state close to exp(-2)", ...
        sprintf("Expected |Y(end,2)-exp(-2)| < 0.01; got %.3e.", abs(Y(end, 2) - exp(-2))));
    tf_check(info.evaluations == n, "evaluation count for system", ...
        sprintf("Expected %d derivative evaluations; got %d.", n, info.evaluations));
end

function case_backward()
    f = @(t, y) y;
    tspan = [1 0];
    y0 = 1;
    n = 10;
    h = (tspan(2) - tspan(1)) / n;
    [t, Y, info] = euler(f, tspan, y0, n);

    tf_close(t(1), 1, 1e-15, "starts at t0=1");
    tf_close(t(end), 0, 1e-15, "ends at tf=0");
    tf_close(info.step_size, h, 1e-15, "backward step size is negative");
    tf_close(Y(end), (1 + h)^n, 1e-10, "backward Euler recurrence");
    tf_check(abs(Y(end) - exp(-1)) < 0.05, "backward solution close to exp(-1)", ...
        sprintf("Expected |Y(end)-exp(-1)| < 0.05; got %.3e.", abs(Y(end) - exp(-1))));
end

function case_convergence()
    f = @(t, y) y;
    [~, Y10, ~] = euler(f, [0 1], 1, 10);
    [~, Y100, ~] = euler(f, [0 1], 1, 100);
    e10 = abs(Y10(end) - exp(1));
    e100 = abs(Y100(end) - exp(1));

    tf_check(e100 < e10 / 5, "reducing step size reduces global error", ...
        sprintf("Expected n=100 error (%.3e) < n=10 error/5 (%.3e).", e100, e10 / 5));
end

function case_info_history()
    f = @(t, y) y;
    tspan = [0 1];
    n = 4;
    h = 0.25;
    [t, Y, info] = euler(f, tspan, 1, n);

    tf_struct_fields(info, {"method", "step_size", "steps", "evaluations", "status", "history"}, "info");
    tf_check(strcmp(info.method, "euler"), "method name", ...
        sprintf("Expected info.method == 'euler'; got %s.", tf_repr(info.method)));
    tf_close(info.step_size, h, 1e-15, "info.step_size");
    tf_check(info.steps == n, "info.steps", sprintf("Expected steps=%d; got %s.", n, tf_repr(info.steps)));
    tf_check(info.evaluations == n, "info.evaluations", ...
        sprintf("Expected evaluations=%d; got %s.", n, tf_repr(info.evaluations)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));

    tf_history_fields(info, {"t", "y", "dy", "y_next"}, n);
    tf_equal(size(info.history.y), [n 1], "history.y has n rows for scalar state");
    tf_equal(size(info.history.y_next), [n 1], "history.y_next has n rows for scalar state");
    tf_close(info.history.t(:), t(1:n), 1e-12, "history.t records current step times");
    tf_close(info.history.y(:), Y(1:n), 1e-12, "history.y records current states");
    tf_close(info.history.y_next(:), Y(2:n+1), 1e-12, "history.y_next records next states");
    tf_close(info.history.dy(:), f(t(1:n), Y(1:n)), 1e-12, "history.dy records derivatives at current states");
end

function case_invalid_inputs()
    f = @(t, y) y;
    tf_error(@() euler(42, [0 1], 1, 4), "function handle|handle", "non-handle f rejected");
    tf_error(@() euler(f, [0], 1, 4), "tspan|two|2|length|element", "one-element tspan rejected");
    tf_error(@() euler(f, [0 1 2], 1, 4), "tspan|two|2|length|element", "three-element tspan rejected");
    tf_error(@() euler(f, [1 1], 1, 4), "different|distinct|equal|t0|tf", "equal tspan endpoints rejected");
    tf_error(@() euler(f, [0 NaN], 1, 4), "tspan|finite|real", "NaN tspan rejected");
    tf_error(@() euler(f, [0 Inf], 1, 4), "tspan|finite|real", "Inf tspan rejected");
    tf_error(@() euler(f, [0 1], NaN, 4), "y0|initial|finite|real", "NaN y0 rejected");
    tf_error(@() euler(f, [0 1], [1 Inf], 4), "y0|initial|finite|real", "Inf in y0 rejected");
    tf_error(@() euler(f, [0 1], [], 4), "y0|initial|empty|finite", "empty y0 rejected");
    tf_error(@() euler(f, [0 1], 1, 0), "n|step|positive|integer", "n=0 rejected");
    tf_error(@() euler(f, [0 1], 1, -2), "n|step|positive|integer", "negative n rejected");
    tf_error(@() euler(f, [0 1], 1, 2.5), "n|step|positive|integer", "non-integer n rejected");
    tf_error(@() euler(f, [0 1], 1, NaN), "n|step|positive|integer|finite", "NaN n rejected");
end

function case_invalid_evaluations()
    tf_error(@() euler(@(t, y) [y; 1], [0 1], 1, 4), "dimension|size|length|component|state", ...
        "derivative output dimension mismatch for scalar state rejected");
    tf_error(@() euler(@(t, y) 1, [0 1], [1; 2], 4), "dimension|size|length|component|state", ...
        "scalar derivative for 2-state system rejected");
    tf_error(@() euler(@(t, y) NaN, [0 1], 1, 4), "finite|real|derivative|evaluat", ...
        "NaN derivative evaluation rejected");
    tf_error(@() euler(@(t, y) [1; Inf], [0 1], [1; 2], 4), "finite|real|derivative|evaluat", ...
        "Inf derivative component rejected");
end
