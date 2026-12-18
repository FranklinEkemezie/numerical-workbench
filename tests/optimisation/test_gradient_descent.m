function results = test_gradient_descent()
% TEST_GRADIENT_DESCENT  Spec tests for docs/6 - Numerical Optimisation.md, Section 4.2.
%
% Interface under test:
%   [xmin, fmin, info] = gradient_descent(f, grad_f, x0, options)
% options: alpha (0.01), grad_tol (1e-8), max_iter (1000), step_tol (1e-12)
% info: converged, iterations, function_evaluations, status, history
% history: iteration, x, f, gradient, grad_norm, alpha, dx

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Numerical Optimisation / Gradient Descent (TRD Section 4.2)");

    base_hint = ["Implement [xmin, fmin, info] = gradient_descent(f, grad_f, x0, " ...
        "options) in src/optimisation/gradient_descent.m per docs/6 - " ...
        "Numerical Optimisation.md sections 3 and 4.2. Validate handles, finite " ...
        "real x0, and options alpha/grad_tol/step_tol > 0 and max_iter positive " ...
        "integer (defaults 0.01, 1e-8, 1000, 1e-12). Apply x_{k+1}=x_k-alpha*" ...
        "grad_f(x_k), converge ONLY when ||grad_f(x)||_2 <= grad_tol, flag " ...
        "stagnation when dx <= step_tol while gradient is still too large, " ...
        "detect divergence/non-finite values, and record info and per-iteration " ...
        "history fields iteration, x, f, gradient, grad_norm, alpha, dx."];

    tf_run_test("one-dimensional quadratic (x-4)^2", base_hint, @case_quadratic_1d);
    tf_run_test("two-dimensional quadratic x^2 + 2y^2", base_hint, @case_quadratic_2d);
    tf_run_test("shifted two-dimensional quadratic", base_hint, @case_shifted_2d);
    tf_run_test("correlated two-dimensional quadratic", base_hint, @case_correlated);
    tf_run_test("poorly conditioned quadratic", base_hint, @case_poorly_conditioned);
    tf_run_test("different initial guesses reach the same minimum", base_hint, @case_initial_guesses);
    tf_run_test("learning-rate study (smaller vs larger alpha)", base_hint, @case_learning_rates);
    tf_run_test("too-large learning rate does not falsely converge", base_hint, @case_divergence);
    tf_run_test("small step alone is stagnation, not convergence", base_hint, @case_stagnation);
    tf_run_test("maximum iteration limit reached", base_hint, @case_max_iter);
    tf_run_test("function_evaluations matches actual objective calls", base_hint, @case_eval_count);
    tf_run_test("defaults apply when options omitted or empty", base_hint, @case_defaults);
    tf_run_test("output structure and history fields", base_hint, @case_info_history);
    tf_run_test("invalid function handles and initial guesses", base_hint, @case_invalid_inputs);
    tf_run_test("invalid objective and gradient evaluations", base_hint, @case_invalid_evaluations);
    tf_run_test("invalid options", base_hint, @case_invalid_options);

    results = tf_summary("Numerical Optimisation / Gradient Descent");
end

function v = col(v)
    v = v(:);
end

function case_quadratic_1d()
    f = @(x) (x - 4)^2;
    grad = @(x) 2 * (x - 4);
    opts = struct("alpha", 0.1, "grad_tol", 1e-8, "max_iter", 1000, "step_tol", 1e-12);
    [xmin, fmin, info] = gradient_descent(f, grad, 0, opts);

    tf_check(numel(xmin) == 1 && isfinite(xmin), "xmin is a finite scalar estimate", ...
        sprintf("Expected finite scalar minimiser; got %s.", tf_repr(xmin)));
    tf_close(xmin, 4, 1e-5, "1D quadratic minimiser");
    tf_close(fmin, 0, 1e-8, "1D quadratic minimum value");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence with alpha=0.1; status: %s.", tf_repr(info.status)));
    tf_close(fmin, f(xmin), 1e-12, "fmin equals f(xmin)");
    tf_check(norm(grad(xmin)) <= 1e-8 * 1.01, "final gradient norm satisfies grad_tol", ...
        sprintf("Expected ||grad|| <= 1e-8; got %.3e.", norm(grad(xmin))));
end

