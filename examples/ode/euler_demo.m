% EULER_DEMO  Solve y' = y, y(0) = 1 with Euler's method.
%
% Compares the numerical solution with the analytical solution y(t) = exp(t)
% and plots both solutions together with the absolute error.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "ode"));

results_dir = fullfile(script_dir, "..", "..", "results", "ode");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(t, y) y;
tspan = [0 1];
y0 = 1;
n = 20;

[t, Y, info] = euler(f, tspan, y0, n);
exact = exp(t);

fprintf("=== Euler's Method Demonstration ===\n");
fprintf("ODE: dy/dt = y, y(0) = 1 on [%g, %g], n = %d\n", tspan(1), tspan(2), n);
fprintf("Step size         : %.4f\n", info.step_size);
fprintf("Steps             : %d\n", info.steps);
fprintf("Evaluations       : %d\n", info.evaluations);
fprintf("Final numerical   : %.10f\n", Y(end));
fprintf("Final analytical  : %.10f\n", exact(end));
fprintf("Final abs error   : %.3e\n", abs(Y(end) - exact(end)));
fprintf("Status            : %s\n\n", info.status);

fig1 = figure("name", "Euler method: solution");
plot(t, exact, "k-", "LineWidth", 2);
hold on;
plot(t, Y, "bo--", "LineWidth", 1.3, "MarkerSize", 5);
grid on;
xlabel("Time t");
ylabel("y(t)");
title("Euler's Method vs Analytical Solution (dy/dt = y)");
legend("Analytical", "Euler", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "euler_solution.png"), "-dpng");

fig2 = figure("name", "Euler method: absolute error");
semilogy(t, max(abs(Y - exact), eps), "r.-", "LineWidth", 1.5, "MarkerSize", 10);
grid on;
xlabel("Time t");
ylabel("|y_{num}(t) - y_{exact}(t)|");
title("Euler's Method: Absolute Error");
print(fig2, fullfile(results_dir, "euler_error.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
