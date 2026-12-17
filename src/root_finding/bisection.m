function [root, info] = bisection(f, a, b, options)
% BISECTION  Find a root of f(x) = 0 on a bracketing interval [a, b].
%
%   [root, info] = bisection(f, a, b)
%   [root, info] = bisection(f, a, b, options)
%
%   The Bisection Method repeatedly halves an interval whose endpoints
%   bracket a sign change and retains the half containing the root.
%
%   Mathematical formulation (docs/1 - Root Finding.md, section 3.2):
%     Given [a, b] with f(a)*f(b) < 0:
%       c = a + (b - a)/2            (numerically safer midpoint)
%       if f(a)*f(c) < 0:  b = c
%       else:              a = c
%     Continue until a convergence criterion or the iteration limit is
%     reached.
%
%   Inputs:
%     f       - function handle for a real-valued scalar function f(x).
%     a       - finite real scalar lower interval bound.
%     b       - finite real scalar upper interval bound; requires a < b.
%     options - optional scalar struct (empty/omitted uses defaults):
%                 xtol     : absolute error tolerance on interval
%                            half-width (b - a)/2; default 1e-8.
%                 ftol     : absolute residual tolerance |f(root)|;
%                            default 1e-8.
%                 max_iter : maximum number of bisection iterations;
%                            default 100.
%
%   Outputs:
%     root - estimated root (real scalar). If an endpoint is already a
%            root, that endpoint is returned with zero iterations.
%     info - scalar struct with at least:
%              converged  : logical true only if a tolerance was met.
%              iterations : number of bisection iterations performed.
%              residual   : |f(root)| at the returned root.
%              error      : estimated absolute error (interval half-width).
%              status     : human-readable termination status
%                           ("converged", "endpoint root", or a
%                           non-convergence indication).
%              history    : struct of equal-length column vectors recorded
%                           per iteration: iteration, a, b, c, f, width,
%                           error.
%
%   Validation and failure handling:
%     - f must be a valid function handle.
%     - a and b must be finite real scalars with a < b.
%     - Options must be valid: xtol > 0, ftol > 0, max_iter a positive
%       integer.
%     - All function evaluations must return finite real scalars.
%     - If an endpoint is a root, return it immediately and report
%       convergence.
%     - Reject intervals whose endpoints have the same non-zero sign.
%     - If max_iter is reached without satisfying a tolerance, return
%       converged = false; do not silently report success.
%
%   Convergence:
%     Convergence is declared when either
%       (b - a)/2 <= xtol   or   |f(c)| <= ftol.
%
%   Complexity:
%     One new function evaluation per iteration; O(log((b-a)/tol))
%     iterations for a bracketed continuous function.
%
%   Reference:
%     docs/1 - Root Finding.md, sections 2-3; docs/PRD.md section 5.
%
%   See also: newton_raphson, secant.
end
