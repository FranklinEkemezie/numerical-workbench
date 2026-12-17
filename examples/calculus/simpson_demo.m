% SIMPSON_DEMO  Approximate an integral with the composite Simpson 1/3 rule.
%
% Integrates sin(x) on [0, pi] with n = 8, illustrates quadratic pieces over
% pairs of subintervals where practical, and plots error against n.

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

[result, info] = composite_simpson(f, a, b, n);

fprintf("=== Composite Simpson's 1/3 Rule Demonstration ===\n");
fprintf("Integral of sin(x) on [0, pi], n = %d\n", n);
fprintf("Numerical approximation : %.12f\n", result);
fprintf("Exact integral          : %.12f\n", exact);
fprintf("Absolute error          : %.3e\n", abs(result - exact));
fprintf("Function evaluations    : %d\n", info.evaluations);
fprintf("Status                  : %s\n\n", info.status);

% Plot function and piecewise quadratic interpolants on each pair.
fig1 = figure("name", "Simpson rule: function and quadratic panels");
xs = linspace(a, b, 500);
plot(xs, f(xs), "k-", "LineWidth", 2);
hold on;
pts = info.history.points(:);
vals = info.history.values(:);
colors = [0.85 0.2 0.2; 0.1 0.55 0.2; 0.2 0.35 0.85; 0.65 0.25 0.75];
for p = 1:(numel(pts) - 1) / 2
    idx = (2*p - 1):(2*p + 1);
    xp = linspace(pts(idx(1)), pts(idx(3)), 60);
    coef = polyfit(pts(idx), vals(idx), 2);
    yp = polyval(coef, xp);
    c = colors(mod(p - 1, size(colors, 1)) + 1, :);
    plot(xp, yp, "--", "Color", c, "LineWidth", 1.6);
    fill([xp(:); flipud(xp(:))], [yp(:); zeros(numel(xp), 1)], c, ...
         "FaceAlpha", 0.10, "EdgeColor", "none");
end
plot(pts, vals, "ro", "MarkerSize", 5, "MarkerFaceColor", "r");
plot([a b], [0 0], "k--");
grid on;
xlabel("x");
ylabel("f(x)");
title(sprintf("Composite Simpson's 1/3 Rule (n = %d, error = %.2e)", n, abs(result - exact)));
legend("sin(x)", "quadratic panel fits", "sample points", "Location", "northeast");
hold off;
print(fig1, fullfile(results_dir, "simpson_function_rule.png"), "-dpng");

% Absolute integration error against n.
n_values = [2 4 8 16 32 64];
errors = zeros(size(n_values));
for k = 1:numel(n_values)
    approx = composite_simpson(f, a, b, n_values(k));
    errors(k) = abs(approx - exact);
end

fig2 = figure("name", "Simpson rule: convergence");
loglog(n_values, max(errors, realmin), "go-", "LineWidth", 1.5, "MarkerSize", 7);
grid on;
xlabel("Number of subintervals n");
ylabel("Absolute integration error");
title("Composite Simpson Error vs Subintervals");
print(fig2, fullfile(results_dir, "simpson_error_convergence.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
