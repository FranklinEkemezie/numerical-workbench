function results = test_jacobi()
% TEST_JACOBI  Spec tests for docs/2 - Linear Algebra.md, Section 4.2.
%
% Interface under test:
%   [x, info] = jacobi(A, b, x0, options)
% options: tol (default 1e-8), max_iter (default 100)
% info: converged, iterations, residual, relative_residual, status, history

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Linear Algebra / Jacobi (TRD Section 4.2)");

    base_hint = ["Implement [x, info] = jacobi(A, b, x0, options) in " ...
        "src/linear_algebra/jacobi.m per docs/2 - Linear Algebra.md section 4.2. " ...
        "Validate square A, b, x0, diagonal entries and options; compute the next " ...
        "iterate simultaneously from the previous iterate; stop only when the " ...
        "residual norm satisfies tol, and otherwise report info.converged=false."];

    tf_run_test("strictly diagonally dominant system", base_hint, @case_diagonally_dominant);
    tf_run_test("symmetric positive-definite system", base_hint, @case_spd);
    tf_run_test("system with known exact solution", base_hint, @case_known_solution);
    tf_run_test("different initial guesses reach the same solution", base_hint, @case_initial_guess);
    tf_run_test("non-convergence within iteration limit", base_hint, @case_non_convergence);
    tf_run_test("zero diagonal element rejected", base_hint, @case_zero_diagonal);
    tf_run_test("numerically insignificant diagonal rejected", base_hint, @case_tiny_diagonal);
    tf_run_test("row-vector b and row-vector x0 are normalised", base_hint, @case_row_inputs);
    tf_run_test("residual criterion controls convergence", base_hint, @case_residual_criterion);
    tf_run_test("output information and relative residual", base_hint, @case_info_structure);
    tf_run_test("history records per-iteration fields", base_hint, @case_history);
    tf_run_test("defaults apply when options omitted or empty", base_hint, @case_defaults);
    tf_run_test("invalid matrix, vector and initial guess inputs", base_hint, @case_invalid_inputs);
    tf_run_test("invalid options", base_hint, @case_invalid_options);

    results = tf_summary("Linear Algebra / Jacobi");
end

function case_diagonally_dominant()
    A = [10 -1 2 0; -1 11 -1 3; 2 -1 10 -1; 0 3 -1 8];
    exact = [1; 2; -1; 3];
    b = A * exact;
    opts = struct("tol", 1e-10, "max_iter", 500);
    [x, info] = jacobi(A, b, zeros(4, 1), opts);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Jacobi should converge for a strictly diagonally dominant matrix; status: %s.", tf_repr(info.status)));
    tf_close(x, exact, 1e-6, "solution of strictly diagonally dominant system");
    tf_check(info.residual <= 1e-8, "small residual", ...
        sprintf("Expected residual <= 1e-8; got %.3e.", info.residual));
    tf_check(info.iterations > 0 && info.iterations <= 500, "iteration count in range", ...
        sprintf("Expected 0 < iterations <= 500; got %d.", info.iterations));
end

function case_spd()
    A = [4 1 0; 1 3 1; 0 1 2];
    exact = [1; -1; 2];
    b = A * exact;
    opts = struct("tol", 1e-10, "max_iter", 500);
    [x, info] = jacobi(A, b, [0; 0; 0], opts);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Jacobi should converge on this SPD, diagonally dominant system; status: %s.", tf_repr(info.status)));
    tf_close(x, exact, 1e-6, "SPD system solution");
    tf_check(info.residual <= 1e-8, "small residual", ...
        sprintf("Expected residual <= 1e-8; got %.3e.", info.residual));
end

function case_known_solution()
    A = [5 -1 0; -1 5 -1; 0 -1 5];
    exact = [2; 1; -3];
    b = A * exact;
    [x, info] = jacobi(A, b, [1; 1; 1], struct("tol", 1e-10, "max_iter", 300));

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence; status: %s.", tf_repr(info.status)));
    tf_close(x, exact, 1e-6, "known exact solution");
end

