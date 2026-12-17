function [root, info] = secant(f, x0, x1, options)
% SECANT  Find a root of f(x) = 0 using the Secant method.
%
%   [root, info] = secant(f, x0, x1)
%   [root, info] = secant(f, x0, x1, options)
%
%   The Secant method approximates the derivative using two previous
%   function evaluations, so no explicit derivative is required. It is
%   a bracketing-free iterative method and may diverge or fail.
%
%   Mathematical formulation (docs/1 - Root Finding.md, section 5.2):
%     x_{n+1} = x_n - f(x_n) * (x_n - x_{n-1})/(f(x_n) - f(x_{n-1}))
%
%   Inputs:
%     f       - function handle for f(x) (finite real scalar output).
%     x0, x1  - distinct finite real scalar initial approximations.
%     options - optional scalar struct (empty/omitted uses defaults):
%                 xtol     : tolerance on |x_{n+1} - x_n|; default 1e-8.
%                 ftol     : tolerance on |f(x_{n+1})|; default 1e-8.
%                 max_iter : maximum iterations; default 100.
%
%   Outputs:
%     root - estimated root (real scalar).
%     info - scalar struct with at least:
%              converged  : logical true only if a tolerance was met.
%              iterations : number of secant iterations performed.
%              residual   : |f(root)|.
%              error      : |x_{n+1} - x_n| for the final iteration.
%              status     : termination status ("converged",
%                           "residual tolerance satisfied",
%                           "zero denominator", "non-finite iterate",
%                           "maximum iterations reached").
%              history    : struct of equal-length column vectors:
%                           iteration, x_prev, x_cur, f_prev, f_cur,
%                           x_new, f_new, dx, residual.
%
%   Validation and failure handling:
%     - f must be a valid function handle.
%     - x0 and x1 must be distinct finite real scalars.
%     - Options must be valid.
%     - All function evaluations must return finite real scalars.
%     - A zero or numerically negligible denominator
%       f(x_n) - f(x_{n-1}) must be detected and reported as failure.
%     - Non-finite intermediate iterates must be reported.
%     - Failure to converge within max_iter must return converged = false.
%
%   Convergence:
%     Convergence is declared when |x_{n+1} - x_n| <= xtol or
%     |f(x_{n+1})| <= ftol.
%
%   Notes:
%     Unlike bisection, the Secant Method does not require an initial
%     sign-changing interval. Convergence is not guaranteed.
%
%   Reference:
%     docs/1 - Root Finding.md, sections 2, 5; docs/PRD.md section 5.
%
%   See also: bisection, newton_raphson.
end
