function [x, info] = gauss_seidel(A, b, x0, options)
% GAUSS_SEIDEL  Solve A*x = b iteratively using the Gauss-Seidel method.
%
%   [x, info] = gauss_seidel(A, b, x0)
%   [x, info] = gauss_seidel(A, b, x0, options)
%
%   Like the Jacobi method, but newly computed components are used
%   immediately within the same iteration.
%
%   Mathematical formulation (docs/2 - Linear Algebra.md, section 4.3):
%     A = D + L + U.
%     x^(k+1) = (D + L)^{-1} (b - U x^(k))
%     Component-wise:
%       x_i^(k+1) = (b_i - sum_{j=1}^{i-1} a_ij x_j^(k+1)
%                           - sum_{j=i+1}^{n} a_ij x_j^(k)) / a_ii.
%
%   Inputs:
%     A       - non-empty, square, real-valued numeric matrix with finite
%               entries.
%     b       - real-valued numeric column vector with the same number of
%               rows as A (row-vector handling is consistent with
%               gaussian_elimination).
%     x0      - real-valued numeric initial guess with length equal to the
%               number of unknowns. Defaults to zeros if omitted/empty.
%     options - same options and defaults as jacobi:
%                 tol      : residual norm tolerance; default 1e-8.
%                 max_iter : maximum iterations; default 100.
%
%   Outputs:
%     x    - computed solution vector (column vector).
%     info - scalar struct with at least:
%              converged  : logical true only when the residual criterion
%                           is satisfied.
%              iterations : number of iterations performed.
%              residual   : ||A*x - b||_2 at the returned x.
%              relative_residual : relative residual with zero denominator
%                           handled separately.
%              status     : human-readable termination status.
%              history    : struct of per-iteration column vectors:
%                           iteration (n-by-1, values 1..n),
%                           x (n-by-m matrix whose k-th row is the
%                           solution after iteration k),
%                           residual (n-by-1), dx (n-by-1).
%
%   Validation and failure handling:
%     - Validate square A, b dimensions, finite numeric entries, valid x0.
%     - Reject zero or numerically insignificant diagonal entries.
%     - Validate options and detect non-finite intermediate values.
%     - Convergence requires the residual criterion; a small solution
%       change alone is not sufficient proof of convergence.
%     - If max_iter is reached without convergence, return
%       info.converged = false.
%
%   Notes:
%     Strict diagonal dominance and symmetric positive definiteness are
%     sufficient conditions for convergence. Convergence is not guaranteed
%     for arbitrary matrices.
%
%   Reference:
%     docs/2 - Linear Algebra.md, sections 3, 4.3, 5; docs/PRD.md section 5.
%
%   See also: jacobi, gaussian_elimination.
end
