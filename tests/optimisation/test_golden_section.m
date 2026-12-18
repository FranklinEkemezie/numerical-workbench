function results = test_golden_section()
% TEST_GOLDEN_SECTION  Spec tests for docs/6 - Numerical Optimisation.md, Section 4.1.
%
% Interface under test:
%   [xmin, fmin, info] = golden_section(f, a, b, options)
% options: tol (default 1e-8), max_iter (default 100)
% info: converged, iterations, function_evaluations, status, history
% history: iteration, a, b, x1, x2, f1, f2, width

    global GS_EVAL_COUNT

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Numerical Optimisation / Golden-Section Search (TRD Section 4.1)");

    base_hint = ["Implement [xmin, fmin, info] = golden_section(f, a, b, options) " ...
        "in src/optimisation/golden_section.m per docs/6 - Numerical " ...
        "Optimisation.md sections 3 and 4.1. Validate finite real a < b, " ...
        "function handle f returning finite real scalars, tol > 0 and positive " ...
        "integer max_iter (defaults tol=1e-8, max_iter=100). Use the golden " ...
        "ratio phi=(1+sqrt(5))/2, reuse the surviving interior value, stop " ...
        "only when b-a <= tol, evaluate fmin at xmin=(a+b)/2, and report " ...
        "converged/iterations/function_evaluations/status/history fields " ...
        "iteration, a, b, x1, x2, f1, f2, width."];

    tf_run_test("quadratic minimum (x-3)^2 + 2", base_hint, @case_quadratic_1);
    tf_run_test("shifted quadratic 2(x+2)^2 + 5", base_hint, @case_quadratic_2);
    tf_run_test("trigonometric minimum on a unimodal interval", base_hint, @case_trigonometric);
    tf_run_test("minimum close to an interval boundary", base_hint, @case_near_boundary);
    tf_run_test("multimodal interval returns a consistent local estimate", base_hint, @case_multimodal);
    tf_run_test("reuse keeps function evaluations low", base_hint, @case_evaluation_reuse);
    tf_run_test("function_evaluations matches actual objective calls", base_hint, @case_eval_count);
    tf_run_test("maximum iteration limit reached", base_hint, @case_max_iter);
    tf_run_test("defaults apply when options omitted or empty", base_hint, @case_defaults);
    tf_run_test("output structure and convergence history", base_hint, @case_info_history);
    tf_run_test("invalid bounds and function handle", base_hint, @case_invalid_bounds);
    tf_run_test("non-finite or invalid objective evaluations", base_hint, @case_invalid_evaluations);
    tf_run_test("invalid options", base_hint, @case_invalid_options);

    results = tf_summary("Numerical Optimisation / Golden-Section Search");
end

function case_quadratic_1()
    f = @(x) (x - 3).^2 + 2;
    opts = struct("tol", 1e-9, "max_iter", 100);
    [xmin, fmin, info] = golden_section(f, 0, 6, opts);

    tf_close(xmin, 3, 1e-5, "estimated minimiser of (x-3)^2+2");
    tf_close(fmin, 2, 1e-8, "minimum value of (x-3)^2+2");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence within 100 iterations; status: %s.", tf_repr(info.status)));
    tf_close(fmin, f(xmin), 1e-12, "fmin is evaluated at returned xmin");
    tf_check(abs(xmin - 3) < 1e-4, "estimated minimiser accuracy", ...
        sprintf("Expected |xmin - 3| < 1e-4; got %.3e.", abs(xmin - 3)));
end

function case_quadratic_2()
    f = @(x) 2 * (x + 2).^2 + 5;
    [xmin, fmin, info] = golden_section(f, -5, 1, struct("tol", 1e-9, "max_iter", 200));

    tf_close(xmin, -2, 1e-5, "estimated minimiser of 2(x+2)^2+5");
    tf_close(fmin, 5, 1e-8, "minimum value of 2(x+2)^2+5");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
end