function case_quadratic_2d()
    f = @(x) x(1)^2 + 2 * x(2)^2;
    grad = @(x) [2 * x(1); 4 * x(2)];
    x0 = [2; -3];
    opts = struct("alpha", 0.1, "grad_tol", 1e-8, "max_iter", 1000, "step_tol", 1e-12);
    [xmin, fmin, info] = gradient_descent(f, grad, x0, opts);
    xc = col(xmin);

    tf_check(numel(xmin) == 2 && all(isfinite(xmin)), "xmin has two finite components", ...
        sprintf("Expected 2 finite components; got %s.", tf_repr(xmin)));
    tf_close(xc, [0; 0], 1e-5, "2D quadratic minimiser");
    tf_close(fmin, 0, 1e-8, "2D quadratic minimum value");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence with alpha=0.1; status: %s.", tf_repr(info.status)));
end

function case_shifted_2d()
    f = @(x) (x(1) - 2)^2 + 3 * (x(2) + 1)^2;
    grad = @(x) [2 * (x(1) - 2); 6 * (x(2) + 1)];
    opts = struct("alpha", 0.05, "grad_tol", 1e-8, "max_iter", 2000, "step_tol", 1e-12);
    [xmin, fmin, info] = gradient_descent(f, grad, [0; 0], opts);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence with alpha=0.05; status: %s.", tf_repr(info.status)));
    tf_close(col(xmin), [2; -1], 1e-5, "shifted quadratic minimiser");
    tf_close(fmin, 0, 1e-8, "shifted quadratic minimum value");
end

function case_correlated()
    f = @(x) x(1)^2 + x(1) * x(2) + x(2)^2;
    grad = @(x) [2 * x(1) + x(2); x(1) + 2 * x(2)];
    opts = struct("alpha", 0.3, "grad_tol", 1e-8, "max_iter", 1000, "step_tol", 1e-12);
    [xmin, fmin, info] = gradient_descent(f, grad, [2; -2], opts);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence for SPD correlated quadratic; status: %s.", tf_repr(info.status)));
    tf_close(col(xmin), [0; 0], 1e-5, "correlated quadratic minimiser");
    tf_close(fmin, 0, 1e-8, "correlated quadratic minimum value");
end

function case_poorly_conditioned()
    f = @(x) x(1)^2 + 100 * x(2)^2;
    grad = @(x) [2 * x(1); 200 * x(2)];
    opts = struct("alpha", 0.009, "grad_tol", 1e-6, "max_iter", 3000, "step_tol", 1e-12);
    [xmin, fmin, info] = gradient_descent(f, grad, [1; 1], opts);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence for poorly conditioned quadratic with stable alpha; status: %s.", tf_repr(info.status)));
    tf_close(col(xmin), [0; 0], 1e-4, "poorly conditioned minimiser");
    tf_close(fmin, 0, 1e-8, "poorly conditioned minimum value");
    tf_check(info.iterations > 0, "iterations recorded", ...
        sprintf("Expected positive iteration count; got %s.", tf_repr(info.iterations)));
end

function case_initial_guesses()
    f = @(x) x(1)^2 + 2 * x(2)^2;
    grad = @(x) [2 * x(1); 4 * x(2)];
    opts = struct("alpha", 0.1, "grad_tol", 1e-8, "max_iter", 1000, "step_tol", 1e-12);
    [x1, f1, i1] = gradient_descent(f, grad, [1; 1], opts);
    [x2, f2, i2] = gradient_descent(f, grad, [-5; 4], opts);

    tf_check(i1.converged && i2.converged, "both runs converge", ...
        sprintf("Statuses: %s | %s.", tf_repr(i1.status), tf_repr(i2.status)));
    tf_close(col(x1), col(x2), 1e-5, "different initial guesses reach same minimiser");
    tf_close(f1, 0, 1e-8, "first run minimum value");
    tf_close(f2, 0, 1e-8, "second run minimum value");
end

function case_learning_rates()
    f = @(x) (x - 4)^2;
    grad = @(x) 2 * (x - 4);
    base = struct("grad_tol", 1e-6, "max_iter", 3000, "step_tol", 1e-14);
    opts_small = base; opts_small.alpha = 0.02;
    opts_large = base; opts_large.alpha = 0.1;

    [xs, fs, is] = gradient_descent(f, grad, 0, opts_small);
    [xl, fl, il] = gradient_descent(f, grad, 0, opts_large);

    tf_check(is.converged && il.converged, "both learning rates converge", ...
        sprintf("Statuses: alpha=0.02: %s; alpha=0.1: %s.", tf_repr(is.status), tf_repr(il.status)));
    tf_close(xs, 4, 1e-4, "small learning rate reaches minimum");
    tf_close(xl, 4, 1e-4, "large learning rate reaches minimum");
    tf_close(fs, 0, 1e-8, "small learning rate objective value");
    tf_close(fl, 0, 1e-8, "large learning rate objective value");
    tf_check(il.iterations < is.iterations, "larger suitable learning rate takes fewer iterations", ...
        sprintf("Expected alpha=0.1 iterations (%d) < alpha=0.02 iterations (%d).", il.iterations, is.iterations));
