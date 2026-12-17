% CENTRAL_DIFFERENCE_DEMO  Approximate f'(x) and visualise error vs step size.
%
% Demonstrates the tangent line at x0 and shows the trade-off between
% truncation error and floating-point round-off as h varies.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "calculus"));

results_dir = fullfile(script_dir, "..", "..", "results", "calculus");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) x.^3 + 2 * x.^2 - 5 * x + 1;
df = @(x) 3 * x.^2 + 4 * x - 5;
x0 = 1.5;
h = 1e-5;

[result, info] = central_difference(f, x0, h);
exact = df(x0);

fprintf("=== Central Difference Demonstration ===\n");
fprintf("f(x) = x^3 + 2x^2 - 5x + 1 at x0 = %.2f, h = %.1e\n", x0, h);
fprintf("Numerical derivative : %.12f\n", result);
fprintf("Analytical derivative: %.12f\n", exact);
fprintf("Absolute error       : %.3e\n", abs(result - exact));
fprintf("Evaluations          : %d (%s)\n\n", info.evaluations, info.status);

% Function curve, evaluation point and tangent line.
fig1 = figure("name", "Central difference: function and tangent");
xs = linspace(x0 - 0.7, x0 + 0.7, 300);
ys = f(xs);
tangent = f(x0) + result * (xs - x0);
plot(xs, ys, "b-", "LineWidth", 2);
hold on;
plot(xs, tangent, "r--", "LineWidth", 1.8);
plot(x0, f(x0), "ko", "MarkerFaceColor", "y", "MarkerSize", 9);
grid on;
xlabel("x");
ylabel("f(x)");
title("Central Difference: Tangent Line at x_0");
legend("f(x)", "tangent via numerical derivative", "evaluation point", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "central_difference_function.png"), "-dpng");

% Absolute derivative error against step size.
h_values = logspace(-1, -8, 30);
error_values = zeros(size(h_values));
for k = 1:numel(h_values)
    approx = central_difference(f, x0, h_values(k));
    error_values(k) = abs(approx - exact);
end

fig2 = figure("name", "Central difference: step-size error");
loglog(h_values, max(error_values, eps), "mo-", "LineWidth", 1.5, "MarkerSize", 5);
grid on;
xlabel("Step size h");
ylabel("|f''_{num}(x_0) - f'(x_0)|");
title("Central Difference Error vs Step Size");
print(fig2, fullfile(results_dir, "central_difference_step_error.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