function case_trigonometric()
    f = @(x) sin(x);
    exact_x = -pi / 2;
    [xmin, fmin, info] = golden_section(f, -3, 0, struct("tol", 1e-9, "max_iter", 200));

    tf_close(xmin, exact_x, 1e-4, "sin(x) minimiser on [-3, 0]");
    tf_close(fmin, -1, 1e-8, "sin(x) minimum value");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence on unimodal [-3, 0]; status: %s.", tf_repr(info.status)));
end

function case_near_boundary()
    f = @(x) (x - 0.01).^2;
    [xmin, fmin, info] = golden_section(f, 0, 1, struct("tol", 1e-10, "max_iter", 200));

    tf_close(xmin, 0.01, 1e-5, "interior minimum close to the left boundary");
    tf_close(fmin, 0, 1e-8, "minimum value near boundary");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
end

function case_multimodal()
    % f(x) = (x^2 - 4)^2 + 0.2*x has two unequal local minima on [-3, 3].
    % The golden-section procedure contracts to an interval, but unimodality
    % cannot be assumed; it must at least return a finite point inside the
    % interval with a matching objective value.
    f = @(x) (x.^2 - 4).^2 + 0.2 * x;
    [xmin, fmin, info] = golden_section(f, -3, 3, struct("tol", 1e-8, "max_iter", 300));

    tf_check(isscalar(xmin) && isfinite(xmin) && xmin >= -3 && xmin <= 3, ...
        "returned minimiser lies inside the search interval", ...
        sprintf("Expected finite scalar in [-3, 3]; got %s.", tf_repr(xmin)));
    tf_check(isfinite(fmin), "returned objective value is finite", ...
        sprintf("Expected finite fmin; got %s.", tf_repr(fmin)));
    tf_close(fmin, f(xmin), 1e-12, "fmin equals f(xmin)");
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));
end

function case_evaluation_reuse()
    f = @(x) (x - 3).^2 + 2;
    [~, ~, info] = golden_section(f, 0, 6, struct("tol", 1e-10, "max_iter", 200));

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_check(info.iterations > 10, "meaningful iteration count", ...
        sprintf("Expected more than 10 interval reductions for tol=1e-10 on width 6; got %d.", info.iterations));
    % Two initial evaluations, one new evaluation per reduction, and one final
    % evaluation at xmin give at most iterations + 3 objective evaluations.
    tf_check(info.function_evaluations <= info.iterations + 3, ...
        "surviving interior point is reused", ...
        sprintf("With value reuse, evaluations should be <= iterations + 3 = %d (one new interior evaluation per iteration plus initial/final); got %d.", ...
            info.iterations + 3, info.function_evaluations));
    tf_check(info.function_evaluations >= info.iterations + 1, ...
        "evaluation count is consistent", ...
        sprintf("Expected at least iterations + 1 = %d evaluations; got %d.", ...
            info.iterations + 1, info.function_evaluations));
end

function case_eval_count()
    global GS_EVAL_COUNT
    GS_EVAL_COUNT = 0;
    [~, ~, info] = golden_section(@gs_counted_quad, 0, 6, struct("tol", 1e-6, "max_iter", 100));
    actual = GS_EVAL_COUNT;

    tf_check(info.function_evaluations == actual, "reported function_evaluations equals actual calls", ...
        sprintf("Objective was called %d times, but info.function_evaluations reports %s.", ...
            actual, tf_repr(info.function_evaluations)));
    tf_check(actual >= 3, "objective was actually evaluated", ...
        sprintf("Expected at least initial interior and final evaluations; got %d calls.", actual));
end

function y = gs_counted_quad(x)
    global GS_EVAL_COUNT
    GS_EVAL_COUNT = GS_EVAL_COUNT + 1;
    y = (x - 3)^2 + 2;
end

