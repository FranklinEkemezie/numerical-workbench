% NEWTON_RAPHSON_DEMO  Demonstrate the Newton-Raphson method.
%
% Finds the root of f(x) = x^3 - x - 2 with derivative f'(x) = 3x^2 - 1
% starting from x0 = 2, then plots the root estimate against iteration,
% the convergence of the approximation error and the function with the
% estimated root.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "root_finding"));

results_dir = fullfile(script_dir, "..", "..", "results", "root_finding");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) x.^3 - x - 2;
df = @(x) 3 * x.^2 - 1;
x0 = 2;
exact = 1.5213797068045676;

options = struct("xtol", 1e-12, "ftol", 1e-12, "max_iter", 100);
[root, info] = newton_raphson(f, df, x0, options);

fprintf("=== Newton-Raphson Method Demonstration ===\n");
fprintf("f(x) = x^3 - x - 2,  x0 = %g\n", x0);
fprintf("Estimated root : %.12f\n", root);
fprintf("Exact root     : %.12f\n", exact);
fprintf("Absolute error : %.3e\n", abs(root - exact));
fprintf("Residual       : %.3e\n", info.residual);
fprintf("Iterations     : %d\n", info.iterations);
fprintf("Converged      : %d (%s)\n\n", info.converged, info.status);

% Convergence plot: error vs iteration on a logarithmic scale.
errors = abs(info.history.x - exact);
errors = max(errors, eps);
fig1 = figure("name", "Newton-Raphson: convergence");
semilogy(info.history.iteration, errors, "mo-", "LineWidth", 1.5, "MarkerSize", 7);
grid on;
xlabel("Iteration");
ylabel("|x_n - x^*|");
title("Newton-Raphson Convergence");
print(fig1, fullfile(results_dir, "newton_convergence.png"), "-dpng");

% Plot the function with the iterates.
fig2 = figure("name", "Newton-Raphson: function and iterates");
x = linspace(1.2, 2.4, 400);
plot(x, f(x), "LineWidth", 2);
hold on;
grid on;
plot(info.history.x, f(info.history.x), "mo", "MarkerSize", 6);
plot(root, f(root), "rx", "MarkerSize", 14, "LineWidth", 2);
plot([x(1) x(end)], [0 0], "k--");
xlabel("x");
ylabel("f(x)");
title("Newton-Raphson Iterates on f(x) = x^3 - x - 2");
legend("f(x)", "iterates", "estimated root", "y = 0", "Location", "northwest");
hold off;
print(fig2, fullfile(results_dir, "newton_function.png"), "-dpng");

% Plot the estimated root against iteration number.
fig3 = figure("name", "Newton-Raphson: estimated root vs iteration");
plot(info.history.iteration, info.history.x, "mo-", "LineWidth", 1.5, "MarkerSize", 6);
hold on;
grid on;
plot([info.history.iteration(1), info.history.iteration(end)], [exact, exact], ...
    "r--", "LineWidth", 1.2);
xlabel("Iteration");
ylabel("Root estimate x_n");
title("Newton-Raphson: Estimated Root vs Iteration");
legend("Root estimate", "Exact root", "Location", "southeast");
hold off;
print(fig3, fullfile(results_dir, "newton_root_estimate.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
