function results = test_composite_simpson()
% TEST_COMPOSITE_SIMPSON  Spec tests for docs/3 - Numerical Calculus.md, Section 4.3.
%
% Interface under test:
%   [result, info] = composite_simpson(f, a, b, n)
% info: method, result, evaluations, status, history
% history: points, values, step_size, contributions, cumulative

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Numerical Calculus / Composite Simpson (TRD Section 4.3)");

    base_hint = ["Implement [result, info] = composite_simpson(f, a, b, n) in " ...
        "src/calculus/composite_simpson.m per docs/3 - Numerical Calculus.md " ...
        "section 4.3. Require a positive EVEN integer n, evaluate n+1 equally " ...
        "spaced points, apply the composite Simpson 1/3 weights [1,4,2,...,4,1], " ...
        "support reversed/equal bounds, and record points, values, step_size, " ...
        "contributions and cumulative integral in history."];

    tf_run_test("constant function", base_hint, @case_constant);
    tf_run_test("linear function", base_hint, @case_linear);
    tf_run_test("quadratic function exactness", base_hint, @case_quadratic);
    tf_run_test("cubic function exactness", base_hint, @case_cubic);
    tf_run_test("trigonometric function accuracy", base_hint, @case_trigonometric);
    tf_run_test("reversed integration bounds", base_hint, @case_reversed_bounds);
    tf_run_test("equal integration bounds", base_hint, @case_equal_bounds);
    tf_run_test("error decreases with subinterval count", base_hint, @case_convergence);
    tf_run_test("output structure and history values", base_hint, @case_info_history);
    tf_run_test("odd and invalid subinterval counts", base_hint, @case_invalid_n);
    tf_run_test("invalid function handles and bounds", base_hint, @case_invalid_inputs);
    tf_run_test("non-finite or invalid function evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("Numerical Calculus / Composite Simpson");
end

function case_constant()
    f = @(x) 5 * ones(size(x));
    [result, info] = composite_simpson(f, 0, 2, 4);

    tf_close(result, 10, 1e-12, "constant integral");
    tf_close(info.result, result, 1e-15, "info.result consistency");
    tf_check(info.evaluations == 5, "n+1 function evaluations", ...
        sprintf("Expected 5 evaluations; got %d.", info.evaluations));
end

function case_linear()
    f = @(x) 2 * x + 3;
    [result, ~] = composite_simpson(f, 0, 2, 8);

    tf_close(result, 10, 1e-12, "linear integral");
end

function case_quadratic()
    f = @(x) x.^2;
    [result, ~] = composite_simpson(f, 0, 1, 4);

    tf_close(result, 1/3, 1e-12, "quadratic integral is exact for Simpson");
end

function case_cubic()
    f = @(x) x.^3 - 2 * x.^2 + x + 1;
    exact = 8/3;
    [result, ~] = composite_simpson(f, 0, 2, 4);

    tf_close(result, exact, 1e-12, "cubic integral is exact for Simpson");
end

function case_trigonometric()
    f = @(x) sin(x);
    [result, ~] = composite_simpson(f, 0, pi, 20);

    tf_close(result, 2, 1e-4, "sin integral over [0, pi]");
end

function case_reversed_bounds()
    f = @(x) x.^2;
    [result, ~] = composite_simpson(f, 1, 0, 4);

    tf_close(result, -1/3, 1e-12, "reversed-bound integral is negated");
end

function case_equal_bounds()
    f = @(x) x.^2 + 3 * x + 1;
    [result, info] = composite_simpson(f, 1, 1, 4);

    tf_close(result, 0, 1e-15, "equal-bound integral is zero");
    tf_check(info.evaluations == 5, "still evaluates n+1 points", ...
        sprintf("Expected 5 evaluations for a==b; got %d.", info.evaluations));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        "Expected a descriptive execution status.");
end

function case_convergence()
    f = @(x) sin(x);
    [r10, ~] = composite_simpson(f, 0, pi, 10);
    [r20, ~] = composite_simpson(f, 0, pi, 20);
    e10 = abs(r10 - 2);
    e20 = abs(r20 - 2);

    tf_check(e20 < e10, "error decreases when n doubles", ...
        sprintf("Error with n=20 (%.3e) should be smaller than with n=10 (%.3e).", e20, e10));
    tf_check(e20 < e10 / 8, "roughly fourth-order reduction under n doubling", ...
        sprintf("Expected error with n=20 (%.3e) to be below one eighth of n=10 error (%.3e).", e20, e10));
