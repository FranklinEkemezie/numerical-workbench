function [x, info] = jacobi(A, b, x0, options)
% JACOBI  Solve A*x = b iteratively using the Jacobi method.
%
%   [x, info] = jacobi(A, b, x0)
%   [x, info] = jacobi(A, b, x0, options)
%
%   Each component of the next iterate uses only components from the
%   previous iterate (simultaneous update).
%
%   Mathematical formulation (docs/2 - Linear Algebra.md, section 4.2):
%     A = D + L + U, where D is diagonal, L strictly lower, U strictly
%     upper triangular.
%     x^(k+1) = D^{-1} (b - (L + U) x^(k))
%     Component-wise:
%       x_i^(k+1) = (b_i - sum_{j~=i} a_ij x_j^(k)) / a_ii.
%
%   Inputs:
%     A       - non-empty, square, real-valued numeric matrix with finite
%               entries.
%     b       - real-valued numeric column vector with the same number of
%               rows as A (row-vector handling is consistent with
%               gaussian_elimination).
%     x0      - real-valued numeric initial guess with length equal to the
%               number of unknowns. Defaults to zeros if omitted/empty.
%     options - optional scalar struct (empty/omitted uses defaults):
%                 tol      : convergence tolerance on the residual norm;
%                            default 1e-8.
%                 max_iter : maximum iterations; default 100.
%
%   Outputs:
%     x    - computed solution vector (column vector).
%     info - scalar struct with at least:
%              converged  : logical true only when the residual criterion
%                           is satisfied.
%              iterations : number of iterations performed.
%              residual   : ||A*x - b||_2 at the returned x.
%              relative_residual : ||A*x - b||_2 /
%                           (||A||_2 ||x||_2 + ||b||_2), with the zero
%                           denominator handled separately.
%              status     : human-readable termination status.
%              history    : struct of per-iteration column vectors:
%                           iteration (n-by-1, values 1..n),
%                           x (n-by-m matrix whose k-th row is the
%                           solution after iteration k),
%                           residual (n-by-1), dx (n-by-1).
%
%   Validation and failure handling:
%     - Validate square A, b dimensions, finite numeric entries, valid x0.
%     - Reject zero or numerically insignificant diagonal entries a_ii
%       rather than dividing by zero.
%     - Validate options: positive tolerance and positive integer
%       max_iter.
%     - A small change ||x^(k+1) - x^(k)|| alone must NOT be treated as
%       proof of convergence; the residual criterion must drive the
%       convergence decision. Record solution change as diagnostic
%       information.
%     - If max_iter is reached without convergence, return
%       info.converged = false.
%
%   Notes:
%     Strict diagonal dominance is a sufficient condition for
%     convergence. Convergence is not guaranteed for arbitrary matrices.
%
%   Reference:
%     docs/2 - Linear Algebra.md, sections 3, 4.2, 5; docs/PRD.md section 5.
%
%   See also: gauss_seidel, gaussian_elimination.
end