function case_max_iter()
    f = @(x) (x - 3).^2 + 2;
    opts = struct("tol", 1e-14, "max_iter", 2);
    [xmin, fmin, info] = golden_section(f, 0, 6, opts);

    tf_check(info.converged == false, "non-convergence reported", ...
        "With tol=1e-14 and max_iter=2 the interval cannot shrink enough; info.converged must be false.");
    tf_check(info.iterations == 2, "iterations equals max_iter", ...
        sprintf("Expected exactly 2 iterations; got %s.", tf_repr(info.iterations)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));
    tf_check(isfinite(xmin) && fmin == f(xmin), "estimated minimiser/value remain consistent", ...
        sprintf("Expected finite xmin with fmin=f(xmin); got xmin=%s, fmin=%s.", tf_repr(xmin), tf_repr(fmin)));
    tf_check(numel(info.history.width) == 2 && info.history.width(end) > 1e-14, ...
        "history width still exceeds tolerance", ...
        sprintf("Expected 2 recorded widths with final width > 1e-14; got %s.", tf_repr(info.history.width)));
end

function case_defaults()
    f = @(x) (x - 3).^2 + 2;
    [x0, f0, i0] = golden_section(f, 0, 6);
    [x1, f1, i1] = golden_section(f, 0, 6, struct());
    [x2, f2, i2] = golden_section(f, 0, 6, struct("tol", 1e-8, "max_iter", 100));

    tf_check(i0.converged && i1.converged && i2.converged, "default options converge", ...
        sprintf("Defaults (tol=1e-8, max_iter=100) should converge on this quadratic; statuses: %s | %s | %s.", ...
            tf_repr(i0.status), tf_repr(i1.status), tf_repr(i2.status)));
    tf_close(x0, x1, 1e-12, "omitted and empty options agree on xmin");
    tf_close(x0, x2, 1e-12, "omitted and explicit defaults agree on xmin");
    tf_close(f0, f1, 1e-12, "omitted and empty options agree on fmin");
    tf_check(i0.iterations == i1.iterations && i0.iterations == i2.iterations, ...
        "omitted and explicit defaults use the same iterations", ...
        sprintf("Iterations: omitted=%d, empty=%d, explicit=%d.", i0.iterations, i1.iterations, i2.iterations));
    if numel(i2.history.width) == i2.iterations && i2.iterations > 0
        tf_check(i2.history.width(end) <= 1e-8, "default tolerance satisfied", ...
            sprintf("Expected final interval width <= 1e-8; got %.3e.", i2.history.width(end)));
    end
end

