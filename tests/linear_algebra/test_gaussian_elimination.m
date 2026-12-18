function results = test_gaussian_elimination()
% TEST_GAUSSIAN_ELIMINATION  Spec tests for docs/2 - Linear Algebra.md, Section 4.1.
%
% Interface under test:
%   [x, info] = gaussian_elimination(A, b)
% info fields: converged, iterations, residual, status, history

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Linear Algebra / Gaussian Elimination (TRD Section 4.1)");

    base_hint = ["Implement [x, info] = gaussian_elimination(A, b) in " ...
        "src/linear_algebra/gaussian_elimination.m per docs/2 - Linear Algebra.md " ...
        "sections 3-4.1. Use working copies, partial pivoting with a scale-aware " ...
        "pivot threshold, forward elimination, back substitution, singular-system " ...
        "reporting via info.converged=false, and return residual/status/history."];

    tf_run_test("exact integer solution", base_hint, @case_exact_integer);
    tf_run_test("system requiring row swapping", base_hint, @case_row_swapping);
    tf_run_test("zero diagonal element with a non-zero pivot below", base_hint, @case_zero_diagonal);
    tf_run_test("row-vector b is normalised to a column solution", base_hint, @case_row_vector_b);
    tf_run_test("input matrices are not modified", base_hint, @case_inputs_unchanged);
    tf_run_test("single equation and single unknown", base_hint, @case_one_by_one);
    tf_run_test("singular system reports failure", base_hint, @case_singular);
    tf_run_test("nearly singular or ill-conditioned system", base_hint, @case_ill_conditioned);
    tf_run_test("pivot choice avoids small-pivot instability", base_hint, @case_small_pivot);
    tf_run_test("output information structure", base_hint, @case_info_structure);
    tf_run_test("history records elimination information", base_hint, @case_history);
    tf_run_test("invalid matrix and vector shapes", base_hint, @case_invalid_shapes);
    tf_run_test("invalid numeric values", base_hint, @case_invalid_values);

    results = tf_summary("Linear Algebra / Gaussian Elimination");
end

function case_exact_integer()
    A = [2 1 -1; -3 -1 2; -2 1 2];
    b = [8; -11; -3];
    exact = [2; 3; -1];
    [x, info] = gaussian_elimination(A, b);

    tf_check(isequal(size(x), [3 1]), "solution is a 3-by-1 column vector", ...
        sprintf("Expected x size [3 1]; got %s.", mat2str(size(x))));
    tf_close(x, exact, 1e-10, "exact integer solution");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected info.converged == true; got %s (status: %s).", tf_repr(info.converged), tf_repr(info.status)));
    tf_close(info.residual, norm(A * x - b), 1e-12, "reported residual equals ||A*x - b||_2");
    tf_check(info.residual <= 1e-8, "small final residual", ...
        sprintf("Expected residual <= 1e-8; got %.3e.", info.residual));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", "info.status must describe termination.");
end

function case_row_swapping()
    % Diagonal entries are non-zero, but partial pivoting should swap rows.
    A = [1 2; 3 4];
    b = [5; 11];
    exact = [1; 2];
    [x, info] = gaussian_elimination(A, b);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence after a row swap; status: %s.", tf_repr(info.status)));
    tf_close(x, exact, 1e-12, "solution requiring row swap");
end

function case_zero_diagonal()
    A = [0 2; 1 3];
    b = [4; 5];
    exact = [-1; 2];
    [x, info] = gaussian_elimination(A, b);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence with a zero A(1,1) pivot; status: %s.", tf_repr(info.status)));
    tf_close(x, exact, 1e-12, "solution with zero diagonal entry");
    tf_check(info.residual <= 1e-10, "small residual", ...
        sprintf("Expected residual <= 1e-10; got %.3e.", info.residual));
end

function case_row_vector_b()
    A = [2 0; 0 4];
    b_row = [6 8];
    [x, info] = gaussian_elimination(A, b_row);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected row-vector b to be accepted and converted; status: %s.", tf_repr(info.status)));
    tf_check(isequal(size(x), [2 1]), "column solution returned", ...
        sprintf("Expected x as 2-by-1; got %s.", mat2str(size(x))));
    tf_close(x, [3; 2], 1e-12, "solution from row-vector b");
end

function case_inputs_unchanged()
    A = [4 1; 2 3];
    b = [9; 8];
    A_before = A;
    b_before = b;
    [x, ~] = gaussian_elimination(A, b);

    tf_equal(A, A_before, "A is not modified");
    tf_equal(b, b_before, "b is not modified");
    tf_close(x, [1.9; 1.4], 1e-12, "correct solution from the unmodified system");
end

function case_one_by_one()
    A = 5;
    b = 10;
    [x, info] = gaussian_elimination(A, b);

    tf_close(x, 2, 1e-14, "1-by-1 solution");
    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected 1-by-1 system to converge; status: %s.", tf_repr(info.status)));
    tf_check(info.residual <= 1e-12, "small residual", ...
        sprintf("Expected residual <= 1e-12; got %.3e.", info.residual));
end

