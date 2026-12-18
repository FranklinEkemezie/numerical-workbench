% CLAMPED_SPLINE_DEMO  Interpolate cubic data with a clamped cubic spline.
%
% Supplying exact endpoint slopes lets the clamped spline reproduce the cubic
% exactly. The plots show the original points, the spline, the analytical
% cubic, the clamped endpoint tangents and the interpolation error.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "interpolation"));

results_dir = fullfile(script_dir, "..", "..", "results", "interpolation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

x = [-1 -0.4 0.3 1.0 1.7 2.2];
y = x.^3 - 2 * x.^2 + x + 1;
f = @(x) x.^3 - 2 * x.^2 + x + 1;
df = @(x) 3 * x.^2 - 4 * x + 1;
boundary = struct("type", "clamped", "left_slope", df(x(1)), "right_slope", df(x(end)));
xq = linspace(min(x), max(x), 301);
[yq, info] = cubic_spline(x, y, xq, boundary);
err = abs(yq - f(xq));

fprintf("=== Clamped Cubic Spline Demonstration ===\n");
fprintf("Boundary        : %s (m0 = %.6f, mN = %.6f)\n", boundary.type, boundary.left_slope, boundary.right_slope);
fprintf("Segments        : %d\n", info.segments);
fprintf("Max abs error   : %.3e\n", max(err));
fprintf("Status          : %s\n\n", info.status);

fig1 = figure("name", "Clamped spline: cubic reproduction");
plot(xq, f(xq), "k-", "LineWidth", 2.2);
hold on;
plot(xq, yq, "r--", "LineWidth", 1.8);
plot(x, y, "bo", "MarkerSize", 8, "MarkerFaceColor", "b");

% Draw short tangent vectors at the clamped endpoints.
dx_tan = 0.35;
for side = 1:2
    if side == 1
        xe = x(1); ye = y(1); slope = boundary.left_slope;
    else
        xe = x(end); ye = y(end); slope = boundary.right_slope;
    end
    plot(xe + [-dx_tan dx_tan], ye + slope * [-dx_tan dx_tan], "g-", "LineWidth", 2);
    plot(xe, ye, "gs", "MarkerSize", 10, "MarkerFaceColor", "g");
end
grid on;
xlabel("x");
ylabel("y");
title("Clamped Cubic Spline: Reproduces a Cubic Polynomial");
legend("Analytical cubic", "Clamped spline", "Data points", "Clamped endpoint tangents", "Clamped endpoints", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "clamped_spline_interpolation.png"), "-dpng");

fig2 = figure("name", "Clamped spline: error");
semilogy(xq, max(err, eps), "r-", "LineWidth", 1.5);
grid on;
xlabel("x");
ylabel("|S(x) - f(x)|");
title("Clamped Spline: Absolute Interpolation Error");
print(fig2, fullfile(results_dir, "clamped_spline_error.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
