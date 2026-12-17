function [root, info] = newton_raphson(f, df, x0, options)
% NEWTON_RAPHSON  Find a root of f(x) = 0 by Newton-Raphson iteration.
%
%   [root, info] = newton_raphson(f, df, x0)
%   [root, info] = newton_raphson(f, df, x0, options)
%
%   Newton-Raphson uses the tangent line at the current approximation to
%   produce the next approximation. Near a simple root with a suitable
%   initial guess, convergence is quadratic.
%
%   Mathematical formulation (docs/1 - Root Finding.md, section 4.2):
%     x_{n+1} = x_n - f(x_n) / f'(x_n)
%
%   Inputs:
%     f       - function handle for f(x) (finite real scalar output).
%     df      - function handle for the derivative f'(x). It must be
%               supplied explicitly; numerical differentiation is outside
%               the scope of this section.
%     x0      - finite real scalar initial approximation.
%     options - optional scalar struct (empty/omitted uses defaults):
%                 xtol     : tolerance on successive approximation change
%                            |x_{n+1} - x_n|; default 1e-8.
%                 ftol     : tolerance on |f(x_{n+1})|; default 1e-8.
%                 max_iter : maximum iterations; default 100.
%
%   Outputs:
%     root - estimated root (real scalar).
%     info - scalar struct with at least:
%              converged  : logical true only if a tolerance was met.
%              iterations : number of Newton iterations performed.
%              residual   : |f(root)|.
%              error      : |x_{n+1} - x_n| for the final iteration.
%              status     : termination status ("converged",
%                           "residual tolerance satisfied",
%                           "zero derivative", "non-finite iterate",
%                           "maximum iterations reached").
%              history    : struct of equal-length column vectors:
%                           iteration, x, f, df, dx, residual.
%
%   Validation and failure handling:
%     - f and df must be valid function handles.
%     - x0 must be a finite real scalar.
%     - Options must be valid (positive tolerances and positive integer
%       max_iter).
%     - Function and derivative evaluations must be finite real scalars.
%     - A zero or numerically negligible derivative at an iteration point
%       must be detected and reported as failure (no division by zero).
%     - Non-finite intermediate iterates must be reported.
%     - Failure to converge within max_iter must return converged = false.
%
%   Convergence:
%     Convergence is declared when |x_{n+1} - x_n| <= xtol or
%     |f(x_{n+1})| <= ftol.
%
%   Reference:
%     docs/1 - Root Finding.md, sections 2, 4; docs/PRD.md section 5.
%
%   See also: bisection, secant.
end
