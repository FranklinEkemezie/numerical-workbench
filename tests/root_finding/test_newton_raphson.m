function results = test_newton_raphson()
% TEST_NEWTON_RAPHSON  Spec-driven tests for docs/1 - Root Finding.md, Section 4.
%
% Interface under test:
%   [root, info] = newton_raphson(f, df, x0, options)
% options fields: xtol, ftol, max_iter
% info fields: converged, iterations, residual, error, status, history

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Root Finding / Newton-Raphson (TRD Section 4)");

    base_hint = ["Implement [root, info] = newton_raphson(f, df, x0, options) in src/root_finding/newton_raphson.m " ...
        "according to docs/1 - Root Finding.md sections 2.2-2.4 and 4. " ...
        "Require an explicit derivative handle, apply x_{n+1}=x_n-f/df, detect zero derivatives and non-finite " ...
        "values, and return info with converged, iterations, residual, error, status and history."];

    tf_run_test("polynomial with known simple root", base_hint, @case_polynomial);
    tf_run_test("cubic polynomial with known root", base_hint, @case_cubic);
    tf_run_test("transcendental function with known root", base_hint, @case_transcendental);
    tf_run_test("trigonometric function with known root", base_hint, @case_trigonometric);
    tf_run_test("close initial guess converges faster than far guess", base_hint, @case_initial_guess_effect);
    tf_run_test("initial guess already satisfies residual tolerance", base_hint, @case_already_root);
    tf_run_test("zero derivative at iteration point is detected", base_hint, @case_zero_derivative);
    tf_run_test("cycling / poor convergence is reported", base_hint, @case_cycling);
    tf_run_test("extreme derivative does not silently succeed", base_hint, @case_extreme_derivative);
    tf_run_test("history records required fields", base_hint, @case_history_fields);
    tf_run_test("history follows the Newton update formula", base_hint, @case_history_formula);
    tf_run_test("custom tolerances affect convergence", base_hint, @case_custom_tolerances);
    tf_run_test("defaults and iteration limit", base_hint, @case_defaults);
    tf_run_test("invalid function handles", base_hint, @case_invalid_handles);
    tf_run_test("invalid initial value", base_hint, @case_invalid_x0);
    tf_run_test("invalid options", base_hint, @case_invalid_options);
    tf_run_test("non-finite derivative/function evaluations", base_hint, @case_invalid_evaluations);

    results = tf_summary("Root Finding / Newton-Raphson");
end

function case_polynomial()
    f = @(x) x.^2 - 2;
    df = @(x) 2 * x;
    [root, info] = newton_raphson(f, df, 1);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, sqrt(2), 1e-7, "estimated root");
    tf_close(info.residual, abs(f(root)), 1e-12, "residual equals |f(root)|");
    tf_check(info.residual <= 1e-8 || info.error <= 1e-8, "tolerance satisfied", ...
        sprintf("Expected residual <= 1e-8 or error <= 1e-8; residual=%.3e, error=%.3e.", info.residual, info.error));
    tf_check(info.iterations > 0, "iterations > 0", sprintf("Expected at least one iteration; got %d.", info.iterations));
    tf_equal(info.status, "converged", "status string");
end

function case_cubic()
    f = @(x) x.^3 - x - 2;
    df = @(x) 3 * x.^2 - 1;
    [root, info] = newton_raphson(f, df, 2, struct("xtol", 1e-12, "ftol", 1e-12));
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, 1.5213797068045676, 1e-9, "estimated root");
end

function case_transcendental()
    f = @(x) exp(-x) - x;
    df = @(x) -exp(-x) - 1;
    [root, info] = newton_raphson(f, df, 0.5);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, 0.5671432904097838, 1e-7, "estimated root");
end

