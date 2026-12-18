% LEARNING_RATE_COMPARISON  Compare gradient-descent trajectories for different learning rates.
%
% Runs fixed-step gradient descent on f(x, y) = (x - 2)^2 + 3(y + 1)^2
% from [5; 5] with several learning rates, including alpha = 1/3 which is
% at the stability boundary for this objective (eigenvalue 6) and produces
% sustained oscillation without converging. Plots the trajectories on
% contour lines and objective value versus iteration for each rate.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "optimisation"));

results_dir = fullfile(script_dir, "..", "..", "results", "optimisation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(v) (v(1) - 2).^2 + 3 * (v(2) + 1).^2;
grad_f = @(v) [2 * (v(1) - 2); 6 * (v(2) + 1)];
exact = [2; -1];
x0 = [5; 5];

alphas = [0.02, 0.1, 0.25, 1 / 3];
labels = {"alpha = 0.02 (slow)", "alpha = 0.1", "alpha = 0.25", ...
    "alpha = 1/3 (oscillatory)"};
max_iters = [2000, 2000, 2000, 60];

fprintf("=== Gradient Descent Learning-Rate Comparison ===\n");
fprintf("f(x, y) = (x - 2)^2 + 3*(y + 1)^2, exact minimum at [2; -1]\n");
fprintf("Initial guess: [5; 5]\n\n");
fprintf("%-24s %10s %11s %14s %14s\n", "Learning rate", "Converged", ...
    "Iterations", "f(x_final)", "||grad||_final");

runs = cell(1, numel(alphas));
trajs = cell(1, numel(alphas));
for k = 1:numel(alphas)
    opts = struct("alpha", alphas(k), "grad_tol", 1e-8, ...
        "max_iter", max_iters(k), "step_tol", 1e-14);
    [xmin, fmin, info] = gradient_descent(f, grad_f, x0, opts);
    runs{k} = struct("xmin", xmin, "fmin", fmin, "info", info);

    traj = info.history.x;
    if size(traj, 1) ~= info.iterations && size(traj, 2) == info.iterations
        traj = traj.';
    end
    trajs{k} = traj;

    fprintf("%-24s %10d %11d %14.6e %14.6e\n", labels{k}, info.converged, ...
        info.iterations, fmin, norm(grad_f(xmin)));
end
fprintf("\n");

% Trajectories on contour lines of the objective.
fig1 = figure("name", "Learning-rate comparison: trajectories");
[Xg, Yg] = meshgrid(linspace(0, 6, 161), linspace(-8, 6, 281));
Zg = (Xg - 2).^2 + 3 * (Yg + 1).^2;
contour(Xg, Yg, Zg, [2 5 10 20 40 80 120 160]);
hold on;
grid on;
h_start = plot(x0(1), x0(2), "ko", "MarkerSize", 10, "LineWidth", 2);
h_lines = zeros(1, numel(alphas));
for k = 1:numel(alphas)
    h_lines(k) = plot(trajs{k}(:, 1), trajs{k}(:, 2), ".-", ...
        "LineWidth", 1.5, "MarkerSize", 10);
end
h_exact = plot(exact(1), exact(2), "g+", "MarkerSize", 12, "LineWidth", 2);
xlabel("x");
ylabel("y");
title("Gradient Descent Trajectories for Different Learning Rates");
legend([h_start, h_lines, h_exact], ...
    [{"Initial guess"}, labels, {"Exact minimum"}], "Location", "southeast");
hold off;
print(fig1, fullfile(results_dir, "gradient_descent_learning_rate_trajectories.png"), "-dpng");

% Objective value against iteration for each learning rate.
fig2 = figure("name", "Learning-rate comparison: objective vs iteration");
hold on;
grid on;
h_curves = zeros(1, numel(alphas));
for k = 1:numel(alphas)
    info_k = runs{k}.info;
    h_curves(k) = semilogy(info_k.history.iteration(:), ...
        max(info_k.history.f(:), eps), ".-", "LineWidth", 1.5, "MarkerSize", 8);
end
xlabel("Iteration");
ylabel("f(x_k)  (log scale)");
title("Objective Value vs. Iteration for Different Learning Rates");
legend(h_curves, labels, "Location", "northeast");
hold off;
print(fig2, fullfile(results_dir, "gradient_descent_learning_rate_objective.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
