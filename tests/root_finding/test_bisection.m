function results = test_bisection()
% TEST_BISECTION  Spec-driven tests for docs/1 - Root Finding.md, Section 3.
%
% Run directly with:
%   octave --eval "addpath('tests/root_finding'); test_bisection"
% or through tests/run_tests.m.
%
% The tests validate the documented interface:
%   [root, info] = bisection(f, a, b, options)
% options fields: xtol, ftol, max_iter
% info fields: converged, iterations, residual, error, status, history

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Root Finding / Bisection (TRD Section 3)");

    base_hint = ["Implement [root, info] = bisection(f, a, b, options) in src/root_finding/bisection.m " ...
        "according to docs/1 - Root Finding.md sections 2.2-2.4 and 3. " ...
        "Minimum: validate inputs, bracket a sign change, halve the interval, return root and info " ...
        "(converged, iterations, residual, error, status, history)."];

    tf_run_test("polynomial with known real root", base_hint, @case_polynomial);
    tf_run_test("transcendental function with known root", base_hint, @case_transcendental);
    tf_run_test("trigonometric function with known root", base_hint, @case_trigonometric);
    tf_run_test("root at left endpoint", base_hint, @case_left_endpoint);
    tf_run_test("root at right endpoint", base_hint, @case_right_endpoint);
    tf_run_test("interval that does not bracket a root", base_hint, @case_no_bracket);
    tf_run_test("same non-zero sign at both endpoints", base_hint, @case_same_sign);
    tf_run_test("multiple roots: interval isolates one root", base_hint, @case_multiple_roots);
    tf_run_test("interval width decreases consistently", base_hint, @case_width_decreasing);
    tf_run_test("midpoint stays inside recorded interval", base_hint, @case_midpoint_bounds);
    tf_run_test("history records required algorithm-specific fields", base_hint, @case_history_fields);
    tf_run_test("custom tolerance changes iteration count", base_hint, @case_custom_tolerance);
    tf_run_test("residual tolerance triggers convergence", base_hint, @case_residual_tolerance);
    tf_run_test("non-convergence when max_iter reached", base_hint, @case_non_convergence);
    tf_run_test("defaults apply when options omitted or empty", base_hint, @case_defaults);
    tf_run_test("invalid function handle", base_hint, @case_invalid_handle);
    tf_run_test("invalid bounds", base_hint, @case_invalid_bounds);
    tf_run_test("invalid tolerances and iteration limits", base_hint, @case_invalid_options);
    tf_run_test("non-finite or non-scalar function evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("Root Finding / Bisection");
end

function case_polynomial()
    f = @(x) x.^3 - x - 2;
    exact = 1.5213797068045676;
    opts = struct("xtol", 1e-10, "ftol", 1e-12, "max_iter", 200);
    [root, info] = bisection(f, 1, 2, opts);
    tf_close(root, exact, 1e-8, "estimated root");
    tf_check(info.converged, "converged flag", ...
        sprintf("Expected info.converged == true; got %s (status: %s).", tf_repr(info.converged), tf_repr(info.status)));
    tf_close(info.residual, abs(f(root)), 1e-12, "final residual equals |f(root)|");
    tf_check(info.iterations > 0, "iterations > 0", ...
        sprintf("Expected at least one bisection iteration; got %d.", info.iterations));
    tf_check(info.iterations == numel(info.history.iteration), "history length matches iterations", ...
        sprintf("info.iterations=%d but history has %d entries.", info.iterations, numel(info.history.iteration)));
    tf_equal(info.status, "converged", "status string");
end

function case_transcendental()
    f = @(x) exp(-x) - x;
    exact = 0.5671432904097838;
    [root, info] = bisection(f, 0, 1);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, exact, 1e-6, "estimated root within default tolerance");
    tf_check(abs(f(root)) < 1e-6, "residual tolerance", sprintf("Expected |f(root)| < 1e-6; got %.3e.", abs(f(root))));
end

function case_trigonometric()
    f = @(x) cos(x) - x;
    exact = 0.7390851332151607;
    [root, info] = bisection(f, 0, 1, struct("xtol", 1e-10, "ftol", 1e-12));
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, exact, 1e-8, "estimated root");
end

function case_left_endpoint()
    f = @(x) x - 1;
    [root, info] = bisection(f, 1, 2);
    tf_close(root, 1, 1e-12, "root equals left endpoint");
    tf_check(info.converged, "converged flag", "An endpoint root must be reported as converged.");
    tf_check(info.iterations == 0, "zero iterations", sprintf("Expected 0 iterations for endpoint root; got %d.", info.iterations));
    tf_close(info.residual, 0, 1e-12, "residual is zero");
    tf_equal(info.status, "endpoint root", "status identifies endpoint root");
    tf_check(numel(info.history.iteration) == 0, "empty history", ...
        sprintf("Expected no iterations for endpoint root; history has %d entries.", numel(info.history.iteration)));
