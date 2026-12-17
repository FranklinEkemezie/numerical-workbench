function [x, info] = gaussian_elimination(A, b)
% GAUSSIAN_ELIMINATION  Solve A*x = b by Gaussian elimination with partial pivoting.
%
%   [x, info] = gaussian_elimination(A, b)
%
%   Transforms the augmented system into upper triangular form using row
%   operations and partial pivoting, then obtains the solution by back
%   substitution. The inputs A and b are not modified.
%
%   Mathematical formulation (docs/2 - Linear Algebra.md, section 4.1):
%     A*x = b,  A in R^(n x n),  b in R^n.
%     For k = 1:n-1:
%       1. Select pivot row p >= k maximizing |A(p,k)|.
%       2. Swap rows k and p of A and b if p ~= k.
%       3. Detect singular/numerically singular pivots using a scale-aware
%          threshold, e.g. tau = c * eps * norm(A, inf).
%       4. Eliminate entries below the pivot:
%            m_ik = A(i,k)/A(k,k),  A(i,k) = 0,
%            A(i,k+1:n) -= m_ik * A(k,k+1:n),
%            b(i) -= m_ik * b(k).
%     Back substitution:
%       x(i) = (b(i) - sum_{j>i} A(i,j)*x(j)) / A(i,i), i = n:-1:1.
%
%   Inputs:
%     A - non-empty, square, real-valued numeric matrix with finite
%         entries.
%     b - real-valued numeric vector with the same number of rows as A.
%         A row vector may be accepted and converted to a column vector,
%         or consistently rejected; the chosen behaviour must be
%         documented.
%
%   Outputs:
%     x    - computed solution vector (column vector).
%     info - scalar struct with at least:
%              converged  : logical true if a finite solution was found.
%              iterations : number of elimination steps performed.
%              residual   : ||A*x - b||_2.
%              status     : human-readable termination status.
%              history    : struct recording elimination information
%                           with fields pivots (selected pivot values),
%                           row_swaps (selected pivot rows), factors
%                           (elimination multipliers), and optionally
%                           intermediate matrix states.
%
%   Validation and failure handling:
%     - Reject empty or non-square A, non-vector b, dimension mismatch
%       (unless row-vector convention is documented), non-finite entries,
%       and non-numeric inputs.
%     - Detect singular or numerically singular systems rather than
%       dividing by zero. Report failure through info.converged = false
%       and a status message; do not silently return an invalid answer.
%     - Implement partial pivoting; do not assume diagonal entries are
%       safe pivots.
%
%   Notes:
%     Partial pivoting improves numerical stability but does not make it
%     possible to solve every ill-conditioned system accurately.
%
%   Reference:
%     docs/2 - Linear Algebra.md, sections 3-4.1, 5 and 9;
%     docs/PRD.md section 5.
%
%   See also: jacobi, gauss_seidel.
end
