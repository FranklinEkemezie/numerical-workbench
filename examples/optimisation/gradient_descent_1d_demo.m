% GRADIENT_DESCENT_1D_DEMO  Demonstrate fixed-step gradient descent on a 1-D quadratic.
%
% Minimises f(x) = (x - 4)^2 (exact minimiser x = 4, f = 0) from x0 = 0,
% reports the estimated minimiser and convergence history, and plots the
% objective with successive estimates, objective value vs iteration, and
% gradient norm vs iteration.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "optimisation"));

results_dir = fullfile(script_dir, "..", "..", "results", "optimisation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) (x - 4).^2;
grad_f = @(x) 2 * (x - 4);
exact = 4;
exact_f = 0;

x0 = 0;
opts = struct("alpha", 0.1, "grad_tol", 1e-8, "max_iter", 500, "step_tol", 1e-12);
[xmin, fmin, info] = gradient_descent(f, grad_f, x0, opts);

fprintf("=== Gradient Descent (1-D) Demonstration ===\n");
fprintf("f(x) = (x - 4)^2\n");
fprintf("Exact minimiser: x = %g, f = %g\n", exact, exact_f);
fprintf("Initial guess:   x0 = %g\n", x0);
fprintf("Estimated minimiser: x = %.12f, f = %.12f\n", xmin, fmin);
fprintf("Absolute error in x: %.3e\n", abs(xmin - exact));
fprintf("Iterations: %d\n", info.iterations);
fprintf("Function evaluations: %d\n", info.function_evaluations);
fprintf("Converged: %d (%s)\n\n", info.converged, info.status);

iter = info.history.iteration(:);
x_hist = info.history.x(:);
f_hist = info.history.f(:);
gn_hist = info.history.grad_norm(:);

% Plot the objective function and successive estimates.
fig1 = figure("name", "Gradient descent 1-D: objective and iterates");
xx = linspace(-1, 9, 401);
plot(xx, f(xx), "k-", "LineWidth", 2);
hold on;
grid on;
plot(x_hist, f(x_hist), "ro", "MarkerSize", 6, "LineWidth", 1.2);
plot(xmin, fmin, "bx", "MarkerSize", 12, "LineWidth", 2);
plot([exact, exact], ylim(), "k--", "LineWidth", 1.2);
xlabel("x");
ylabel("f(x)");
title("Gradient Descent (1-D): f(x) = (x - 4)^2");
legend("Objective", "Successive estimates", "Final estimate", "Exact minimiser", ...
    "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "gradient_descent_1d_objective.png"), "-dpng");

% Plot objective value against iteration.
fig2 = figure("name", "Gradient descent 1-D: objective vs iteration");
plot(iter, f_hist, "b.-", "LineWidth", 1.5, "MarkerSize", 7);
grid on;
xlabel("Iteration");
ylabel("f(x_k)");
title("Objective Value vs. Iteration (1-D)");
print(fig2, fullfile(results_dir, "gradient_descent_1d_f_convergence.png"), "-dpng");

% Plot gradient norm against iteration.
fig3 = figure("name", "Gradient descent 1-D: gradient norm");
semilogy(iter, max(gn_hist, eps), "r.-", "LineWidth", 1.5, "MarkerSize", 7);
grid on;
xlabel("Iteration");
ylabel("||grad f(x_k)||_2");
title("Gradient Norm vs. Iteration (1-D)");
print(fig3, fullfile(results_dir, "gradient_descent_1d_grad_norm.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
