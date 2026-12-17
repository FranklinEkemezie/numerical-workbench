% TRAPEZOIDAL_DEMO  Approximate an integral with the composite trapezoidal rule.
%
% Integrates sin(x) on [0, pi], illustrates the individual trapezoids and
% plots absolute integration error against the number of subintervals.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "calculus"));

results_dir = fullfile(script_dir, "..", "..", "results", "calculus");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) sin(x);
a = 0;
b = pi;
exact = 2;
n = 8;

[result, info] = composite_trapezoidal(f, a, b, n);

fprintf("=== Composite Trapezoidal Rule Demonstration ===\n");
fprintf("Integral of sin(x) on [0, pi], n = %d\n", n);
fprintf("Numerical approximation : %.12f\n", result);
fprintf("Exact integral          : %.12f\n", exact);
fprintf("Absolute error          : %.3e\n", abs(result - exact));
fprintf("Function evaluations    : %d\n", info.evaluations);
fprintf("Status                  : %s\n\n", info.status);

% Plot function and illustrated trapezoids.
xs = linspace(a, b, 400);
fig1 = figure("name", "Trapezoidal rule: function and trapezoids");
plot(xs, f(xs), "b-", "LineWidth", 2);
hold on;
pts = info.history.points(:);
vals = info.history.values(:);
for k = 1:numel(pts) - 1
    fill([pts(k) pts(k) pts(k+1) pts(k+1)], ...
         [0 vals(k) vals(k+1) 0], [0.85 0.90 1.0], "EdgeColor", [0.25 0.35 0.65]);
end
plot(pts, vals, "ro-", "MarkerSize", 5, "LineWidth", 1.2);
plot([a b], [0 0], "k--");
grid on;
xlabel("x");
ylabel("f(x)");
title(sprintf("Composite Trapezoidal Rule (n = %d, error = %.2e)", n, abs(result - exact)));
legend("sin(x)", "trapezoids", "sample points", "Location", "northeast");
hold off;
print(fig1, fullfile(results_dir, "trapezoidal_function_rule.png"), "-dpng");

% Absolute integration error against n.
n_values = [2 4 8 16 32 64 128];
errors = zeros(size(n_values));
for k = 1:numel(n_values)
    approx = composite_trapezoidal(f, a, b, n_values(k));
    errors(k) = abs(approx - exact);
end

fig2 = figure("name", "Trapezoidal rule: convergence");
loglog(n_values, max(errors, realmin), "bo-", "LineWidth", 1.5, "MarkerSize", 7);
grid on;
xlabel("Number of subintervals n");
ylabel("Absolute integration error");
title("Composite Trapezoidal Error vs Subintervals");
print(fig2, fullfile(results_dir, "trapezoidal_error_convergence.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