function case_initial_guess()
    A = [8 -1 0; -1 8 -1; 0 -1 8];
    exact = [1; -2; 3];
    b = A * exact;
    opts = struct("tol", 1e-9, "max_iter", 300);
    [x_zero, info_zero] = jacobi(A, b, zeros(3, 1), opts);
    [x_far, info_far] = jacobi(A, b, 20 * ones(3, 1), opts);

    tf_check(info_zero.converged && info_far.converged, "both runs converge", ...
        sprintf("initial guesses should both converge; statuses: %s, %s.", tf_repr(info_zero.status), tf_repr(info_far.status)));
    tf_close(x_zero, exact, 1e-6, "solution from zero initial guess");
    tf_close(x_far, exact, 1e-6, "solution from distant initial guess");
end

function case_non_convergence()
    A = [1 2; 2 1];
    b = [1; 1];
    opts = struct("tol", 1e-10, "max_iter", 5);
    [~, info] = jacobi(A, b, [0; 0], opts);

    tf_check(info.converged == false, "non-convergence reported", ...
        "Jacobi diverges for this matrix; it must not report convergence within 5 iterations.");
    tf_check(info.iterations == 5, "iteration count equals max_iter", ...
        sprintf("Expected exactly 5 iterations; got %d.", info.iterations));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        "Non-convergence must include a descriptive info.status.");
end

function case_zero_diagonal()
    A = [0 1; 1 0];
    b = [1; 1];
    tf_error(@() jacobi(A, b, [0; 0]), "diagonal|zero|divide", "zero diagonal element rejected");
end

function case_tiny_diagonal()
    A = [1e-300 1; 1 1];
    b = [1; 1];
    tf_error(@() jacobi(A, b, [0; 0]), "diagonal|insignificant|zero|small", ...
        "numerically insignificant diagonal element rejected");
end

