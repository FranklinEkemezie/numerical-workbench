function [t, Y, info] = heun(f, tspan, y0, n)
% HEUN  Solve an ODE initial-value problem with Heun's (improved Euler) method.
%
%   [t, Y, info] = heun(f, tspan, y0, n)
%
%   Predictor-corrector method: predict the next state with Euler's method,
%   then correct it using the average of the derivatives at the beginning
%   and predicted end of the step. Global truncation error is O(h^2);
%   local error per step is O(h^3).
%
%   Mathematical formulation (docs/4 - Ordinary Differential Equations (ODEs).md,
%   section 4.2):
%     k1   = f(t_k, y_k)
%     y*   = y_k + h*k1                        (Euler predictor)
%     k2   = f(t_k + h, y*)                    (derivative at predicted state)
%     y_{k+1} = y_k + (h/2)*(k1 + k2)          (corrector)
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
%              method      : "heun".
%              step_size   : h = (tf - t0)/n.
%              steps       : n.
%              evaluations : total derivative evaluations (2n for Heun).
%              status      : execution status.
%              history     : struct recording, for each step (n rows),
%                            current time (t, n-by-1), current state
%                            (y, n-by-m), first derivative k1 (n-by-m),
%                            predicted state y_predict (n-by-m), second
%                            derivative k2 (n-by-m), and corrected state
%                            y_next (n-by-m). For scalar states m = 1.
%
%   Validation and failure handling:
%     - Same input validation as euler: valid handle, exactly two finite
%       real tspan entries with t0 ~= tf, finite real y0, positive integer
%       n.
%     - Ensure derivative dimensions match the state dimension and reject
%       non-finite derivative evaluations or intermediate states.
%
%   Reference:
%     docs/4 - Ordinary Differential Equations (ODEs).md, sections 2-4.2,
%     5.4; docs/PRD.md section 5.
%
%   See also: euler, rk4.
end
