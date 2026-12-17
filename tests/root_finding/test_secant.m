function results = test_secant()
% TEST_SECANT  Spec-driven tests for docs/1 - Root Finding.md, Section 5.
%
% Interface under test:
%   [root, info] = secant(f, x0, x1, options)
% options fields: xtol, ftol, max_iter
% info fields: converged, iterations, residual, error, status, history

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Root Finding / Secant (TRD Section 5)");

    base_hint = ["Implement [root, info] = secant(f, x0, x1, options) in src/root_finding/secant.m " ...
        "according to docs/1 - Root Finding.md sections 2.2-2.4 and 5. " ...
        "Apply the two-point secant update, detect zero denominators/non-finite iterates, and return info with " ...
        "converged, iterations, residual, error, status and history."];

    tf_run_test("polynomial with known root", base_hint, @case_polynomial);
    tf_run_test("cubic polynomial with known root", base_hint, @case_cubic);
    tf_run_test("transcendental function with known root", base_hint, @case_transcendental);
    tf_run_test("trigonometric function with known root", base_hint, @case_trigonometric);
    tf_run_test("initial approximations close to root converge faster", base_hint, @case_initial_effect);
    tf_run_test("poor initial approximations still converge or report failure clearly", base_hint, @case_poor_initial);
    tf_run_test("equal function values cause zero denominator failure", base_hint, @case_zero_denominator);
    tf_run_test("identical initial approximations rejected", base_hint, @case_identical_x0_x1);
    tf_run_test("max_iter non-convergence reported", base_hint, @case_max_iter);
    tf_run_test("residual tolerance satisfied at initial approximation", base_hint, @case_already_root);
    tf_run_test("history records required fields", base_hint, @case_history_fields);
    tf_run_test("history follows the secant update formula", base_hint, @case_history_formula);
    tf_run_test("history error estimate matches final change", base_hint, @case_error_estimate);
    tf_run_test("custom options affect accuracy", base_hint, @case_custom_options);
    tf_run_test("invalid function handle and initial values", base_hint, @case_invalid_inputs);
    tf_run_test("invalid options", base_hint, @case_invalid_options);
    tf_run_test("non-finite function evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("Root Finding / Secant");
end

function case_polynomial()
    f = @(x) x.^2 - 2;
    [root, info] = secant(f, 1, 2);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, sqrt(2), 1e-7, "estimated root");
    tf_close(info.residual, abs(f(root)), 1e-12, "residual equals |f(root)|");
    tf_check(info.iterations > 0, "iterations > 0", sprintf("Expected at least one secant iteration; got %d.", info.iterations));
    tf_equal(info.status, "converged", "status string");
end

function case_cubic()
    f = @(x) x.^3 - x - 2;
    [root, info] = secant(f, 1, 3, struct("xtol", 1e-12, "ftol", 1e-12));
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, 1.5213797068045676, 1e-9, "estimated root");
end

function case_transcendental()
    f = @(x) exp(-x) - x;
    [root, info] = secant(f, 0, 1);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, 0.5671432904097838, 1e-7, "estimated root");
end

function case_trigonometric()
    f = @(x) cos(x) - x;
    [root, info] = secant(f, 0, 1);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, 0.7390851332151607, 1e-7, "estimated root");
end

function case_initial_effect()
    f = @(x) x.^2 - 2;
    [r_close, i_close] = secant(f, 1.41, 1.42);
    [r_far, i_far] = secant(f, 0, 5);
    tf_check(i_close.converged && i_far.converged, "both pairs converge", ...
        sprintf("close status=%s, far status=%s.", tf_repr(i_close.status), tf_repr(i_far.status)));
    tf_check(i_close.iterations < i_far.iterations, "closer pair needs fewer iterations", ...
        sprintf("close iterations=%d, far iterations=%d.", i_close.iterations, i_far.iterations));
    tf_close(r_close, sqrt(2), 1e-6, "close root estimate");
    tf_close(r_far, sqrt(2), 1e-6, "far root estimate");
end

function case_poor_initial()
    f = @(x) x.^3 - x - 2;
    [root, info] = secant(f, -3, 5);
    tf_check(info.converged || info.converged == false, "convergence flag is logical", ...
        "info.converged must be a logical true/false value.");
    if info.converged
        tf_close(root, 1.5213797068045676, 1e-6, "root from poor initial approximations");
    else
        tf_check(ischar(info.status) && ~isempty(info.status), "failure status provided", ...
            "When not converged, info.status must explain why (zero denominator, non-finite, max_iter, etc.).");
    end
end

function case_zero_denominator()
    f = @(x) x.^2;
    [root, info] = secant(f, -1, 1);   % f(-1) == f(1) == 1
    tf_check(info.converged == false, "reports failure", ...
        "Equal function values give a zero denominator; this must not be divided by or reported as convergence.");
    tf_check(info.iterations == 0, "no iterations performed", ...
        sprintf("Expected failure before any update; got %d iterations.", info.iterations));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", "Expected a descriptive failure status.");
    tf_check(isfinite(root), "finite returned value", "Expected a finite estimate even on failure.");
end

function case_identical_x0_x1()
    tf_error(@() secant(@(x) x, 1, 1), "distinct|equal|differ", "x0 == x1 rejected", ...
        "Reject identical initial approximations with an error explaining they must be distinct.");
end