end

function case_right_endpoint()
    f = @(x) x - 2;
    [root, info] = bisection(f, 1, 2);
    tf_close(root, 2, 1e-12, "root equals right endpoint");
    tf_check(info.converged, "converged flag", "An endpoint root must be reported as converged.");
    tf_check(info.iterations == 0, "zero iterations", sprintf("Expected 0 iterations for endpoint root; got %d.", info.iterations));
    tf_close(info.residual, 0, 1e-12, "residual is zero");
end

function case_no_bracket()
    f = @(x) x.^2 + 1;
    tf_error(@() bisection(f, 0, 2), "bracket|sign", "non-bracketing interval rejected", ...
        "Bisection must reject [a,b] when f(a) and f(b) have the same sign and neither endpoint is a root.");
end

function case_same_sign()
    f = @(x) -x.^2 - 1;
    tf_error(@() bisection(f, -2, 2), "bracket|sign", "same non-zero endpoint sign rejected", ...
        "Interval endpoints with the same non-zero sign must be rejected.");
end

function case_multiple_roots()
    f = @(x) x.^3 - x;   % roots at -1, 0, 1; interval contains only 0
    [root, info] = bisection(f, -0.9, 0.9);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, 0, 1e-6, "isolated root");
    tf_check(abs(f(root)) < 1e-6, "residual", sprintf("Expected |f(root)| < 1e-6; got %.3e.", abs(f(root))));
end

function case_width_decreasing()
    [~, info] = bisection(@(x) x.^3 - x - 2, 1, 2, struct("xtol", 1e-12, "ftol", 1e-12));
    widths = info.history.width;
    tf_check(numel(widths) == info.iterations, "recorded width per iteration", ...
        sprintf("iterations=%d but width history has %d entries.", info.iterations, numel(widths)));
    tf_check(numel(widths) > 1 && all(diff(widths) < 0), "strictly decreasing widths", ...
        sprintf("Expected every interval width to be smaller than the previous one; widths: %s", tf_repr(widths)));
    tf_check(all(widths > 0), "positive widths", sprintf("Expected all widths positive; widths: %s", tf_repr(widths)));
    if numel(widths) > 1
        tf_close(widths(2:end), widths(1:end-1) / 2, 1e-12, "each bisection halves the width");
    end
end

function case_midpoint_bounds()
    [~, info] = bisection(@(x) x.^3 - x - 2, 1, 2);
    tf_check(all(info.history.c >= info.history.a), "midpoint >= lower bound", "Each recorded midpoint must lie inside its recorded interval.");
    tf_check(all(info.history.c <= info.history.b), "midpoint <= upper bound", "Each recorded midpoint must lie inside its recorded interval.");
    tf_close(info.history.c, (info.history.a + info.history.b) / 2, 1e-12, "midpoint equals (a+b)/2");
end

function case_history_fields()
    [~, info] = bisection(@(x) x.^3 - x - 2, 1, 2);
    required = {"iteration", "a", "b", "c", "width"};
    for k = 1:numel(required)
        f = required{k};
        tf_check(isfield(info.history, f), sprintf("history.%s exists", f), ...
            sprintf("Missing required history field '%s'. Required fields: iteration, a, b, c, f, width.", f));
        if isfield(info.history, f)
            tf_check(numel(info.history.(f)) == info.iterations, sprintf("history.%s length", f), ...
                sprintf("history.%s has %d entries but info.iterations=%d.", f, numel(info.history.(f)), info.iterations));
        end
    end
    tf_check(all(isfield(info.history, {"f", "error"})), "history f and error fields", ...
        "The history should also record function values and error estimates per section 2.3.");
end

function case_custom_tolerance()
    f = @(x) x.^3 - x - 2;
    [r_coarse, i_coarse] = bisection(f, 1, 2, struct("xtol", 1e-2, "ftol", 1e-14));
    [r_fine, i_fine] = bisection(f, 1, 2, struct("xtol", 1e-10, "ftol", 1e-14));
    tf_check(i_coarse.converged && i_fine.converged, "both runs converged", ...
        sprintf("Coarse status: %s; fine status: %s.", tf_repr(i_coarse.status), tf_repr(i_fine.status)));
    tf_check(i_coarse.iterations < i_fine.iterations, "looser tolerance uses fewer iterations", ...
        sprintf("coarse iterations=%d, fine iterations=%d.", i_coarse.iterations, i_fine.iterations));
end

