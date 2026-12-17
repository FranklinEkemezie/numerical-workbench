function [result, info] = composite_simpson(f, a, b, n)
% COMPOSITE_SIMPSON  Integrate f over [a, b] using composite Simpson's 1/3 rule.
%
%   [result, info] = composite_simpson(f, a, b, n)
%
%   Applies Simpson's 1/3 rule over pairs of adjacent subintervals,
%   equivalent to integrating piecewise quadratic interpolants.
%
%   Mathematical formulation (docs/3 - Numerical Calculus.md, section 4.3):
%     h = (b - a)/n,  n must be a positive EVEN integer.
%     x_i = a + i*h,  i = 0, 1, ..., n
%     I ~= (h/3) * [ f(x_0)
%                    + 4*sum_{i odd}  f(x_i)
%                    + 2*sum_{i even} f(x_i)   (1 < i < n)
%                    + f(x_n) ]
%     Global truncation error: O(h^4) for smooth functions.
%     Exact (up to round-off) for polynomials of degree <= 3.
%
%   Inputs:
%     f - function handle for a real-valued scalar function.
%     a - finite real scalar lower integration bound.
%     b - finite real scalar upper integration bound. Both a < b and
%         a > b must be supported; a == b returns 0.
%     n - positive EVEN integer number of subintervals. Odd or invalid
%         values must be rejected, not silently adjusted.
%
%   Outputs:
%     result - numerical approximation of the definite integral.
%     info   - scalar struct with at least:
%                method      : "composite_simpson".
%                result      : computed approximation.
%                evaluations : number of function evaluations (n + 1).
%                status      : execution/termination status.
%                history     : struct recording evaluation points
%                              (points, column vector length n+1),
%                              function values (values, length n+1),
%                              step_size, Simpson weighted contributions
%                              (contributions, non-empty numeric vector)
%                              and cumulative integral approximation
%                              (cumulative, non-empty numeric vector).
%
%   Validation and failure handling:
%     - f must be a valid function handle.
%     - a and b must be finite real scalars.
%     - n must be a positive even integer; reject odd counts and
%       non-integer/non-positive values with a clear error.
%     - All function evaluations must produce finite real scalar values.
%
%   Reference:
%     docs/3 - Numerical Calculus.md, sections 3, 4.3, 5.2;
%     docs/PRD.md section 5.
%
%   See also: composite_trapezoidal, central_difference.
end
