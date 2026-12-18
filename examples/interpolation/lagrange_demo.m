% LAGRANGE_DEMO  Interpolate polynomial and trigonometric data with Lagrange polynomials.
%
% Shows the original data points, the interpolating polynomial, the original
% analytical function and the interpolation error. The second figure samples
% sin(x) more densely to illustrate the Runge phenomenon, and high-degree
% extrapolation is highlighted.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "interpolation"));

results_dir = fullfile(script_dir, "..", "..", "results", "interpolation");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

% 1. Exact reproduction of polynomial data, including extrapolation.
x_poly = [0 1 2 3 4];
y_poly = x_poly.^3 - 2 * x_poly.^2 + x_poly + 1;
poly_f = @(x) x.^3 - 2 * x.^2 + x + 1;
xq_poly = linspace(-1, 5, 241);
[yq_poly, info_poly] = lagrange_interpolation(x_poly, y_poly, xq_poly);

fprintf("=== Lagrange Polynomial Interpolation Demonstration ===\n");
fprintf("Cubic data: %d samples, %d query points\n", info_poly.data_points, info_poly.query_points);
fprintf("Max abs error over [-1, 5] (including extrapolation) : %.3e\n", ...
    max(abs(yq_poly - poly_f(xq_poly))));
fprintf("Extrapolated queries present                        : %d\n", info_poly.extrapolated);
fprintf("Status                                              : %s\n\n", info_poly.status);

fig1 = figure("name", "Lagrange: polynomial data");
plot(xq_poly, poly_f(xq_poly), "k-", "LineWidth", 2);
hold on;
plot(xq_poly, yq_poly, "b--", "LineWidth", 1.5);
plot(x_poly, y_poly, "ro", "MarkerSize", 8, "MarkerFaceColor", "r");
x_left = min(x_poly); x_right = max(x_poly);
plot([x_left x_left], ylim(), "k:", "LineWidth", 1.2);
plot([x_right x_right], ylim(), "k:", "LineWidth", 1.2);
grid on;
xlabel("x");
ylabel("y");
title("Lagrange Interpolation of Cubic Data (dotted lines mark data interval)");
legend("Analytical cubic", "Lagrange interpolant", "Data points", "Data interval", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "lagrange_polynomial.png"), "-dpng");

% 2. High-degree equally spaced sin samples: error and oscillations.
x_sin = linspace(0, 2 * pi, 11);
y_sin = sin(x_sin);
sin_f = @(x) sin(x);
xq_sin = linspace(-0.5, 2 * pi + 0.5, 401);
[yq_sin, info_sin] = lagrange_interpolation(x_sin, y_sin, xq_sin);
err_sin = abs(yq_sin - sin_f(xq_sin));

fprintf("sin(x) sampled at %d equally spaced points on [0, 2*pi]\n", numel(x_sin));
fprintf("Interpolation error (inside data interval)           : %.3e\n", ...
    max(err_sin(xq_sin >= 0 & xq_sin <= 2 * pi)));
fprintf("Extrapolation error grows outside the data interval  : %.3e\n", ...
    max(err_sin(xq_sin < 0 | xq_sin > 2 * pi)));
fprintf("Extrapolated flag                                    : %d\n\n", info_sin.extrapolated);

fig2 = figure("name", "Lagrange: sin samples and error");
subplot(2, 1, 1);
plot(xq_sin, sin_f(xq_sin), "k-", "LineWidth", 1.8);
hold on;
plot(xq_sin, yq_sin, "b-", "LineWidth", 1.4);
plot(x_sin, y_sin, "ro", "MarkerSize", 7, "MarkerFaceColor", "r");
plot([0 0], ylim(), "k:", "LineWidth", 1.1);
plot([2*pi 2*pi], ylim(), "k:", "LineWidth", 1.1);
grid on;
xlabel("x");
ylabel("y");
title("Lagrange Interpolation of sin(x): Equally Spaced Nodes and Extrapolation");
legend("sin(x)", "Lagrange degree 10", "Data points", "Data interval", "Location", "southwest");
hold off;

subplot(2, 1, 2);
semilogy(xq_sin, max(err_sin, eps), "r-", "LineWidth", 1.5);
grid on;
xlabel("x");
ylabel("|P(x) - sin(x)|");
title("Absolute Interpolation Error");
print(fig2, fullfile(results_dir, "lagrange_sin_error.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
