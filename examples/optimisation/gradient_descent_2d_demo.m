% GRADIENT_DESCENT_2D_DEMO  Demonstrate fixed-step gradient descent on a 2-D quadratic.
%
% Minimises f(x, y) = (x - 2)^2 + 3*(y + 1)^2 (exact minimum at [2; -1],
% f = 0) from [5; 5]. Plots the optimisation trajectory on a contour map,
% objective value vs iteration, and gradient norm vs iteration.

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

fprintf("=== Gradient Descent (2-D) Demonstration ===\n");
fprintf("f(x, y) = (x - 2)^2 + 3*(y + 1)^2\n");
fprintf("Exact minimiser: [%.6g; %.6g], f = %g\n", exact(1), exact(2), exact_f);
fprintf("Initial guess:   [%.6g; %.6g]\n", x0(1), x0(2));
fprintf("Estimated minimiser: [%.12f; %.12f], f = %.12f\n", xmin(1), xmin(2), fmin);
fprintf("Absolute error in x: %.3e\n", norm(xmin - exact));
fprintf("Iterations: %d\n", info.iterations);
fprintf("Function evaluations: %d\n", info.function_evaluations);
fprintf("Converged: %d (%s)\n\n", info.converged, info.status);

iter = info.history.iteration(:);
f_hist = info.history.f(:);
gn_hist = info.history.grad_norm(:);

% Normalise the recorded iterates to one row per iteration (n-by-2).
traj = info.history.x;
if size(traj, 1) ~= info.iterations && size(traj, 2) == info.iterations
    traj = traj.';
end

% Plot the optimisation trajectory on contour lines of the objective.
fig1 = figure("name", "Gradient descent 2-D: trajectory on contours");
[Xg, Yg] = meshgrid(linspace(0, 6, 161), linspace(-3, 6, 161));
Zg = (Xg - 2).^2 + 3 * (Yg + 1).^2;
contour(Xg, Yg, Zg, [2 5 10 20 40 80 120 160]);
hold on;
grid on;
h_start = plot(x0(1), x0(2), "ko", "MarkerSize", 10, "LineWidth", 2);
h_traj = plot(traj(:, 1), traj(:, 2), "r.-", "LineWidth", 1.5, "MarkerSize", 12);
h_final = plot(xmin(1), xmin(2), "bx", "MarkerSize", 12, "LineWidth", 2);
h_exact = plot(exact(1), exact(2), "g+", "MarkerSize", 12, "LineWidth", 2);
xlabel("x");
ylabel("y");
title("Gradient Descent Trajectory on f(x, y) = (x - 2)^2 + 3(y + 1)^2");
legend([h_start, h_traj, h_final, h_exact], ...
    {"Initial guess", "Trajectory", "Final estimate", "Exact minimum"}, ...
    "Location", "southeast");
hold off;
print(fig1, fullfile(results_dir, "gradient_descent_2d_trajectory.png"), "-dpng");

% Plot objective value against iteration.
fig2 = figure("name", "Gradient descent 2-D: objective vs iteration");
semilogy(iter, max(f_hist, eps), "b.-", "LineWidth", 1.5, "MarkerSize", 8);
grid on;
xlabel("Iteration");
ylabel("f(x_k)  (log scale)");
title("Objective Value vs. Iteration (2-D)");
print(fig2, fullfile(results_dir, "gradient_descent_2d_f_convergence.png"), "-dpng");

% Plot gradient norm against iteration.
fig3 = figure("name", "Gradient descent 2-D: gradient norm");
semilogy(iter, max(gn_hist, eps), "r.-", "LineWidth", 1.5, "MarkerSize", 8);
grid on;
xlabel("Iteration");
ylabel("||grad f(x_k)||_2");
title("Gradient Norm vs. Iteration (2-D)");
print(fig3, fullfile(results_dir, "gradient_descent_2d_grad_norm.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