function case_max_iter()
    f = @(x) cos(x) - x;
    [~, info] = secant(f, 0, 1, struct("max_iter", 1));
    tf_check(info.converged == false, "non-convergence reported", ...
        "A single iteration is insufficient; info.converged must be false.");
    tf_check(info.iterations == 1, "iteration count equals max_iter", sprintf("Expected 1 iteration; got %d.", info.iterations));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", "Expected a descriptive termination status.");
end

function case_already_root()
    f = @(x) x.^2 - 2;
    [root, info] = secant(f, 1, sqrt(2));
    tf_check(info.converged, "converged flag", "An initial approximation within ftol must be reported as converged.");
    tf_check(info.iterations == 0, "zero iterations", sprintf("Expected 0 iterations; got %d.", info.iterations));
    tf_close(root, sqrt(2), 1e-14, "root returned");
    tf_check(info.residual <= 1e-8, "residual tolerance", sprintf("Expected residual <= 1e-8; got %.3e.", info.residual));
end

function case_history_fields()
    f = @(x) x.^3 - x - 2;
    [~, info] = secant(f, 1, 3);
    required = {"iteration", "x_prev", "x_cur", "f_prev", "f_cur", "x_new", "f_new", "dx", "residual"};
    for k = 1:numel(required)
        field = required{k};
        tf_check(isfield(info.history, field), sprintf("history.%s exists", field), ...
            sprintf("Missing history field '%s'.", field));
        if isfield(info.history, field)
            tf_check(numel(info.history.(field)) == info.iterations, sprintf("history.%s length", field), ...
                sprintf("history.%s has %d entries but iterations=%d.", field, numel(info.history.(field)), info.iterations));
        end
    end
    tf_check(isequal(info.history.iteration, (1:info.iterations)'), "iteration column is 1..N", ...
        sprintf("Expected iteration column 1..%d.", info.iterations));
    tf_close(info.history.residual, abs(info.history.f_new), 1e-14, "residual column equals |f_new|");
end

function case_history_formula()
    f = @(x) x.^3 - x - 2;
    [root, info] = secant(f, 1, 3);
    x_prev = 1;
    x_cur = 3;
    for k = 1:info.iterations
        expected = x_cur - f(x_cur) * (x_cur - x_prev) / (f(x_cur) - f(x_prev));
        tf_close(info.history.x_new(k), expected, 1e-9, sprintf("iterate %d follows secant formula", k));
        tf_close(info.history.dx(k), expected - x_cur, 1e-9, sprintf("dx at iteration %d", k));
        tf_close(info.history.f_cur(k), f(x_cur), 1e-10, sprintf("f_cur at iteration %d", k));
        x_prev = x_cur;
        x_cur = expected;
    end
    tf_close(root, x_cur, 1e-12, "returned root equals final iterate");
end

function case_error_estimate()
    [~, info] = secant(@(x) x.^3 - x - 2, 1, 3);
    if info.iterations > 0
        tf_close(info.error, abs(info.history.dx(end)), 1e-14, "error equals final approximation change");
    else
        tf_pass();
    end
end

function case_custom_options()
    f = @(x) x.^3 - x - 2;
    [r1, i1] = secant(f, 1, 3, struct("xtol", 1e-2, "ftol", 1e-2));
    [r2, i2] = secant(f, 1, 3, struct("xtol", 1e-12, "ftol", 1e-12));
    tf_check(i1.converged && i2.converged, "both runs converge", ...
        sprintf("coarse status=%s, fine status=%s.", tf_repr(i1.status), tf_repr(i2.status)));
    tf_check(abs(r2 - 1.5213797068045676) < abs(r1 - 1.5213797068045676), "tighter options give smaller error", ...
        sprintf("coarse error=%.3e, fine error=%.3e.", abs(r1 - 1.5213797068045676), abs(r2 - 1.5213797068045676)));
end

function case_invalid_inputs()
    tf_error(@() secant(42, 0, 1), "function handle", "non-handle f rejected");
    tf_error(@() secant(@(x) x, NaN, 1), "finite|scalar|real", "NaN x0 rejected");
    tf_error(@() secant(@(x) x, 0, Inf), "finite|scalar|real", "Inf x1 rejected");
    tf_error(@() secant(@(x) x, [0 1], 1), "scalar|finite|real", "vector x0 rejected");
end

function case_invalid_options()
    f = @(x) x - 0.5;
    tf_error(@() secant(f, 0, 1, struct("xtol", 0)), "xtol|tolerance|positive", "zero xtol rejected");
    tf_error(@() secant(f, 0, 1, struct("ftol", -1)), "ftol|tolerance|positive", "negative ftol rejected");
    tf_error(@() secant(f, 0, 1, struct("max_iter", 0)), "max_iter|iteration|positive|integer", "zero max_iter rejected");
    tf_error(@() secant(f, 0, 1, struct("max_iter", 1.5)), "max_iter|iteration|integer", "non-integer max_iter rejected");
end

function case_invalid_evaluations()
    tf_error(@() secant(@(x) NaN, 0, 1), "finite|real|scalar", "NaN evaluation rejected");
    tf_error(@() secant(@(x) log(x), -1, 1), "finite|real|scalar", "non-real/non-finite log evaluation rejected");
    tf_error(@() secant(@(x) [x x], 0, 1), "scalar|finite|real", "non-scalar evaluation rejected");
end
