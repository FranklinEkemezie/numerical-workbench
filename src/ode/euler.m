function [t, Y, info] = euler(f, tspan, y0, n)
% EULER  Solve an ODE initial-value problem with Euler's method.
%
%   [t, Y, info] = euler(f, tspan, y0, n)
%
%   Advances the state using the derivative evaluated at the beginning of
%   each fixed-size step. Global truncation error is O(h); local error per
%   step is O(h^2).
%
%   Mathematical formulation (docs/4 - Ordinary Differential Equations (ODEs).md,
%   section 4.1):
%     dy/dt = f(t, y),  y(t0) = y0
%     h = (tf - t0)/n,  t_k = t0 + k*h,  k = 0, 1, ..., n
%     y_{k+1} = y_k + h * f(t_k, y_k)
%     For systems, y and f are column vectors and the same update applies
%     component-wise.
%
%   Inputs:
%     f     - function handle f(t, y) returning the derivative(s). It must
%             accept a scalar t and scalar or column-vector state y and
%             return the same number of components as y0. Scalar output is
%             normalised to a column vector.
%     tspan - two-element finite real vector [t0, tf] with t0 ~= tf.
%             Forward (t0 < tf) and backward (t0 > tf) integration must be
%             supported.
%     y0    - finite real scalar or vector initial condition. Row vectors
%             may be converted to column vectors consistently.
%     n     - positive integer number of integration steps.
%
%   Outputs:
%     t    - column vector of n+1 time points.
%     Y    - (n+1)-by-m matrix of solutions; each row is a time point and
%            each column a state component (m = numel(y0)).
%     info - scalar struct with at least:
%              method      : "euler".
%              step_size   : h.
%              steps       : n.
%              evaluations : total derivative evaluations (n for Euler).
%              status      : execution status.
%              history     : struct recording, for each step (n rows),
%                            current time (t, n-by-1), current state
%                            (y, n-by-m), derivative at the current state
%                            (dy, n-by-m), and next computed state
%                            (y_next, n-by-m). For scalar states m = 1.
%
%   Validation and failure handling:
%     - Validate f handle, tspan (exactly two finite real values, t0 ~= tf),
%       finite real y0, positive integer n.
%     - Check derivative output dimension matches the state dimension.
%     - Reject non-finite derivative evaluations or intermediate states
%       with a clear error/status; never silently propagate NaN/Inf.
%
%   Reference:
%     docs/4 - Ordinary Differential Equations (ODEs).md, sections 2-4.1,
%     5.4; docs/PRD.md section 5.
%
%   See also: heun, rk4.
end
