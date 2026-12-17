function results = test_composite_trapezoidal()
% TEST_COMPOSITE_TRAPEZOIDAL  Spec tests for docs/3 - Numerical Calculus.md, Section 4.2.
%
% Interface under test:
%   [result, info] = composite_trapezoidal(f, a, b, n)
% info: method, result, evaluations, status, history
% history: points, values, step_size, contributions, cumulative

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Numerical Calculus / Composite Trapezoidal (TRD Section 4.2)");

    base_hint = ["Implement [result, info] = composite_trapezoidal(f, a, b, n) in " ...
        "src/calculus/composite_trapezoidal.m per docs/3 - Numerical Calculus.md " ...
        "section 4.2. Validate f, finite a/b and positive integer n; evaluate " ...
        "the n+1 equally spaced points; apply (h/2)[f_0+2*sum(f_i)+f_n]; support " ...
        "reversed/equal bounds; return history points, values, step_size, " ...
        "contributions and cumulative integral."];

    tf_run_test("constant function", base_hint, @case_constant);
    tf_run_test("linear function", base_hint, @case_linear);
    tf_run_test("quadratic function accuracy", base_hint, @case_quadratic);
    tf_run_test("trigonometric function", base_hint, @case_trigonometric);
    tf_run_test("reversed integration bounds", base_hint, @case_reversed_bounds);
    tf_run_test("equal integration bounds", base_hint, @case_equal_bounds);
    tf_run_test("error decreases with subinterval count", base_hint, @case_convergence);
    tf_run_test("output structure and history values", base_hint, @case_info_history);
    tf_run_test("invalid subinterval counts", base_hint, @case_invalid_n);
    tf_run_test("invalid function handles and bounds", base_hint, @case_invalid_inputs);
    tf_run_test("non-finite or invalid function evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("Numerical Calculus / Composite Trapezoidal");
end

function case_constant()
    f = @(x) 5 * ones(size(x));
    [result, info] = composite_trapezoidal(f, 0, 2, 4);

    tf_close(result, 10, 1e-12, "constant integral");
    tf_close(info.result, result, 1e-15, "info.result consistency");
    tf_check(info.evaluations == 5, "n+1 function evaluations", ...
        sprintf("Expected 5 evaluations; got %d.", info.evaluations));
end

function case_linear()
    f = @(x) 2 * x + 3;
    [result, ~] = composite_trapezoidal(f, 0, 2, 8);

    tf_close(result, 10, 1e-12, "linear integral");
end

function case_quadratic()
    f = @(x) x.^2;
    [result, ~] = composite_trapezoidal(f, 0, 1, 100);

    tf_close(result, 1/3, 1e-4, "quadratic integral");
end

function case_trigonometric()
    f = @(x) sin(x);
    [result, ~] = composite_trapezoidal(f, 0, pi, 100);

    tf_close(result, 2, 1e-3, "sin integral over [0, pi]");
end

function case_reversed_bounds()
    f = @(x) x.^2;
    [result, ~] = composite_trapezoidal(f, 1, 0, 100);

    tf_close(result, -1/3, 1e-4, "reversed-bound integral is negated");
end

function case_equal_bounds()
    f = @(x) x.^2 + 3 * x + 1;
    [result, info] = composite_trapezoidal(f, 1, 1, 4);

    tf_close(result, 0, 1e-15, "equal-bound integral is zero");
    tf_check(info.evaluations == 5, "still evaluates n+1 points", ...
        sprintf("Expected 5 evaluations for a==b; got %d.", info.evaluations));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        "Expected a descriptive execution status.");
end

function case_convergence()
    f = @(x) x.^2;
    [r10, ~] = composite_trapezoidal(f, 0, 1, 10);
    [r20, ~] = composite_trapezoidal(f, 0, 1, 20);
    e10 = abs(r10 - 1/3);
    e20 = abs(r20 - 1/3);

    tf_check(e20 < e10, "error decreases when n doubles", ...
        sprintf("Error with n=20 (%.3e) should be smaller than with n=10 (%.3e).", e20, e10));
    tf_check(e20 < e10 / 2, "roughly second-order reduction under n doubling", ...
        sprintf("Expected error with n=20 (%.3e) to be at most half the n=10 error (%.3e).", e20, e10));
