% BISECTION_DEMO  Demonstrate the bisection root-finding method.
%
% Finds the root of f(x) = x^3 - x - 2 on [1, 2], plots the function with
% the estimated root, the root estimate against iteration, and the
% convergence of the bracket error.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "root_finding"));

results_dir = fullfile(script_dir, "..", "..", "results", "root_finding");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) x.^3 - x - 2;
a = 1;
b = 2;
exact = 1.5213797068045676;

options = struct("xtol", 1e-10, "ftol", 1e-12, "max_iter", 200);
[root, info] = bisection(f, a, b, options);

fprintf("=== Bisection Method Demonstration ===\n");
fprintf("f(x) = x^3 - x - 2 on [%g, %g]\n", a, b);
fprintf("Estimated root : %.12f\n", root);
fprintf("Exact root     : %.12f\n", exact);
fprintf("Absolute error : %.3e\n", abs(root - exact));
fprintf("Residual       : %.3e\n", info.residual);
fprintf("Iterations     : %d\n", info.iterations);
fprintf("Converged      : %d (%s)\n\n", info.converged, info.status);

% Plot the function and estimated root.
fig1 = figure("name", "Bisection: function and root");
x = linspace(a - 0.2, b + 0.2, 400);
plot(x, f(x), "LineWidth", 2);
hold on;
grid on;
plot(info.history.c, f(info.history.c), "o", "MarkerSize", 5);
plot(root, f(root), "rx", "MarkerSize", 14, "LineWidth", 2);
plot([x(1) x(end)], [0 0], "k--");
xlabel("x");
ylabel("f(x)");
title("Bisection Method: f(x) = x^3 - x - 2");
legend("f(x)", "midpoints", "estimated root", "y = 0", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "bisection_function.png"), "-dpng");

% Plot the convergence of the bracket error estimate.
fig2 = figure("name", "Bisection: convergence");
semilogy(info.history.iteration, info.history.error, "b.-", "MarkerSize", 10, "LineWidth", 1.5);
grid on;
xlabel("Iteration");
ylabel("Error estimate (b - a)/2");
title("Bisection Convergence");
print(fig2, fullfile(results_dir, "bisection_convergence.png"), "-dpng");

% Plot the estimated root against iteration number.
fig3 = figure("name", "Bisection: estimated root vs iteration");
plot(info.history.iteration, info.history.c, "bo-", "LineWidth", 1.5, "MarkerSize", 5);
hold on;
grid on;
plot([info.history.iteration(1), info.history.iteration(end)], [exact, exact], ...
    "r--", "LineWidth", 1.2);
xlabel("Iteration");
ylabel("Root estimate x_n");
title("Bisection: Estimated Root vs Iteration");
legend("Root estimate", "Exact root", "Location", "southeast");
hold off;
print(fig3, fullfile(results_dir, "bisection_root_estimate.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
