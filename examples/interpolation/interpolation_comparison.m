% INTERPOLATION_COMPARISON  Compare Lagrange and cubic spline interpolation.
%
% Uses the Runge function 1/(1+25*x^2) and sin(x) on common datasets to
% compare maximum/mean absolute error, execution time and boundary-condition
% behaviour, producing the comparative visualisations required by docs/5.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "interpolation"));

results_dir = fullfile(script_dir, "..", "..", "results", "interpolation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

% Common dataset: Runge function on [-1, 1] with equally spaced points.
x = linspace(-1, 1, 11);
f = @(x) 1 ./ (1 + 25 * x.^2);
df = @(x) -50 * x ./ (1 + 25 * x.^2).^2;
y = f(x);
xq = linspace(-1, 1, 401);
f_exact = f(xq);
clamped = struct("type", "clamped", "left_slope", df(x(1)), "right_slope", df(x(end)));

t0 = tic(); [y_lag, i_lag] = lagrange_interpolation(x, y, xq); t_lag = toc(t0);
t0 = tic(); [y_spl, i_spl] = cubic_spline(x, y, xq, "natural"); t_spl = toc(t0);
t0 = tic(); [y_cl, i_cl] = cubic_spline(x, y, xq, clamped); t_cl = toc(t0);

err_lag = abs(y_lag - f_exact);
err_spl = abs(y_spl - f_exact);
err_cl = abs(y_cl - f_exact);

fprintf("=== Interpolation Method Comparison (Runge function, n = %d points) ===\n", numel(x));
fprintf("%-22s %12s %12s %12s\n", "Method", "Max error", "Mean error", "Time (s)");
fprintf("%-22s %12.3e %12.3e %12.3e\n", "Lagrange", max(err_lag), mean(err_lag), t_lag);
fprintf("%-22s %12.3e %12.3e %12.3e\n", "Natural cubic spline", max(err_spl), mean(err_spl), t_spl);
fprintf("%-22s %12.3e %12.3e %12.3e\n", "Clamped cubic spline", max(err_cl), mean(err_cl), t_cl);
fprintf("Statuses: Lagrange=%s | Natural=%s | Clamped=%s\n\n", i_lag.status, i_spl.status, i_cl.status);

% 1. Data, Lagrange polynomial, natural and clamped splines vs analytical.
fig1 = figure("name", "Interpolation comparison: curves");
plot(xq, f_exact, "k-", "LineWidth", 2.2);
hold on;
plot(xq, y_lag, "b--", "LineWidth", 1.4);
plot(xq, y_spl, "g-.", "LineWidth", 1.6);
plot(xq, y_cl, "m:", "LineWidth", 1.8);
plot(x, y, "ro", "MarkerSize", 8, "MarkerFaceColor", "r");
grid on;
xlabel("x");
ylabel("y");
title("Lagrange vs Cubic Spline Interpolation of the Runge Function");
legend("f(x) = 1/(1+25x^2)", "Lagrange", "Natural spline", "Clamped spline", "Data points", "Location", "south");
hold off;
print(fig1, fullfile(results_dir, "interpolation_method_comparison.png"), "-dpng");

% 2. Absolute error for both methods (and clamped spline).
fig2 = figure("name", "Interpolation comparison: absolute error");
semilogy(xq, max(err_lag, eps), "b-", "LineWidth", 1.5);
hold on;
semilogy(xq, max(err_spl, eps), "g-", "LineWidth", 1.5);
semilogy(xq, max(err_cl, eps), "m-", "LineWidth", 1.5);
grid on;
xlabel("x");
ylabel("|f(x) - interpolant|");
title("Absolute Interpolation Error on the Runge Function");
legend("Lagrange", "Natural spline", "Clamped spline", "Location", "northwest");
hold off;
print(fig2, fullfile(results_dir, "interpolation_error_comparison.png"), "-dpng");

% 3. Natural vs clamped boundary conditions on the same dataset.
fig3 = figure("name", "Interpolation comparison: boundary conditions");
plot(xq, y_spl, "g-", "LineWidth", 1.8);
hold on;
plot(xq, y_cl, "m--", "LineWidth", 1.8);
plot(xq, f_exact, "k:", "LineWidth", 1.5);
plot(x, y, "ro", "MarkerSize", 8, "MarkerFaceColor", "r");
plot([x(1) x(end)], [y(1) y(end)], "ks", "MarkerSize", 9);
grid on;
xlabel("x");
ylabel("y");
title("Natural vs Clamped Cubic Spline Boundary Conditions");
legend("Natural spline", "Clamped spline", "Analytical f(x)", "Data points", "Endpoints", "Location", "south");
hold off;
print(fig3, fullfile(results_dir, "spline_boundary_comparison.png"), "-dpng");

% 4. Same comparison on the trigonometric dataset sin(x) with uneven spacing.
x2 = [0 0.4 1.1 1.9 2.6 3.4 4.2 5.0 5.8 6.283185307179586];
y2 = sin(x2);
f2 = @(x) sin(x);
df2 = @(x) cos(x);
xq2 = linspace(0, 2 * pi, 401);
clamped2 = struct("type", "clamped", "left_slope", df2(x2(1)), "right_slope", df2(x2(end)));
[y2_lag, ~] = lagrange_interpolation(x2, y2, xq2);
[y2_spl, ~] = cubic_spline(x2, y2, xq2, "natural");
[y2_cl, ~] = cubic_spline(x2, y2, xq2, clamped2);
exact2 = f2(xq2);

fprintf("sin(x) dataset (uneven nodes): max errors Lagrange=%.3e, natural=%.3e, clamped=%.3e\n\n", ...
    max(abs(y2_lag - exact2)), max(abs(y2_spl - exact2)), max(abs(y2_cl - exact2)));

fig4 = figure("name", "Interpolation comparison: sin dataset");
plot(xq2, exact2, "k-", "LineWidth", 2.0);
hold on;
plot(xq2, y2_lag, "b--", "LineWidth", 1.3);
plot(xq2, y2_spl, "g-.", "LineWidth", 1.5);
plot(xq2, y2_cl, "m:", "LineWidth", 1.5);
plot(x2, y2, "ro", "MarkerSize", 7, "MarkerFaceColor", "r");
grid on;
xlabel("x");
ylabel("y");
title("Interpolation Comparison on Unevenly Spaced sin(x) Samples");
legend("sin(x)", "Lagrange", "Natural spline", "Clamped spline", "Data points", "Location", "southwest");
hold off;
print(fig4, fullfile(results_dir, "interpolation_sin_comparison.png"), "-dpng");

% 5. Execution-time comparison bar chart.
fig5 = figure("name", "Interpolation comparison: timing");
bar(1000 * [t_lag, t_spl, t_cl]);
set(gca, "XTickLabel", {"Lagrange", "Natural spline", "Clamped spline"});
ylabel("Execution time (ms)");
title("Interpolation Execution Time");
grid on;
print(fig5, fullfile(results_dir, "interpolation_timing.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
