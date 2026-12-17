function [result, info] = composite_trapezoidal(f, a, b, n)
% COMPOSITE_TRAPEZOIDAL  Integrate f over [a, b] using the composite trapezoidal rule.
%
%   [result, info] = composite_trapezoidal(f, a, b, n)
%
%   Divides [a, b] into n equally spaced subintervals and sums the
%   trapezoidal areas under the piecewise linear interpolant.
%
%   Mathematical formulation (docs/3 - Numerical Calculus.md, section 4.2):
%     h = (b - a)/n
%     x_i = a + i*h,  i = 0, 1, ..., n
%     I ~= (h/2) * [f(x_0) + 2*sum_{i=1}^{n-1} f(x_i) + f(x_n)]
%     Global truncation error: O(h^2) for smooth functions.
%
%   Inputs:
%     f - function handle for a real-valued scalar function.
%     a - finite real scalar lower integration bound.
%     b - finite real scalar upper integration bound. Both a < b and
%         a > b (reversed bounds) must be supported; a == b returns 0.
%     n - positive integer number of subintervals.
%
%   Outputs:
%     result - numerical approximation of the definite integral.
%     info   - scalar struct with at least:
%                method      : "composite_trapezoidal".
%                result      : computed approximation.
%                evaluations : number of function evaluations (n + 1).
%                status      : execution/termination status.
%                history     : struct recording evaluation points
%                              (points, column vector length n+1),
%                              function values (values, length n+1),
%                              step_size, individual trapezoidal
%                              contributions (contributions, length n)
%                              and cumulative integral approximation
%                              (cumulative, length n).
%
%   Validation and failure handling:
%     - f must be a valid function handle.
%     - a and b must be finite real scalars; n must be a positive integer.
%     - All function evaluations must produce finite real scalar values.
%     - If the function is undefined/non-finite anywhere on the requested
%       grid, raise a clear error rather than returning an incorrect
%       approximation.
%
%   Notes:
%     The rule is exact for constant and linear functions. Reversed bounds
%     naturally produce the negated integral because h is negative.
%
%   Reference:
%     docs/3 - Numerical Calculus.md, sections 3, 4.2, 5.2;
%     docs/PRD.md section 5.
%
%   See also: composite_simpson, central_difference.
end