function case_residual_tolerance()
    f = @(x) x - 0.5;
    opts = struct("xtol", 1e-14, "ftol", 1e-3);
    [root, info] = bisection(f, 0, 1, opts);
    tf_check(info.converged, "converged flag", sprintf("Residual criterion should trigger convergence; status: %s.", tf_repr(info.status)));
    tf_check(abs(f(root)) <= 1e-3, "residual satisfies ftol", sprintf("Expected |f(root)| <= 1e-3; got %.3e.", abs(f(root))));
end

function case_non_convergence()
    f = @(x) x.^3 - x - 2;
    opts = struct("xtol", 1e-14, "ftol", 1e-14, "max_iter", 2);
    [root, info] = bisection(f, 1, 2, opts);
    tf_check(info.converged == false, "records non-convergence", ...
        "A run stopped by max_iter before meeting tolerances must return info.converged == false.");
    tf_check(info.iterations == 2, "iteration count equals max_iter", sprintf("Expected 2 iterations; got %d.", info.iterations));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", "Expected a descriptive info.status string.");
    tf_check(isfinite(root), "finite root estimate", "Expected the last midpoint to be returned even when not converged.");
end

function case_defaults()
    [r1, i1] = bisection(@(x) x.^3 - x - 2, 1, 2);
    [r2, i2] = bisection(@(x) x.^3 - x - 2, 1, 2, struct());
    [r3, i3] = bisection(@(x) x.^3 - x - 2, 1, 2, []);
    tf_close(r1, r2, 1e-15, "empty struct options equal omitted options");
    tf_close(r2, r3, 1e-15, "empty [] options equal omitted options");
    tf_check(i1.converged && i2.converged && i3.converged, "all runs converged", ...
        "Default options must converge on x^3-x-2 over [1,2].");
    tf_check(i1.iterations == i2.iterations && i2.iterations == i3.iterations, "same iteration count", ...
        "Omitted, empty struct and [] options should all use the documented defaults.");
    tf_check(i1.error <= 1e-8 || i1.residual <= 1e-8, "default tolerance satisfied", ...
        sprintf("Expected error or residual <= 1e-8 by default; error=%.3e, residual=%.3e.", i1.error, i1.residual));
end

function case_invalid_handle()
    tf_error(@() bisection(42, 0, 1), "function handle", "non-handle f rejected", ...
        "Validate that f isa function_handle and raise an error mentioning 'function handle'.");
end

function case_invalid_bounds()
    tf_error(@() bisection(@(x) x, 1, 1), "a.*b|strict|less|lower", "a == b rejected");
    tf_error(@() bisection(@(x) x, 2, 1), "a.*b|strict|less|lower", "a > b rejected");
    tf_error(@() bisection(@(x) x, NaN, 1), "finite|scalar|real", "NaN bound rejected");
    tf_error(@() bisection(@(x) x, -Inf, 1), "finite|scalar|real", "Inf bound rejected");
    tf_error(@() bisection(@(x) x, [0 1], 2), "scalar|finite|real", "non-scalar bound rejected");
end

function case_invalid_options()
    f = @(x) x - 0.5;
    tf_error(@() bisection(f, 0, 1, struct("xtol", 0)), "xtol|tolerance|positive", "zero xtol rejected");
    tf_error(@() bisection(f, 0, 1, struct("xtol", -1)), "xtol|tolerance|positive", "negative xtol rejected");
    tf_error(@() bisection(f, 0, 1, struct("ftol", 0)), "ftol|tolerance|positive", "zero ftol rejected");
    tf_error(@() bisection(f, 0, 1, struct("ftol", Inf)), "ftol|tolerance|positive|finite", "infinite ftol rejected");
    tf_error(@() bisection(f, 0, 1, struct("max_iter", 0)), "max_iter|iteration|positive|integer", "zero max_iter rejected");
    tf_error(@() bisection(f, 0, 1, struct("max_iter", 1.5)), "max_iter|iteration|integer", "non-integer max_iter rejected");
    tf_error(@() bisection(f, 0, 1, struct("max_iter", -3)), "max_iter|iteration|positive|integer", "negative max_iter rejected");
end

function case_invalid_evaluations()
    tf_error(@() bisection(@(x) NaN, 0, 1), "finite|real|scalar", "NaN function evaluation rejected");
    tf_error(@() bisection(@(x) log(x), -1, 1), "finite|real|scalar", "non-real/NaN from log rejected");
    tf_error(@() bisection(@(x) [x x], 0, 1), "scalar|finite|real", "non-scalar function output rejected");
    tf_error(@() bisection(@(x) 1i * x, 0, 1), "real|scalar|finite", "complex function output rejected");
end
