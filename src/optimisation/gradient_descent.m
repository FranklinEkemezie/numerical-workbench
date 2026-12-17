function [xmin, fmin, info] = gradient_descent(f, grad_f, x0, options)
% GRADIENT_DESCENT  Minimise a differentiable function by fixed-step gradient descent.
%
%   [xmin, fmin, info] = gradient_descent(f, grad_f, x0)
%   [xmin, fmin, info] = gradient_descent(f, grad_f, x0, options)
%
%   Iteratively moves opposite to the gradient using a fixed learning
%   rate. Supports one-dimensional and multivariable objectives.
%
%   Mathematical formulation (docs/6 - Numerical Optimisation.md, section 4.2):
%     x_{k+1} = x_k - alpha * grad_f(x_k)
%     where alpha > 0 is a fixed learning rate (no line search).
%     Convergence is based on the gradient norm:
%       ||grad_f(x_k)||_2 <= grad_tol.
%
%   Inputs:
%     f       - objective function handle; must return a finite real
%               scalar for a finite real vector input x.
%     grad_f  - gradient function handle; must return a vector with the
%               same number of components as x (finite real values).
%               Numerical differentiation is outside scope.
%     x0      - finite real scalar or vector initial guess. Row vectors
%               may be converted consistently to column vectors internally.
%     options - optional scalar struct (empty/omitted uses defaults):
%                 alpha    : fixed learning rate; default 0.01 (> 0).
%                 grad_tol : gradient norm tolerance; default 1e-8 (> 0).
%                 max_iter : maximum iterations; default 1000 (positive int).
%                 step_tol : solution-change tolerance for stagnation
%                            detection; default 1e-12 (> 0).
%
%   Outputs:
%     xmin - estimated minimiser (same orientation convention as x0, or
%            documented column vector).
%     fmin - f(xmin) evaluated at the returned minimiser.
%     info - scalar struct with at least:
%              converged            : logical true ONLY when the gradient
%                                     norm criterion is satisfied.
%              iterations           : number of gradient updates performed.
%              function_evaluations : number of objective evaluations.
%              status               : termination status distinguishing
%                                     "converged", "stagnation",
%                                     divergence/non-finite, and
%                                     "maximum iterations reached".
%              history              : struct of equal-length column/row
%                                     fields per iteration: iteration,
%                                     x, f, gradient, grad_norm, alpha,
%                                     dx (norm of solution change).
%
%   Validation and failure handling:
%     - Validate both handles, finite real x0, positive alpha, positive
%       grad_tol and step_tol, positive integer max_iter.
%     - Gradient output dimension must equal numel(x0).
%     - Objective must return a finite real scalar; gradient and iterates
%       must remain finite. Report non-finite intermediate values.
%     - A small step dx <= step_tol alone must NOT establish convergence:
%       report stagnation with converged = false unless the gradient norm
%       criterion is also met.
%     - If max_iter is reached without satisfying the gradient criterion,
%       return converged = false.
%
%   Notes:
%     A learning rate that is too large may diverge or oscillate; one that
%     is too small may converge very slowly. Conditioning and scaling
%     matter. Document these limitations in examples.
%
%   Reference:
%     docs/6 - Numerical Optimisation.md, sections 2-4.2, 5;
%     docs/PRD.md section 5.
%
%   See also: golden_section.
end
