function [t, Y, info] = rk4(f, tspan, y0, n)
% RK4  Solve an ODE initial-value problem with classical fourth-order Runge-Kutta.
%
%   [t, Y, info] = rk4(f, tspan, y0, n)
%
%   Uses four derivative evaluations per step to achieve global truncation
%   error O(h^4) and local error per step O(h^5).
%
%   Mathematical formulation (docs/4 - Ordinary Differential Equations (ODEs).md,
%   section 4.3):
%     k1 = f(t_k, y_k)
%     k2 = f(t_k + h/2, y_k + (h/2)*k1)
%     k3 = f(t_k + h/2, y_k + (h/2)*k2)
%     k4 = f(t_k + h,   y_k + h*k3)
%     y_{k+1} = y_k + (h/6)*(k1 + 2*k2 + 2*k3 + k4)
%     For systems, all quantities are column vectors.
%
%   Inputs:
%     f     - function handle f(t, y) returning derivative(s) with the
%             same dimension as y0.
%     tspan - two-element finite real vector [t0, tf], t0 ~= tf; forward
%             and backward integration supported.
%     y0    - finite real scalar or vector initial condition.
%     n     - positive integer number of integration steps.
%
%   Outputs:
%     t    - column vector of n+1 time points.
%     Y    - (n+1)-by-m solution matrix (rows = time points,
%            columns = state components).
%     info - scalar struct with at least:
%              method      : "rk4".
%              step_size   : h = (tf - t0)/n.
%              steps       : n.
%              evaluations : total derivative evaluations (4n for RK4).
%              status      : execution status.
%              history     : struct recording, for each step (n rows),
%                            current time (t, n-by-1), current state
%                            (y, n-by-m), the four stage derivatives
%                            (k1, k2, k3, k4, each n-by-m), and next
%                            computed state (y_next, n-by-m). For scalar
%                            states m = 1.
%
%   Validation and failure handling:
%     - Same input validation as euler and heun.
%     - Check derivative output dimensions and reject non-finite
%       evaluations/intermediate states.
%
%   Reference:
%     docs/4 - Ordinary Differential Equations (ODEs).md, sections 2-4.3,
%     5.2-5.4; docs/PRD.md section 5.
%
%   See also: euler, heun.
end
