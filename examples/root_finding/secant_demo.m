% SECANT_DEMO  Demonstrate the Secant root-finding method.
%
% Finds the root of f(x) = cos(x) - x using the Secant Method with initial
% approximations x0 = 0 and x1 = 1, then plots convergence, the root
% estimate against iteration, and the function with the estimated root.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "root_finding"));

results_dir = fullfile(script_dir, "..", "..", "results", "root_finding");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) cos(x) - x;
x0 = 0;
x1 = 1;
exact = 0.7390851332151607;

options = struct("xtol", 1e-12, "ftol", 1e-12, "max_iter", 100);
[root, info] = secant(f, x0, x1, options);

fprintf("=== Secant Method Demonstration ===\n");
fprintf("f(x) = cos(x) - x,  x0 = %g, x1 = %g\n", x0, x1);
fprintf("Estimated root : %.12f\n", root);
fprintf("Exact root     : %.12f\n", exact);
fprintf("Absolute error : %.3e\n", abs(root - exact));
fprintf("Residual       : %.3e\n", info.residual);
fprintf("Iterations     : %d\n", info.iterations);
fprintf("Converged      : %d (%s)\n\n", info.converged, info.status);

% Convergence plot.
errors = abs(info.history.x_new - exact);
errors = max(errors, eps);
fig1 = figure("name", "Secant: convergence");
semilogy(info.history.iteration, errors, "co-", "LineWidth", 1.5, "MarkerSize", 7);
grid on;
xlabel("Iteration");
ylabel("|x_n - x^*|");
title("Secant Method Convergence");
print(fig1, fullfile(results_dir, "secant_convergence.png"), "-dpng");

% Plot the function with the estimated root.
fig2 = figure("name", "Secant: function and root");
x = linspace(-0.2, 1.2, 400);
plot(x, f(x), "LineWidth", 2);
hold on;
grid on;
plot(info.history.x_new, f(info.history.x_new), "co", "MarkerSize", 6);
plot(root, f(root), "rx", "MarkerSize", 14, "LineWidth", 2);
plot([x(1) x(end)], [0 0], "k--");
xlabel("x");
ylabel("f(x)");
title("Secant Method: f(x) = cos(x) - x");
legend("f(x)", "iterates", "estimated root", "y = 0", "Location", "northeast");
hold off;
print(fig2, fullfile(results_dir, "secant_function.png"), "-dpng");

% Plot the estimated root against iteration number.
fig3 = figure("name", "Secant: estimated root vs iteration");
plot(info.history.iteration, info.history.x_new, "co-", "LineWidth", 1.5, "MarkerSize", 6);
hold on;
grid on;
plot([info.history.iteration(1), info.history.iteration(end)], [exact, exact], ...
    "r--", "LineWidth", 1.2);
xlabel("Iteration");
ylabel("Root estimate x_n");
title("Secant: Estimated Root vs Iteration");
legend("Root estimate", "Exact root", "Location", "southeast");
hold off;
print(fig3, fullfile(results_dir, "secant_root_estimate.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