end

function case_divergence()
    f = @(x) x^2;
    grad = @(x) 2 * x;
    opts = struct("alpha", 1.5, "grad_tol", 1e-8, "max_iter", 6, "step_tol", 1e-14);
    [xmin, fmin, info] = gradient_descent(f, grad, 1, opts);

    tf_check(info.converged == false, "divergence is not reported as convergence", ...
        sprintf("alpha=1.5 causes |1-2*alpha|=2 > 1 growth; info.converged must be false; status: %s.", tf_repr(info.status)));
    tf_check(info.iterations >= 1 && info.iterations <= 6, "iterations within the limit", ...
        sprintf("Expected 1..6 iterations; got %s.", tf_repr(info.iterations)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected a status describing divergence/oscillation/limit; got %s.", tf_repr(info.status)));
    if isfinite(xmin) && isfinite(fmin)
        tf_check(abs(xmin) >= 1 && fmin >= 1, "estimate moved away from the minimum", ...
            sprintf("Expected divergence |xmin| >= 1 and fmin >= 1; got xmin=%g, fmin=%g.", xmin, fmin));
        tf_close(fmin, f(xmin), 1e-12, "fmin evaluated at returned xmin");
    else
        tf_check(true, "non-finite divergence values are treated as non-convergence", "");
    end
end

function case_stagnation()
    f = @(x) (x - 4)^2;
    grad = @(x) 2 * (x - 4);
    opts = struct("alpha", 1e-14, "grad_tol", 1e-8, "max_iter", 100, "step_tol", 1e-12);
    [xmin, fmin, info] = gradient_descent(f, grad, 0, opts);

    tf_check(info.converged == false, "stagnation is not reported as convergence", ...
        "With alpha=1e-14, dx <= 1e-12 immediately but ||grad|| ~ 8 > grad_tol; info.converged must be false.");
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected status distinguishing stagnation; got %s.", tf_repr(info.status)));
    tf_check(info.iterations <= 5, "stagnation stops early", ...
        sprintf("Expected stagnation to stop well before max_iter=100; ran %s iterations.", tf_repr(info.iterations)));
    tf_check(abs(xmin) < 1e-8, "estimate has barely moved", ...
        sprintf("Expected |xmin| < 1e-8 after tiny steps; got %s.", tf_repr(xmin)));
    if numel(info.history.dx) > 0
        tf_check(info.history.dx(1) <= 1e-12 * 1.01, "first step is below step_tol", ...
            sprintf("Expected first dx <= 1e-12; got %.3e.", info.history.dx(1)));
    end
    tf_close(fmin, f(xmin), 1e-12, "fmin evaluated at returned xmin");
end

function case_max_iter()
    f = @(x) (x - 4)^2;
    grad = @(x) 2 * (x - 4);
    opts = struct("alpha", 0.01, "grad_tol", 1e-12, "max_iter", 5, "step_tol", 1e-14);
    [xmin, ~, info] = gradient_descent(f, grad, 0, opts);

    tf_check(info.converged == false, "max_iter stop is non-convergence", ...
        sprintf("With 5 iterations the gradient cannot meet 1e-12; info.converged must be false; status: %s.", tf_repr(info.status)));
    tf_check(info.iterations == 5, "iterations equals max_iter", ...
        sprintf("Expected exactly 5 iterations; got %s.", tf_repr(info.iterations)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected a max-iteration status; got %s.", tf_repr(info.status)));
    tf_check(norm(grad(xmin)) > 1e-12, "gradient criterion not satisfied", ...
        sprintf("Expected final gradient norm > 1e-12; got %.3e.", norm(grad(xmin))));
end

function case_eval_count()
    global GD_EVAL_COUNT
    GD_EVAL_COUNT = 0;
    f = @gd_counted_quad;
    grad = @gd_counted_grad;
    opts = struct("alpha", 0.1, "grad_tol", 1e-6, "max_iter", 300, "step_tol", 1e-14);
    [~, fmin, info] = gradient_descent(f, grad, 0, opts);
    actual = GD_EVAL_COUNT;

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_check(info.function_evaluations == actual, "reported function_evaluations equals actual calls", ...
        sprintf("Objective was called %d times, but info.function_evaluations reports %s.", ...
            actual, tf_repr(info.function_evaluations)));
    tf_close(fmin, 0, 1e-10, "minimum value during evaluation count test");
end

function y = gd_counted_quad(x)
    global GD_EVAL_COUNT
    GD_EVAL_COUNT = GD_EVAL_COUNT + 1;
    y = (x - 1)^2;
end

function g = gd_counted_grad(x)
    g = 2 * (x - 1);
end

function case_defaults()
    f = @(x) (x - 4)^2;
    grad = @(x) 2 * (x - 4);
    [x0, f0, i0] = gradient_descent(f, grad, 3.9);
    [x1, f1, i1] = gradient_descent(f, grad, 3.9, struct());
    explicit = struct("alpha", 0.01, "grad_tol", 1e-8, "max_iter", 1000, "step_tol", 1e-12);
    [x2, f2, i2] = gradient_descent(f, grad, 3.9, explicit);

    tf_check(i0.converged && i1.converged && i2.converged, "default options converge", ...
        sprintf("Statuses: omitted=%s; empty=%s; explicit=%s.", tf_repr(i0.status), tf_repr(i1.status), tf_repr(i2.status)));
    tf_close(x0, x1, 1e-12, "omitted and empty options agree");
    tf_close(x0, x2, 1e-12, "omitted and explicit defaults agree");
    tf_close(f0, f1, 1e-12, "omitted and empty options agree on fmin");
    tf_check(i0.iterations == i1.iterations && i0.iterations == i2.iterations, ...
        "same iteration count for equivalent defaults", ...
        sprintf("Iterations: omitted=%d, empty=%d, explicit=%d.", i0.iterations, i1.iterations, i2.iterations));
    tf_check(i2.iterations < 1000, "default max_iter not reached", ...
        sprintf("Expected convergence before 1000 iterations; used %d.", i2.iterations));
end

function case_info_history()
    f = @(x) (x(1) - 2)^2 + (x(2) + 1)^2;
    grad = @(x) [2 * (x(1) - 2); 2 * (x(2) + 1)];
    opts = struct("alpha", 0.1, "grad_tol", 1e-8, "max_iter", 500, "step_tol", 1e-12);
    [xmin, fmin, info] = gradient_descent(f, grad, [0; 0], opts);

    tf_struct_fields(info, {"converged", "iterations", "function_evaluations", "status", "history"}, "info");
    tf_check(islogical(info.converged), "converged is logical", ...
        sprintf("Expected logical flag; got %s (status: %s).", tf_repr(info.converged), tf_repr(info.status)));
    tf_check(isscalar(info.iterations) && info.iterations >= 0 && info.iterations == fix(info.iterations), ...
        "iterations is a non-negative integer", sprintf("Got %s.", tf_repr(info.iterations)));
    tf_check(isscalar(info.function_evaluations) && info.function_evaluations > 0 && ...
        info.function_evaluations == fix(info.function_evaluations), ...
        "function_evaluations is a positive integer", sprintf("Got %s.", tf_repr(info.function_evaluations)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Got %s.", tf_repr(info.status)));
    tf_close(fmin, f(col(xmin)), 1e-12, "fmin equals f(xmin)");

    n = info.iterations;
    tf_check(n > 0 && n < 500, "meaningful iteration count", ...
        sprintf("Expected 0 < iterations < 500 for this smooth quadratic; got %s.", tf_repr(n)));
    tf_history_fields(info, {"iteration", "x", "f", "gradient", "grad_norm", "alpha", "dx"}, n);
    if n == 0
        return;
    end
    if isfield(info.history, "iteration") && numel(info.history.iteration) == n
        tf_equal(info.history.iteration(:), (1:n)', "history iteration column is 1..N");
    end
    if isfield(info.history, "x") && numel(info.history.x) == 2 * n
        tf_check(all(isfinite(info.history.x(:))), "history iterates are finite", ...
            "Recorded solution vectors must be finite.");
    end
    if isfield(info.history, "gradient") && numel(info.history.gradient) == 2 * n
        tf_check(all(isfinite(info.history.gradient(:))), "history gradients are finite", ...
            "Recorded gradient components must be finite.");
    end
    if isfield(info.history, "f") && numel(info.history.f) == n
        tf_check(all(isfinite(info.history.f(:))), "history f values are finite", ...
            "Recorded objective values must be finite.");
    end
    if isfield(info.history, "grad_norm") && numel(info.history.grad_norm) == n
        tf_check(all(info.history.grad_norm(:) >= 0), "history grad_norm non-negative", ...
            "Gradient norm entries must be non-negative.");
    end
    if isfield(info.history, "dx") && numel(info.history.dx) == n
        tf_check(all(info.history.dx(:) >= 0), "history dx non-negative", ...
            "Solution-change norms must be non-negative.");
    end
    if isfield(info.history, "alpha") && numel(info.history.alpha) == n
        tf_close(info.history.alpha(:), 0.1 * ones(n, 1), 1e-12, "history alpha records fixed learning rate");
    end
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_check(norm(grad(col(xmin))) <= 1e-8 * 1.01, "final gradient norm satisfies grad_tol", ...
        sprintf("Expected ||grad(xmin)|| <= 1e-8; got %.3e.", norm(grad(col(xmin)))));
end

function case_invalid_inputs()
    f = @(x) x.^2;
    grad = @(x) 2 * x;
    tf_error(@() gradient_descent(42, grad, 1), "function handle|handle", "non-handle objective rejected");
    tf_error(@() gradient_descent(f, 42, 1), "function handle|handle|gradient", "non-handle gradient rejected");
    tf_error(@() gradient_descent(f, grad, NaN), "x0|initial|finite|real", "NaN x0 rejected");
    tf_error(@() gradient_descent(f, grad, [1; Inf]), "x0|initial|finite|real", "Inf in x0 rejected");
    tf_error(@() gradient_descent(f, grad, 1i), "x0|initial|finite|real", "complex x0 rejected");
    tf_error(@() gradient_descent(f, grad, []), "x0|initial|empty|finite|vector", "empty x0 rejected");
    tf_error(@() gradient_descent(f, grad, [1 2; 3 4]), "x0|initial|vector|matrix|dimension", "matrix x0 rejected");
end

function case_invalid_evaluations()
    f_ok = @(x) x.^2;
    grad_ok = @(x) 2 * x;

    tf_error(@() gradient_descent(@(x) NaN, grad_ok, 1), "finite|real|scalar|objective|evaluat", "NaN objective rejected");
    tf_error(@() gradient_descent(@(x) Inf, grad_ok, 1), "finite|real|scalar|objective|evaluat", "Inf objective rejected");
    tf_error(@() gradient_descent(@(x) [x x], grad_ok, 1), "finite|real|scalar|objective|evaluat", "vector objective rejected");
    tf_error(@() gradient_descent(@(x) 1i * x, grad_ok, 1), "finite|real|scalar|objective|evaluat", "complex objective rejected");

    tf_error(@() gradient_descent(f_ok, @(x) NaN, 1), "finite|real|gradient|evaluat", "NaN gradient rejected");
    tf_error(@() gradient_descent(f_ok, @(x) Inf, 1), "finite|real|gradient|evaluat", "Inf gradient rejected");
    tf_error(@() gradient_descent(f_ok, @(x) [1; 1], 1), "dimension|size|length|component|gradient", "gradient dimension mismatch for scalar x0 rejected");
    tf_error(@() gradient_descent(f_ok, @(x) 1, [1; 2]), "dimension|size|length|component|gradient", "gradient dimension mismatch for vector x0 rejected");
    tf_error(@() gradient_descent(f_ok, @(x) [2 * x(1); 2 * x(2)], [1; 2]), "finite|real|gradient|evaluat", "vector gradient function evaluated with scalar-style x rejected");
    tf_error(@() gradient_descent(@(x) x(1)^2 + x(2)^2, @(x) [2 * x(1) + 1i; 2 * x(2)], [1; 2]), ...
        "finite|real|gradient|evaluat", "complex gradient component rejected");
end

function case_invalid_options()
    f = @(x) x.^2;
    grad = @(x) 2 * x;
    x0 = 1;
    tf_error(@() gradient_descent(f, grad, x0, struct("alpha", 0)), "alpha|learning|rate|positive", "zero alpha rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("alpha", -0.1)), "alpha|learning|rate|positive", "negative alpha rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("alpha", NaN)), "alpha|learning|rate|finite|positive", "NaN alpha rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("grad_tol", 0)), "grad_tol|tolerance|positive", "zero grad_tol rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("grad_tol", -1e-8)), "grad_tol|tolerance|positive", "negative grad_tol rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("grad_tol", NaN)), "grad_tol|tolerance|positive|finite", "NaN grad_tol rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("step_tol", 0)), "step_tol|tolerance|positive", "zero step_tol rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("step_tol", -1e-12)), "step_tol|tolerance|positive", "negative step_tol rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("step_tol", NaN)), "step_tol|tolerance|positive|finite", "NaN step_tol rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("max_iter", 0)), "max_iter|iteration|positive|integer", "zero max_iter rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("max_iter", -3)), "max_iter|iteration|positive|integer", "negative max_iter rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("max_iter", 2.5)), "max_iter|iteration|integer", "non-integer max_iter rejected");
    tf_error(@() gradient_descent(f, grad, x0, struct("max_iter", NaN)), "max_iter|iteration|positive|integer|finite", "NaN max_iter rejected");
end