function case_singular()
    A = [1 2; 2 4];
    b = [3; 6];
    [x, info] = gaussian_elimination(A, b);

    tf_check(info.converged == false, "singular system reports failure", ...
        "A singular system must return info.converged == false rather than a silent invalid solution.");
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        "When a singular system is detected, info.status must explain the failure.");
    tf_check(isempty(x) || all(isnan(x(:))) || all(isfinite(x(:))), "x contains a documented failure representation", ...
        "Return NaN/empty or a documented finite failure estimate together with info.converged=false.");
end

function case_ill_conditioned()
    A = [1 1; 1 1 + 1e-12];
    exact = [1; 1];
    b = A * exact;
    [x, info] = gaussian_elimination(A, b);

    tf_check(islogical(info.converged), "converged is logical", ...
        sprintf("Expected info.converged to be logical; got %s.", tf_repr(info.converged)));
    if info.converged
        tf_close(x, exact, 1e-2, "ill-conditioned solution when reported as converged");
        tf_check(info.residual <= 1e-6, "residual check on ill-conditioned success", ...
            sprintf("If convergence is claimed, residual should stay small; got %.3e.", info.residual));
    else
        tf_check(ischar(info.status) && ~isempty(info.status), "failure status", ...
            "Ill-conditioned systems reported as failed must include a descriptive status.");
    end
end

function case_small_pivot()
    % Without partial pivoting the tiny leading pivot amplifies round-off badly.
    A = [1e-16 1; 1 1];
    b = [1; 2];
    exact = [1; 1];
    [x, info] = gaussian_elimination(A, b);

    tf_check(info.converged == true, "converged flag", ...
        sprintf("Expected convergence with partial pivoting; status: %s.", tf_repr(info.status)));
    tf_close(x, exact, 1e-9, "pivoted solution in presence of tiny leading pivot");
    tf_check(info.residual <= 1e-9, "small residual", ...
        sprintf("Expected residual <= 1e-9; got %.3e.", info.residual));
end

function case_info_structure()
    A = [2 1; 1 3];
    b = [3; 5];
    [~, info] = gaussian_elimination(A, b);

    tf_struct_fields(info, {"converged", "iterations", "residual", "status", "history"}, "info");
    tf_check(islogical(info.converged) || isnumeric(info.converged), "converged is logical-compatible", ...
        sprintf("Expected logical converged flag; got %s.", tf_repr(info.converged)));
    tf_check(isscalar(info.iterations) && info.iterations >= 0 && info.iterations == fix(info.iterations), ...
        "iterations is a non-negative integer", ...
        sprintf("Expected non-negative integer info.iterations; got %s.", tf_repr(info.iterations)));
    tf_check(isscalar(info.residual) && isfinite(info.residual) && info.residual >= 0, ...
        "residual is a non-negative finite scalar", ...
        sprintf("Expected non-negative finite info.residual; got %s.", tf_repr(info.residual)));
    tf_check(ischar(info.status) && ~isempty(info.status), "status is a non-empty string", ...
        sprintf("Expected descriptive info.status; got %s.", tf_repr(info.status)));
end

function case_history()
    A = [0 2 1; 1 1 0; 2 1 1];
    b = [1; 2; 3];
    [~, info] = gaussian_elimination(A, b);

    tf_struct_fields(info.history, {"pivots", "row_swaps", "factors"}, "info.history");
    tf_check(numel(info.history.pivots) > 0, "pivots recorded", ...
        "info.history.pivots must record the non-empty sequence of selected pivots.");
    tf_check(numel(info.history.row_swaps) > 0, "row swaps recorded", ...
        "info.history.row_swaps must record the pivot row chosen at each elimination step.");
    tf_check(numel(info.history.factors) > 0, "elimination factors recorded", ...
        "info.history.factors must record the elimination multipliers.");
end

function case_invalid_shapes()
    tf_error(@() gaussian_elimination([], []), "empty|square|matrix|vector", "empty A rejected");
    tf_error(@() gaussian_elimination(zeros(2, 3), [1; 2]), "square", "non-square A rejected");
    tf_error(@() gaussian_elimination([1 2; 3 4], [1; 2; 3]), ...
        "dimension|rows|length|match|vector|same", "b row-count mismatch rejected");
    tf_error(@() gaussian_elimination([1 2; 3 4], [1 2; 3 4]), ...
        "vector|dimension|column|row", "matrix b rejected");
    tf_error(@() gaussian_elimination([1 2; 3 4], []), ...
        "empty|vector|dimension|length|rows", "empty b rejected");
end

function case_invalid_values()
    tf_error(@() gaussian_elimination([1 NaN; 0 1], [1; 2]), "finite|real|numeric", "NaN in A rejected");
    tf_error(@() gaussian_elimination([1 2; 3 4], [1; Inf]), "finite|real|numeric", "Inf in b rejected");
    tf_error(@() gaussian_elimination([1 1i; 0 1], [1; 2]), "finite|real|numeric", "complex A rejected");
    tf_error(@() gaussian_elimination([1 2; 3 4], [1 + 1i; 2]), "finite|real|numeric", "complex b rejected");
end