end

function case_info_history()
    f = @(x) x.^2;
    a = 0; b = 1; n = 4;
    [result, info] = composite_simpson(f, a, b, n);

    tf_struct_fields(info, {"method", "result", "evaluations", "status", "history"}, "info");
    tf_check(strcmp(info.method, "composite_simpson"), "method name", ...
        sprintf("Expected info.method == 'composite_simpson'; got %s.", tf_repr(info.method)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));
    tf_close(info.result, result, 1e-15, "info.result consistency");

    tf_struct_fields(info.history, {"points", "values", "step_size", "contributions", "cumulative"}, "info.history");
    h = (b - a) / n;
    points = (a + (0:n)' * h);
    values = f(points);

    tf_check(numel(info.history.points) == n + 1, "history.points length", ...
        sprintf("Expected n+1=%d points; got %d.", n + 1, numel(info.history.points)));
    tf_check(numel(info.history.values) == n + 1, "history.values length", ...
        sprintf("Expected n+1=%d values; got %d.", n + 1, numel(info.history.values)));
    tf_check(numel(info.history.contributions) > 0, "contributions recorded", ...
        "info.history.contributions must be a non-empty numeric vector.");
    tf_check(numel(info.history.cumulative) > 0, "cumulative approximation recorded", ...
        "info.history.cumulative must be a non-empty numeric vector.");
    tf_close(info.history.points(:), points, 1e-12, "history evaluation points");
    tf_close(info.history.values(:), values, 1e-12, "history function values");
    tf_close(info.history.step_size, h, 1e-12, "history step size");
    tf_close(info.history.cumulative(end), result, 1e-12, "final cumulative value equals result");
end

function case_invalid_n()
    f = @(x) x.^2;
    tf_error(@() composite_simpson(f, 0, 1, 3), "even|n|subinterval|integer", "odd n rejected");
    tf_error(@() composite_simpson(f, 0, 1, 1), "even|n|subinterval|integer", "n=1 rejected as odd/too small");
    tf_error(@() composite_simpson(f, 0, 1, 0), "even|positive|n|subinterval|integer", "n=0 rejected");
    tf_error(@() composite_simpson(f, 0, 1, -4), "even|positive|n|subinterval|integer", "negative n rejected");
    tf_error(@() composite_simpson(f, 0, 1, 2.5), "even|n|subinterval|integer", "non-integer n rejected");
    tf_error(@() composite_simpson(f, 0, 1, NaN), "n|subinterval|integer|finite", "NaN n rejected");
    tf_error(@() composite_simpson(f, 0, 1, [2 4]), "n|subinterval|scalar|integer", "vector n rejected");
end

function case_invalid_inputs()
    f = @(x) x.^2;
    tf_error(@() composite_simpson(42, 0, 1, 4), "function handle|handle", "non-handle f rejected");
    tf_error(@() composite_simpson(f, NaN, 1, 4), "finite|real|scalar|bound", "NaN lower bound rejected");
    tf_error(@() composite_simpson(f, 0, Inf, 4), "finite|real|scalar|bound", "Inf upper bound rejected");
    tf_error(@() composite_simpson(f, [0 1], 2, 4), "finite|real|scalar|bound", "vector lower bound rejected");
    tf_error(@() composite_simpson(f, 0, 1i, 4), "finite|real|scalar|bound", "complex upper bound rejected");
end

function case_invalid_evaluations()
    tf_error(@() composite_simpson(@(x) log(x), -1, 1, 4), "finite|real|evaluat|defined", ...
        "function undefined/non-finite on part of interval rejected");
    tf_error(@() composite_simpson(@(x) NaN, 0, 1, 4), "finite|real|evaluat", ...
        "NaN function evaluation rejected");
    tf_error(@() composite_simpson(@(x) [x x], 0, 1, 4), "finite|real|scalar|evaluat", ...
        "non-scalar function output rejected");
    tf_error(@() composite_simpson(@(x) 1i * x, 0, 1, 4), "finite|real|scalar|evaluat", ...
        "complex function output rejected");
end