function case_trigonometric()
    f = @(x) cos(x) - x;
    df = @(x) -sin(x) - 1;
    [root, info] = newton_raphson(f, df, 0.5);
    tf_check(info.converged, "converged flag", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(root, 0.7390851332151607, 1e-7, "estimated root");
end

function case_initial_guess_effect()
    f = @(x) x.^2 - 2;
    df = @(x) 2 * x;
    [r_close, i_close] = newton_raphson(f, df, 1.4);
    [r_far, i_far] = newton_raphson(f, df, 100);
    tf_check(i_close.converged && i_far.converged, "both guesses converge", ...
        sprintf("close status=%s, far status=%s.", tf_repr(i_close.status), tf_repr(i_far.status)));
    tf_check(i_close.iterations < i_far.iterations, "closer guess needs fewer iterations", ...
        sprintf("close iterations=%d, far iterations=%d.", i_close.iterations, i_far.iterations));
    tf_close(r_close, sqrt(2), 1e-6, "close root estimate");
    tf_close(r_far, sqrt(2), 1e-6, "far root estimate");
end

function case_already_root()
    f = @(x) x.^2 - 2;
    df = @(x) 2 * x;
    [root, info] = newton_raphson(f, df, sqrt(2));
    tf_close(root, sqrt(2), 1e-14, "initial guess returned as root");
    tf_check(info.converged, "converged flag", "A residual within ftol at x0 must be reported as converged.");
    tf_check(info.iterations == 0, "zero iterations", sprintf("Expected 0 iterations; got %d.", info.iterations));
    tf_check(info.residual <= 1e-8, "residual tolerance", sprintf("Expected residual <= 1e-8; got %.3e.", info.residual));
end

function case_zero_derivative()
    f = @(x) x.^2 + 1;
    df = @(x) 2 * x;
    [root, info] = newton_raphson(f, df, 0);
    tf_check(info.converged == false, "reports failure", ...
        "A zero derivative must not be treated as convergence or silently divided by zero.");
    tf_check(ischar(info.status) && ~isempty(strfind(lower(info.status), "derivative")), "status mentions derivative", ...
        sprintf("Expected status to identify a zero derivative; got %s.", tf_repr(info.status)));
    tf_check(isfinite(root), "finite returned value", "Expected a finite root/estimate even on failure.");
end

function case_cycling()
    f = @(x) x.^3 - 2 * x + 2;   % from x0 = 0 Newton cycles between 0 and 1
    df = @(x) 3 * x.^2 - 2;
    [~, info] = newton_raphson(f, df, 0, struct("max_iter", 20));
    tf_check(info.converged == false, "non-convergence reported", ...
        "Cycling without satisfying tolerances must return info.converged = false.");
    tf_check(info.iterations == 20, "iteration count equals max_iter", sprintf("Expected 20 iterations; got %d.", info.iterations));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", "Expected a descriptive termination status.");
end

function case_extreme_derivative()
    f = @(x) 1e300;
    df = @(x) 1e-12;
    [~, info] = newton_raphson(f, df, 1);
    tf_check(info.converged == false, "failure reported", ...
        "A numerically insignificant derivative / non-finite update must not be reported as successful convergence.");
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", "Expected a descriptive failure status.");
end

function case_history_fields()
    f = @(x) x.^2 - 2;
    df = @(x) 2 * x;
    [~, info] = newton_raphson(f, df, 1);
    required = {"iteration", "x", "f", "df", "dx", "residual"};
    for k = 1:numel(required)
        field = required{k};
        tf_check(isfield(info.history, field), sprintf("history.%s exists", field), ...
            sprintf("Missing history field '%s'. Required: iteration, x, f, df, dx, residual.", field));
        if isfield(info.history, field)
            tf_check(numel(info.history.(field)) == info.iterations, sprintf("history.%s length", field), ...
                sprintf("history.%s has %d entries but iterations=%d.", field, numel(info.history.(field)), info.iterations));
        end
    end
    tf_check(isequal(info.history.iteration, (1:info.iterations)'), "iteration column is 1..N", ...
        sprintf("Expected iteration column 1..%d.", info.iterations));
    tf_close(info.history.residual, abs(info.history.f), 1e-14, "residual column equals |f|");
end

function case_history_formula()
    f = @(x) x.^3 - x - 2;
    df = @(x) 3 * x.^2 - 1;
    [root, info] = newton_raphson(f, df, 2);
    x_prev = 2;
    for k = 1:info.iterations
        x_new = info.history.x(k);
        expected = x_prev - f(x_prev) / df(x_prev);
        tf_close(x_new, expected, 1e-10, sprintf("iterate %d follows Newton formula", k));
        tf_close(info.history.dx(k), x_new - x_prev, 1e-10, sprintf("dx at iteration %d", k));
        tf_close(info.history.df(k), df(x_prev), 1e-12, sprintf("derivative value at iteration %d", k));
        x_prev = x_new;
    end
    tf_close(root, x_prev, 1e-14, "returned root equals final iterate");
end

function case_custom_tolerances()
    f = @(x) x.^2 - 2;
    df = @(x) 2 * x;
    [r_coarse, i_coarse] = newton_raphson(f, df, 1, struct("xtol", 0.1));
    [r_fine, i_fine] = newton_raphson(f, df, 1, struct("xtol", 1e-12));
    tf_check(i_coarse.converged && i_fine.converged, "both runs converge", ...
        sprintf("coarse status=%s, fine status=%s.", tf_repr(i_coarse.status), tf_repr(i_fine.status)));
    tf_check(i_coarse.iterations <= i_fine.iterations, "loose tolerance does not need more iterations", ...
        sprintf("coarse iterations=%d, fine iterations=%d.", i_coarse.iterations, i_fine.iterations));
    tf_check(abs(r_coarse - sqrt(2)) >= abs(r_fine - sqrt(2)) - 1e-15, "tighter tolerance is at least as accurate", ...
        sprintf("coarse error=%.3e, fine error=%.3e.", abs(r_coarse - sqrt(2)), abs(r_fine - sqrt(2))));
end

function case_defaults()
    [root, info] = newton_raphson(@(x) x.^2 - 2, @(x) 2 * x, 1);
    tf_check(info.converged, "converged with defaults", sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_check(info.error <= 1e-8 || info.residual <= 1e-8, "default tolerance", ...
        sprintf("Expected error <= 1e-8 or residual <= 1e-8; error=%.3e, residual=%.3e.", info.error, info.residual));
    tf_check(info.iterations <= 100, "default max_iter <= 100", sprintf("Expected at most 100 iterations; got %d.", info.iterations));
    tf_close(root, sqrt(2), 1e-6, "default-options root");
end

function case_invalid_handles()
    tf_error(@() newton_raphson(1, @(x) 2 * x, 1), "function handle", "non-handle f rejected");
    tf_error(@() newton_raphson(@(x) x, 1, 1), "function handle", "non-handle df rejected");
end

function case_invalid_x0()
    tf_error(@() newton_raphson(@(x) x, @(x) 1, NaN), "finite|scalar|real", "NaN x0 rejected");
    tf_error(@() newton_raphson(@(x) x, @(x) 1, Inf), "finite|scalar|real", "Inf x0 rejected");
    tf_error(@() newton_raphson(@(x) x, @(x) 1, [1 2]), "scalar|finite|real", "vector x0 rejected");
end

function case_invalid_options()
    f = @(x) x;
    df = @(x) 1;
    tf_error(@() newton_raphson(f, df, 1, struct("xtol", 0)), "xtol|tolerance|positive", "zero xtol rejected");
    tf_error(@() newton_raphson(f, df, 1, struct("ftol", -1)), "ftol|tolerance|positive", "negative ftol rejected");
    tf_error(@() newton_raphson(f, df, 1, struct("max_iter", 0)), "max_iter|iteration|positive|integer", "zero max_iter rejected");
    tf_error(@() newton_raphson(f, df, 1, struct("max_iter", 2.5)), "max_iter|iteration|integer", "non-integer max_iter rejected");
end

function case_invalid_evaluations()
    tf_error(@() newton_raphson(@(x) sqrt(x), @(x) 1, -1), "finite|real|scalar", "non-finite f evaluation rejected");
    tf_error(@() newton_raphson(@(x) x, @(x) NaN, 1), "finite|real|scalar", "NaN derivative rejected");
    tf_error(@() newton_raphson(@(x) [x x], @(x) 1, 1), "scalar|finite|real", "non-scalar f output rejected");
end
