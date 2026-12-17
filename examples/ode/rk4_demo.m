% RK4_DEMO  Solve y' = y, y(0) = 1 with classical RK4.
%
% Compares the fourth-order solution with the analytical solution
% y(t) = exp(t) and plots the solution and absolute error.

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

[t, Y, info] = rk4(f, tspan, y0, n);
exact = exp(t);

fprintf("=== Classical RK4 Demonstration ===\n");
fprintf("ODE: dy/dt = y, y(0) = 1 on [%g, %g], n = %d\n", tspan(1), tspan(2), n);
fprintf("Step size         : %.4f\n", info.step_size);
fprintf("Steps             : %d\n", info.steps);
fprintf("Evaluations       : %d\n", info.evaluations);
fprintf("Final numerical   : %.10f\n", Y(end));
fprintf("Final analytical  : %.10f\n", exact(end));
fprintf("Final abs error   : %.3e\n", abs(Y(end) - exact(end)));
fprintf("Status            : %s\n\n", info.status);

fig1 = figure("name", "RK4: solution");
plot(t, exact, "k-", "LineWidth", 2);
hold on;
plot(t, Y, "rd--", "LineWidth", 1.3, "MarkerSize", 5);
grid on;
xlabel("Time t");
ylabel("y(t)");
title("Classical RK4 vs Analytical Solution (dy/dt = y)");
legend("Analytical", "RK4", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "rk4_solution.png"), "-dpng");

fig2 = figure("name", "RK4: absolute error");
semilogy(t, max(abs(Y - exact), eps), "b.-", "LineWidth", 1.5, "MarkerSize", 10);
grid on;
xlabel("Time t");
ylabel("|y_{num}(t) - y_{exact}(t)|");
title("Classical RK4: Absolute Error");
print(fig2, fullfile(results_dir, "rk4_error.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