function case_row_inputs()
    A = [4 1; 1 3];
    exact = [1; 2];
    b = A * exact;
    [x, info] = jacobi(A, b', [0 0], struct("tol", 1e-10, "max_iter", 200));

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence with row-vector inputs; status: %s.", tf_repr(info.status)));
    tf_check(isequal(size(x), [2 1]), "column solution returned", ...
        sprintf("Expected x as 2-by-1; got %s.", mat2str(size(x))));
    tf_close(x, exact, 1e-7, "solution with row-vector b and x0");
end

function case_residual_criterion()
    % One iteration is deliberately insufficient to satisfy tol.
    A = [4 1; 1 3];
    b = [5; 4];   % exact solution [1; 1]
    opts = struct("tol", 1e-30, "max_iter", 1);
    [~, info] = jacobi(A, b, [0; 0], opts);

    tf_check(info.converged == false, "residual criterion required", ...
        "A single iteration does not reduce the residual below 1e-30; info.converged must be false.");
    tf_check(info.iterations == 1, "one iteration performed", ...
        sprintf("Expected 1 iteration; got %d.", info.iterations));
    tf_check(info.residual > 1e-30, "reported residual reflects tolerance failure", ...
        sprintf("Expected residual > 1e-30; got %.3e.", info.residual));
end

function case_info_structure()
    A = [4 1; 1 3];
    b = [5; 4];
    [x, info] = jacobi(A, b, [0; 0], struct("tol", 1e-10, "max_iter", 100));

    tf_struct_fields(info, {"converged", "iterations", "residual", "relative_residual", "status", "history"}, "info");
    tf_check(isscalar(info.residual) && isfinite(info.residual) && info.residual >= 0, ...
        "residual is non-negative finite scalar", sprintf("Got residual %s.", tf_repr(info.residual)));
    tf_close(info.residual, norm(A * x - b), 1e-10, "residual equals ||A*x - b||_2");
    denom = norm(A, 2) * norm(x, 2) + norm(b, 2);
    if denom > 0
        expected_rel = norm(A * x - b) / denom;
    else
        expected_rel = 0;
    end
    tf_close(info.relative_residual, expected_rel, 1e-10, "relative_residual formula");
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", "info.status must be descriptive.");
end

function case_history()
    A = [10 -1 2; -1 11 -1; 2 -1 10];
    exact = [1; 2; -1];
    b = A * exact;
    [~, info] = jacobi(A, b, zeros(3, 1), struct("tol", 1e-10, "max_iter", 300));

    tf_check(info.iterations > 0, "iterations > 0", ...
        sprintf("Expected at least one iteration; got %d.", info.iterations));
    tf_history_fields(info, {"iteration", "x", "residual", "dx"}, info.iterations);
    tf_equal(size(info.history.x), [info.iterations, 3], "history.x has one row per iteration and one column per unknown");
    if isfield(info.history, "iteration") && numel(info.history.iteration) == info.iterations
        tf_equal(info.history.iteration(:), (1:info.iterations)', "history iteration column is 1..N");
    end
    if isfield(info.history, "residual") && numel(info.history.residual) == info.iterations
        tf_close(info.history.residual(end), info.residual, 1e-12, "final history residual matches info.residual");
        tf_check(all(info.history.residual >= 0), "history residuals non-negative", ...
            "Every recorded residual norm must be non-negative.");
    end
    if isfield(info.history, "dx")
        tf_check(all(info.history.dx >= 0), "history dx non-negative", ...
            "Every recorded solution change norm must be non-negative.");
    end
end

function case_defaults()
    A = [10 -1 2; -1 11 -1; 2 -1 10];
    exact = [1; 2; -1];
    b = A * exact;
    [x1, i1] = jacobi(A, b, zeros(3, 1));
    [x2, i2] = jacobi(A, b, zeros(3, 1), struct());

    tf_check(i1.converged && i2.converged, "default options converge", ...
        sprintf("Defaults (tol=1e-8, max_iter=100) should converge; statuses: %s, %s.", tf_repr(i1.status), tf_repr(i2.status)));
    tf_close(x1, x2, 1e-10, "omitted and empty options give same solution");
    tf_check(i1.iterations == i2.iterations, "same iteration count for defaults", ...
        sprintf("omitted options used %d iterations, empty struct used %d.", i1.iterations, i2.iterations));
    tf_close(x1, exact, 1e-5, "default-options solution accuracy");
end

function case_invalid_inputs()
    tf_error(@() jacobi([], [1; 2], [0; 0]), "empty|square|matrix", "empty A rejected");
    tf_error(@() jacobi(zeros(2, 3), [1; 2], [0; 0]), "square", "non-square A rejected");
    tf_error(@() jacobi([2 1; 1 2], [1; 2; 3], [0; 0]), "dimension|rows|length|match|vector", "b length mismatch rejected");
    tf_error(@() jacobi([2 1; 1 2], [1; 2], [0; 0; 0]), "dimension|length|match|initial|x0", "x0 length mismatch rejected");
    tf_error(@() jacobi([2 NaN; 1 2], [1; 2], [0; 0]), "finite|real", "NaN in A rejected");
    tf_error(@() jacobi([2 1; 1 2], [1; Inf], [0; 0]), "finite|real", "Inf in b rejected");
    tf_error(@() jacobi([2 1; 1 2], [1; 2], [NaN; 0]), "finite|real", "NaN x0 rejected");
    tf_error(@() jacobi([2 1; 1 2], [1; 2], zeros(2, 2)), "vector|dimension|x0|initial", "matrix x0 rejected");
    tf_error(@() jacobi([2 1i; 1 2], [1; 2], [0; 0]), "finite|real", "complex A rejected");
end

function case_invalid_options()
    A = [4 1; 1 3];
    b = [5; 4];
    x0 = [0; 0];
    tf_error(@() jacobi(A, b, x0, struct("tol", 0)), "tol|tolerance|positive", "zero tol rejected");
    tf_error(@() jacobi(A, b, x0, struct("tol", -1)), "tol|tolerance|positive", "negative tol rejected");
    tf_error(@() jacobi(A, b, x0, struct("tol", NaN)), "tol|tolerance|positive|finite", "NaN tol rejected");
    tf_error(@() jacobi(A, b, x0, struct("max_iter", 0)), "max_iter|iteration|positive|integer", "zero max_iter rejected");
    tf_error(@() jacobi(A, b, x0, struct("max_iter", 2.5)), "max_iter|iteration|integer", "non-integer max_iter rejected");
end
