function [xmin, fmin, info] = golden_section(f, a, b, options)
% GOLDEN_SECTION  Minimise a unimodal function on [a, b] by interval reduction.
%
%   [xmin, fmin, info] = golden_section(f, a, b)
%   [xmin, fmin, info] = golden_section(f, a, b, options)
%
%   Derivative-free one-dimensional bounded minimisation. The golden ratio
%   reduces the search interval while reusing one interior function value
%   per iteration, under the assumption that f is unimodal on [a, b].
%
%   Mathematical formulation (docs/6 - Numerical Optimisation.md, section 4.1):
%     phi = (1 + sqrt(5))/2
%     x1 = b - (b - a)/phi
%     x2 = a + (b - a)/phi
%     If f(x1) < f(x2): keep [a, x2]; otherwise keep [x1, b].
%     Repeat until b - a <= tol (or max_iter is reached).
%     Return xmin = (a + b)/2 and fmin = f(xmin) evaluated at the end.
%
%   Inputs:
%     f       - function handle for a real-valued objective f(x); must be
%               finite on the search interval.
%     a       - finite real lower bound.
%     b       - finite real upper bound; requires a < b.
%     options - optional scalar struct (empty/omitted uses defaults):
%                 tol      : absolute interval-width tolerance; default 1e-8.
%                 max_iter : maximum iterations; default 100.
%
%   Outputs:
%     xmin - estimated minimiser.
%     fmin - f(xmin) evaluated at the returned minimiser.
%     info - scalar struct with at least:
%              converged            : logical true only if b-a <= tol.
%              iterations           : number of iterations performed.
%              function_evaluations : number of objective evaluations.
%              status               : human-readable termination status.
%              history              : struct of equal-length column vectors
%                                     per iteration: iteration, a, b, x1,
%                                     x2, f1, f2, width.
%
%   Validation and failure handling:
%     - f must be a valid function handle; a, b finite real scalars with
%       a < b; tol > 0; max_iter a positive integer.
%     - Objective evaluations must return finite real scalars.
%     - Reuse the surviving interior point/function value between
%       iterations to avoid unnecessary evaluations.
%     - Equal function values f1 == f2 must be handled consistently
%       (e.g. by discarding one side deterministically as documented).
%     - If max_iter is reached before width <= tol, return
%       info.converged = false.
%
%   Notes:
%     The method is only guaranteed to locate a local/global minimum if
%     the objective is unimodal on [a, b]. Do not claim global optimality
%     otherwise. Maximisation can be performed by minimising -f.
%
%   Reference:
%     docs/6 - Numerical Optimisation.md, sections 2-4.1, 5;
%     docs/PRD.md section 5.
%
%   See also: gradient_descent.
end