function case_info_history()
    f = @(x) (x - 3).^2 + 2;
    [xmin, fmin, info] = golden_section(f, 0, 6, struct("tol", 1e-7, "max_iter", 100));

    tf_struct_fields(info, {"converged", "iterations", "function_evaluations", "status", "history"}, "info");
    tf_check(islogical(info.converged), "converged is logical", ...
        sprintf("Expected logical flag; got %s.", tf_repr(info.converged)));
    tf_check(isscalar(info.iterations) && info.iterations >= 0 && info.iterations == fix(info.iterations), ...
        "iterations is a non-negative integer", ...
        sprintf("Got %s.", tf_repr(info.iterations)));
    tf_check(isscalar(info.function_evaluations) && info.function_evaluations > 0 && ...
        info.function_evaluations == fix(info.function_evaluations), ...
        "function_evaluations is a positive integer", ...
        sprintf("Got %s.", tf_repr(info.function_evaluations)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Got %s.", tf_repr(info.status)));

    n = info.iterations;
    tf_check(n > 0, "iterations > 0", ...
        sprintf("Expected at least one iteration; got %s.", tf_repr(n)));
    tf_history_fields(info, {"iteration", "a", "b", "x1", "x2", "f1", "f2", "width"}, n);
    if n == 0 || ~isstruct(info.history)
        return;
    end
    if isfield(info.history, "iteration") && numel(info.history.iteration) == n
        tf_equal(info.history.iteration(:), (1:n)', "history iteration column is 1..N");
    end
    if isfield(info.history, "a") && isfield(info.history, "b") && isfield(info.history, "width") && ...
            numel(info.history.a) == n && numel(info.history.b) == n && numel(info.history.width) == n
        a_hist = info.history.a(:);
        b_hist = info.history.b(:);
        w_hist = info.history.width(:);
        tf_close(w_hist, b_hist - a_hist, 1e-10, "history width equals b - a");
        tf_check(all(w_hist > 0), "history widths are positive", ...
            "Every recorded search interval must have positive width.");
        if n > 1
            tf_check(all(diff(w_hist) <= 1e-12), "history widths are non-increasing", ...
                sprintf("Interval widths must contract: %s.", tf_repr(w_hist')));
        end
        tf_close(xmin, (a_hist(end) + b_hist(end)) / 2, 1e-10, "xmin equals midpoint of final recorded interval");
    end
    if isfield(info.history, "x1") && isfield(info.history, "x2") && ...
            isfield(info.history, "a") && isfield(info.history, "b") && numel(info.history.x1) == n
        a_hist = info.history.a(:);
        b_hist = info.history.b(:);
        x1h = info.history.x1(:);
        x2h = info.history.x2(:);
        tf_check(all(x1h > a_hist & x1h < b_hist) && all(x2h > a_hist & x2h < b_hist), ...
            "interior points lie strictly inside recorded intervals", ...
            "At every recorded iteration a < x1, x2 < b must hold.");
        tf_check(all(x1h < x2h), "x1 < x2 in every recorded iteration", ...
            "Golden-section interior points must be ordered x1 < x2.");
    end
    if info.converged && isfield(info.history, "width") && numel(info.history.width) == n
        tf_check(info.history.width(end) <= 1e-7, "converged history width satisfies tol", ...
            sprintf("Expected final recorded width <= 1e-7; got %.3e.", info.history.width(end)));
    end
    tf_close(fmin, f(xmin), 1e-12, "fmin equals f(xmin)");
end

function case_invalid_bounds()
    f = @(x) x.^2;
    tf_error(@() golden_section(f, 1, 1), "a|b|less|order|bounds|strict", "equal bounds rejected");
    tf_error(@() golden_section(f, 2, 1), "a|b|less|order|bounds|strict", "reversed bounds rejected");
    tf_error(@() golden_section(f, NaN, 1), "finite|real|a|bound", "NaN lower bound rejected");
    tf_error(@() golden_section(f, 0, Inf), "finite|real|b|bound", "Inf upper bound rejected");
    tf_error(@() golden_section(f, [0 1], 2), "scalar|a|bound|finite", "vector lower bound rejected");
    tf_error(@() golden_section(42, 0, 1), "function handle|handle", "non-handle objective rejected");
end

function case_invalid_evaluations()
    tf_error(@() golden_section(@(x) NaN, 0, 1), "finite|real|scalar|evaluat", "NaN objective value rejected");
    tf_error(@() golden_section(@(x) Inf, 0, 1), "finite|real|scalar|evaluat", "Inf objective value rejected");
    tf_error(@() golden_section(@(x) [x x], 0, 1), "finite|real|scalar|evaluat", "non-scalar objective value rejected");
    tf_error(@() golden_section(@(x) 1i * x, 0, 1), "finite|real|scalar|evaluat", "complex objective value rejected");
end

function case_invalid_options()
    f = @(x) x.^2;
    tf_error(@() golden_section(f, 0, 1, struct("tol", 0)), "tol|tolerance|positive", "zero tol rejected");
    tf_error(@() golden_section(f, 0, 1, struct("tol", -1e-3)), "tol|tolerance|positive", "negative tol rejected");
    tf_error(@() golden_section(f, 0, 1, struct("tol", NaN)), "tol|tolerance|positive|finite", "NaN tol rejected");
    tf_error(@() golden_section(f, 0, 1, struct("max_iter", 0)), "max_iter|iteration|positive|integer", "zero max_iter rejected");
    tf_error(@() golden_section(f, 0, 1, struct("max_iter", -5)), "max_iter|iteration|positive|integer", "negative max_iter rejected");
    tf_error(@() golden_section(f, 0, 1, struct("max_iter", 2.5)), "max_iter|iteration|integer", "non-integer max_iter rejected");
    tf_error(@() golden_section(f, 0, 1, struct("max_iter", NaN)), "max_iter|iteration|positive|integer|finite", "NaN max_iter rejected");
end
