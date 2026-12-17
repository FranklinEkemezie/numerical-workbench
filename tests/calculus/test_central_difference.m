function results = test_central_difference()
% TEST_CENTRAL_DIFFERENCE  Spec tests for docs/3 - Numerical Calculus.md, Section 4.1.
%
% Interface under test:
%   [result, info] = central_difference(f, x, h)
% info: method, result, evaluations, status, history
% history: x, h, f_plus, f_minus, derivative

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Numerical Calculus / Central Difference (TRD Section 4.1)");

    base_hint = ["Implement [result, info] = central_difference(f, x, h) in " ...
        "src/calculus/central_difference.m per docs/3 - Numerical Calculus.md " ...
        "section 4.1. Validate f, x and positive h; evaluate f(x+h) and f(x-h); " ...
        "return (f(x+h)-f(x-h))/(2h) with info fields method, result, evaluations, " ...
        "status and history (x, h, f_plus, f_minus, derivative)."];

    tf_run_test("polynomial derivative", base_hint, @case_polynomial);
    tf_run_test("trigonometric derivative", base_hint, @case_trigonometric);
    tf_run_test("exponential derivative", base_hint, @case_exponential);
    tf_run_test("smaller step sizes reduce truncation error", base_hint, @case_step_size);
    tf_run_test("output structure and history values", base_hint, @case_info_history);
    tf_run_test("invalid step sizes", base_hint, @case_invalid_h);
    tf_run_test("invalid evaluation points and function handles", base_hint, @case_invalid_x_f);
    tf_run_test("non-finite or invalid function evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("Numerical Calculus / Central Difference");
end

function case_polynomial()
    f = @(x) x.^3 + 2 * x.^2 - 5 * x + 1;
    df = @(x) 3 * x.^2 + 4 * x - 5;
    x = 1.5;
    h = 1e-5;
    expected = df(x);
    [result, info] = central_difference(f, x, h);

    tf_close(result, expected, 1e-6, "polynomial derivative approximation");
    tf_close(info.result, result, 1e-15, "info.result equals returned result");
    tf_check(info.evaluations == 2, "two function evaluations", ...
        sprintf("Central difference evaluates f(x+h) and f(x-h), so evaluations must be 2; got %d.", info.evaluations));
end

function case_trigonometric()
    f = @(x) sin(x);
    df = @(x) cos(x);
    x = 0.7;
    h = 1e-5;
    [result, info] = central_difference(f, x, h);

    tf_close(result, df(x), 1e-7, "sin derivative approximation");
    tf_close(info.result, result, 1e-15, "info.result equals returned result");
end

function case_exponential()
    f = @(x) exp(x);
    df = @(x) exp(x);
    x = 1;
    h = 1e-5;
    [result, ~] = central_difference(f, x, h);

    tf_close(result, df(x), 1e-7, "exp derivative approximation");
end

function case_step_size()
    f = @(x) sin(x);
    x = 1;
    exact = cos(x);
    [r1, ~] = central_difference(f, x, 1e-1);
    [r2, ~] = central_difference(f, x, 1e-2);
    [r3, ~] = central_difference(f, x, 1e-3);
    e1 = abs(r1 - exact);
    e2 = abs(r2 - exact);
    e3 = abs(r3 - exact);

    tf_check(e2 < e1, "halving h reduces truncation error", ...
        sprintf("Expected error at h=1e-2 (%.3e) < error at h=1e-1 (%.3e).", e2, e1));
    tf_check(e3 < e2, "further step reduction improves accuracy", ...
        sprintf("Expected error at h=1e-3 (%.3e) < error at h=1e-2 (%.3e).", e3, e2));
end

function case_info_history()
    f = @(x) x.^3 + 2 * x.^2 - 5 * x + 1;
    x = 1.5;
    h = 1e-5;
    [result, info] = central_difference(f, x, h);

    tf_struct_fields(info, {"method", "result", "evaluations", "status", "history"}, "info");
    tf_check(strcmp(info.method, "central_difference"), "method name", ...
        sprintf("Expected info.method == 'central_difference'; got %s.", tf_repr(info.method)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected a descriptive status; got %s.", tf_repr(info.status)));
    tf_close(info.result, result, 1e-15, "result consistency");

    tf_struct_fields(info.history, {"x", "h", "f_plus", "f_minus", "derivative"}, "info.history");
    tf_close(info.history.x, x, 1e-15, "history.x");
    tf_close(info.history.h, h, 1e-15, "history.h");
    tf_close(info.history.f_plus, f(x + h), 1e-12, "history.f_plus equals f(x+h)");
    tf_close(info.history.f_minus, f(x - h), 1e-12, "history.f_minus equals f(x-h)");
    tf_close(info.history.derivative, result, 1e-12, "history.derivative equals result");
end

function case_invalid_h()
    f = @(x) x.^2;
    tf_error(@() central_difference(f, 1, 0), "h|step|positive", "zero h rejected");
    tf_error(@() central_difference(f, 1, -1e-3), "h|step|positive", "negative h rejected");
    tf_error(@() central_difference(f, 1, NaN), "h|step|positive|finite", "NaN h rejected");
    tf_error(@() central_difference(f, 1, Inf), "h|step|positive|finite", "Inf h rejected");
    tf_error(@() central_difference(f, 1, [1e-3 1e-2]), "h|step|scalar|positive", "vector h rejected");
end

function case_invalid_x_f()
    tf_error(@() central_difference(42, 1, 1e-3), "function handle|handle", "non-handle f rejected");
    tf_error(@() central_difference(@(x) x.^2, NaN, 1e-3), "x|finite|real|scalar", "NaN x rejected");
    tf_error(@() central_difference(@(x) x.^2, Inf, 1e-3), "x|finite|real|scalar", "Inf x rejected");
    tf_error(@() central_difference(@(x) x.^2, [0 1], 1e-3), "x|finite|real|scalar", "vector x rejected");
end

function case_invalid_evaluations()
    tf_error(@() central_difference(@(x) sqrt(x), 0, 1), "finite|real|scalar", ...
        "non-real/non-finite f(x-h) rejected");
    tf_error(@() central_difference(@(x) log(x), 0, 1), "finite|real|scalar", ...
        "non-real/non-finite f(x-h) rejected for log");
    tf_error(@() central_difference(@(x) NaN, 1, 1e-3), "finite|real|scalar", ...
        "NaN function evaluation rejected");
    tf_error(@() central_difference(@(x) [x x], 1, 1e-3), "finite|real|scalar", ...
        "non-scalar function evaluation rejected");
end
