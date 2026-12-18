% GRADIENT_DESCENT_DEMO  Demonstrate fixed-step gradient descent minimisation.
%
% Minimises the multivariable quadratic f(x, y) = (x - 2)^2 + 3*(y + 1)^2
% (exact minimum at [2; -1], f = 0) from the initial guess [5; 5], reports
% the estimated minimiser and gradient-norm convergence, and plots the
% objective value and gradient norm against iteration.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "optimisation"));

results_dir = fullfile(script_dir, "..", "..", "results", "optimisation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(v) (v(1) - 2).^2 + 3 * (v(2) + 1).^2;
grad_f = @(v) [2 * (v(1) - 2); 6 * (v(2) + 1)];
exact = [2; -1];
exact_f = 0;

x0 = [5; 5];
opts = struct("alpha", 0.1, "grad_tol", 1e-9, "max_iter", 2000, "step_tol", 1e-14);
[xmin, fmin, info] = gradient_descent(f, grad_f, x0, opts);

fprintf("=== Gradient Descent Demonstration ===\n");
fprintf("f(x, y) = (x - 2)^2 + 3*(y + 1)^2\n");
fprintf("Exact minimiser: [%.6g; %.6g], f = %g\n", exact(1), exact(2), exact_f);
fprintf("Initial guess:   [%.6g; %.6g]\n", x0(1), x0(2));
fprintf("Estimated minimiser: [%.12f; %.12f], f = %.12f\n", xmin(1), xmin(2), fmin);
fprintf("Absolute error in x: %.3e\n", norm(xmin - exact));
fprintf("Iterations: %d\n", info.iterations);
fprintf("Function evaluations: %d\n", info.function_evaluations);
fprintf("Converged: %d (%s)\n\n", info.converged, info.status);

% Plot the objective value and gradient norm against iteration.
fig1 = figure("name", "Gradient descent: convergence");
subplot(2, 1, 1);
plot(info.history.iteration, info.history.f, "b.-", "MarkerSize", 6, "LineWidth", 1.5);
grid on;
xlabel("Iteration");
ylabel("f(x)");
title("Objective Value vs. Iteration");
hold off;

subplot(2, 1, 2);
semilogy(info.history.iteration, info.history.grad_norm, "r.-", "MarkerSize", 6, "LineWidth", 1.5);
grid on;
xlabel("Iteration");
ylabel("||grad f(x)||_2");
title("Gradient Norm vs. Iteration");
print(fig1, fullfile(results_dir, "gradient_descent_convergence.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
