% GOLDEN_SECTION_DEMO  Demonstrate the golden-section search minimisation method.
%
% Minimises f(x) = (x - 3)^2 + 2 on [0, 6] (exact minimum at x = 3, f = 2),
% reports the estimated minimiser and convergence history, and plots the
% objective with the estimated minimiser, the interval-width contraction,
% and objective values against iteration.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "optimisation"));

results_dir = fullfile(script_dir, "..", "..", "results", "optimisation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) (x - 3).^2 + 2;
exact_x = 3;
exact_f = 2;

opts = struct("tol", 1e-10, "max_iter", 200);
[xmin, fmin, info] = golden_section(f, 0, 6, opts);

fprintf("=== Golden-Section Search Demonstration ===\n");
fprintf("f(x) = (x - 3)^2 + 2 on [0, 6]\n");
fprintf("Exact minimiser: x = %g, f = %g\n", exact_x, exact_f);
fprintf("Estimated minimiser: x = %.12f, f = %.12f\n", xmin, fmin);
fprintf("Absolute error in x: %.3e\n", abs(xmin - exact_x));
fprintf("Absolute error in f: %.3e\n", abs(fmin - exact_f));
fprintf("Iterations: %d\n", info.iterations);
fprintf("Function evaluations: %d\n", info.function_evaluations);
fprintf("Converged: %d (%s)\n\n", info.converged, info.status);

% Plot the objective and estimated minimiser.
fig1 = figure("name", "Golden-section: objective and minimiser");
x = linspace(0, 6, 401);
plot(x, f(x), "k-", "LineWidth", 2);
hold on;
grid on;
plot(xmin, fmin, "rx", "MarkerSize", 14, "LineWidth", 2);
plot([exact_x exact_x], ylim(), "k--", "LineWidth", 1.2);
xlabel("x");
ylabel("f(x)");
title("Golden-Section Search: f(x) = (x - 3)^2 + 2");
legend("Objective", "Estimated minimiser", "Exact minimiser", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "golden_section_objective.png"), "-dpng");

% Plot the interval-width contraction.
fig2 = figure("name", "Golden-section: interval contraction");
semilogy(info.history.iteration, info.history.width, "b.-", "MarkerSize", 8, "LineWidth", 1.5);
grid on;
xlabel("Iteration");
ylabel("Interval width (b - a)");
title("Golden-Section Interval Contraction");
print(fig2, fullfile(results_dir, "golden_section_contraction.png"), "-dpng");

% Plot the best trial objective value against iteration.
iter = info.history.iteration(:);
f1 = info.history.f1(:);
f2 = info.history.f2(:);
best_f = min([f1, f2], [], 2);
fig3 = figure("name", "Golden-section: objective value vs iteration");
plot(iter, f1, "b.-", "LineWidth", 1.5, "MarkerSize", 8);
hold on;
grid on;
plot(iter, f2, "g.-", "LineWidth", 1.5, "MarkerSize", 8);
plot(iter, best_f, "ko-", "LineWidth", 2, "MarkerSize", 5);
plot([iter(1), iter(end)], [exact_f, exact_f], "r--", "LineWidth", 1.2);
xlabel("Iteration");
ylabel("Objective value f(x)");
title("Golden-Section: Objective Value vs Iteration");
legend("f(x_1)", "f(x_2)", "Best trial value", "Exact minimum", "Location", "northeast");
hold off;
print(fig3, fullfile(results_dir, "golden_section_objective_iteration.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
