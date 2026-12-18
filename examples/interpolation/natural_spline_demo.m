% NATURAL_SPLINE_DEMO  Interpolate unevenly spaced data with a natural cubic spline.
%
% Plots the original data points, the complete piecewise cubic spline, the
% analytical reference function and the absolute error. Endpoint second
% derivatives of the natural spline are shown to be approximately zero.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "interpolation"));

results_dir = fullfile(script_dir, "..", "..", "results", "interpolation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

x = [0 0.6 1.3 2.0 2.7 3.5 4.1 5.0];
y = sin(x);
f = @(x) sin(x);
xq = linspace(min(x), max(x), 301);
[yq, info] = cubic_spline(x, y, xq, "natural");
err = abs(yq - f(xq));

fprintf("=== Natural Cubic Spline Demonstration ===\n");
fprintf("Data points        : %d\n", info.data_points);
fprintf("Segments           : %d\n", info.segments);
fprintf("Max abs error      : %.3e\n", max(err));
fprintf("Left S''(x_0)      : %.3e\n", info.knot_second_derivatives(1));
fprintf("Right S''(x_N)     : %.3e\n", info.knot_second_derivatives(end));
fprintf("Boundary used      : %s\n", info.boundary);
fprintf("Status             : %s\n\n", info.status);

fig1 = figure("name", "Natural spline: interpolation");
plot(xq, f(xq), "k-", "LineWidth", 1.8);
hold on;
plot(xq, yq, "b-", "LineWidth", 1.8);
plot(x, y, "ro", "MarkerSize", 8, "MarkerFaceColor", "r");
plot(x, y, "r|", "MarkerSize", 14, "LineWidth", 1.3);
grid on;
xlabel("x");
ylabel("y");
title("Natural Cubic Spline Interpolation: sin(x) on Unevenly Spaced Nodes");
legend("sin(x)", "Natural cubic spline", "Data points", "Location", "northeast");
hold off;
print(fig1, fullfile(results_dir, "natural_spline_interpolation.png"), "-dpng");

fig2 = figure("name", "Natural spline: segment coefficients and error");
subplot(2, 1, 1);
for i = 1:info.segments
    xi = x(i); xj = x(i + 1);
    xs = linspace(xi, xj, 60)';
    h = xj - xi;
    c = info.coefficients(i, :);
    ys = c(1) + c(2) * (xs - xi) + c(3) * (xs - xi).^2 + c(4) * (xs - xi).^3;
    plot(xs, ys, "LineWidth", 2);
    hold on;
end
plot(x, y, "ko", "MarkerSize", 6, "MarkerFaceColor", "y");
grid on;
xlabel("x");
ylabel("y");
title("Individual Cubic Segments of the Natural Spline");
legend("Segment 1", "Segment 2", "Segment 3", "Segment 4", "Segment 5", "Segment 6", "Segment 7", "Data points", "Location", "northeast");
hold off;

subplot(2, 1, 2);
semilogy(xq, max(err, eps), "r-", "LineWidth", 1.5);
grid on;
xlabel("x");
ylabel("|S(x) - sin(x)|");
title("Natural Spline: Absolute Interpolation Error");
print(fig2, fullfile(results_dir, "natural_spline_error.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
