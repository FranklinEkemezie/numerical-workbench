function [result, info] = central_difference(f, x, h)
% CENTRAL_DIFFERENCE  Approximate f'(x) using central differences.
%
%   [result, info] = central_difference(f, x, h)
%
%   Estimates the first derivative of a real-valued function at x using
%   symmetric function evaluations.
%
%   Mathematical formulation (docs/3 - Numerical Calculus.md, section 4.1):
%     f'(x) ~= (f(x + h) - f(x - h)) / (2h)
%     Truncation error: O(h^2) for sufficiently smooth functions.
%
%   Inputs:
%     f - function handle for a real-valued scalar function.
%     x - finite real scalar evaluation point.
%     h - finite real scalar step size; must be strictly positive.
%         (The function must be defined at x+h and x-h.)
%
%   Outputs:
%     result - computed derivative approximation (real scalar).
%     info   - scalar struct with at least:
%                method      : "central_difference".
%                result      : computed approximation.
%                evaluations : number of function evaluations (2).
%                status      : execution/termination status.
%                history     : struct recording x, h, f_plus (f(x+h)),
%                              f_minus (f(x-h)) and derivative.
%
%   Validation and failure handling:
%     - f must be a valid function handle.
%     - x and h must be finite real scalars; h > 0.
%     - Both f(x+h) and f(x-h) must return finite real scalar values;
%       otherwise raise a clear error instead of returning a silent
%       approximation.
%
%   Notes:
%     Very large h increases truncation error; very small h increases
%     floating-point cancellation/round-off error. Both effects should be
%     investigated in examples rather than assuming smaller is always
%     better.
%
%   Reference:
%     docs/3 - Numerical Calculus.md, sections 3, 4.1, 5.1;
%     docs/PRD.md section 5.
%
%   See also: composite_trapezoidal, composite_simpson.
end