end

function case_info_history()
    f = @(x) 2 * x + 3;
    a = 0; b = 1; n = 4;
    [result, info] = composite_trapezoidal(f, a, b, n);

    tf_struct_fields(info, {"method", "result", "evaluations", "status", "history"}, "info");
    tf_check(strcmp(info.method, "composite_trapezoidal"), "method name", ...
        sprintf("Expected info.method == 'composite_trapezoidal'; got %s.", tf_repr(info.method)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));
    tf_close(info.result, result, 1e-15, "info.result consistency");

    tf_struct_fields(info.history, {"points", "values", "step_size", "contributions", "cumulative"}, "info.history");
    h = (b - a) / n;
    points = (a + (0:n)' * h);
    values = f(points);
    contributions = (h / 2) * (values(1:end-1) + values(2:end));
    cumulative = cumsum(contributions);

    tf_check(numel(info.history.points) == n + 1, "history.points length", ...
        sprintf("Expected n+1=%d points; got %d.", n + 1, numel(info.history.points)));
    tf_check(numel(info.history.values) == n + 1, "history.values length", ...
        sprintf("Expected n+1=%d values; got %d.", n + 1, numel(info.history.values)));
    tf_close(info.history.points(:), points, 1e-12, "history evaluation points");
    tf_close(info.history.values(:), values, 1e-12, "history function values");
    tf_close(info.history.step_size, h, 1e-12, "history step size");
    tf_close(info.history.contributions(:), contributions, 1e-12, "individual trapezoid contributions");
    tf_close(info.history.cumulative(:), cumulative, 1e-12, "cumulative trapezoidal approximation");
    tf_close(info.history.cumulative(end), result, 1e-12, "final cumulative value equals result");
end

function case_invalid_n()
    f = @(x) x.^2;
    tf_error(@() composite_trapezoidal(f, 0, 1, 0), "n|subinterval|positive|integer", "n=0 rejected");
    tf_error(@() composite_trapezoidal(f, 0, 1, -4), "n|subinterval|positive|integer", "negative n rejected");
    tf_error(@() composite_trapezoidal(f, 0, 1, 1.5), "n|subinterval|positive|integer", "non-integer n rejected");
    tf_error(@() composite_trapezoidal(f, 0, 1, NaN), "n|subinterval|positive|integer|finite", "NaN n rejected");
    tf_error(@() composite_trapezoidal(f, 0, 1, [2 4]), "n|subinterval|scalar|positive|integer", "vector n rejected");
end

function case_invalid_inputs()
    f = @(x) x.^2;
    tf_error(@() composite_trapezoidal(42, 0, 1, 4), "function handle|handle", "non-handle f rejected");
    tf_error(@() composite_trapezoidal(f, NaN, 1, 4), "finite|real|scalar|bound", "NaN lower bound rejected");
    tf_error(@() composite_trapezoidal(f, 0, Inf, 4), "finite|real|scalar|bound", "Inf upper bound rejected");
    tf_error(@() composite_trapezoidal(f, [0 1], 2, 4), "finite|real|scalar|bound", "vector lower bound rejected");
    tf_error(@() composite_trapezoidal(f, 0, 1i, 4), "finite|real|scalar|bound", "complex upper bound rejected");
end

function case_invalid_evaluations()
    tf_error(@() composite_trapezoidal(@(x) log(x), -1, 1, 4), "finite|real|evaluat|defined", ...
        "function undefined/non-finite on part of interval rejected");
    tf_error(@() composite_trapezoidal(@(x) NaN, 0, 1, 4), "finite|real|evaluat", ...
        "NaN function evaluation rejected");
    tf_error(@() composite_trapezoidal(@(x) [x x], 0, 1, 4), "finite|real|scalar|evaluat", ...
        "non-scalar function output rejected");
    tf_error(@() composite_trapezoidal(@(x) 1i * x, 0, 1, 4), "finite|real|scalar|evaluat", ...
        "complex function output rejected");
end
