% METHOD_COMPARISON  Compare Euler, Heun and RK4 on y' = y, y(0) = 1.
%
% Produces the required comparative visualisations: numerical vs analytical
% solutions, absolute error against time, final error against step size,
% log-log error convergence and computational cost.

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

[t, Ye, ie] = euler(f, tspan, y0, n);
[~, Yh, ih] = heun(f, tspan, y0, n);
[~, Yr, ir] = rk4(f, tspan, y0, n);
exact = exp(t);

fprintf("=== ODE Method Comparison (dy/dt = y, n = %d) ===\n", n);
fprintf("%-8s %10s %12s %12s %12s %12s\n", ...
    "Method", "Steps", "Evaluations", "Final value", "Abs error", "Order");
fprintf("%-8s %10d %12d %12.8f %12.3e %12s\n", "Euler", ie.steps, ie.evaluations, Ye(end), abs(Ye(end) - exact(end)), "O(h)");
fprintf("%-8s %10d %12d %12.8f %12.3e %12s\n", "Heun", ih.steps, ih.evaluations, Yh(end), abs(Yh(end) - exact(end)), "O(h^2)");
fprintf("%-8s %10d %12d %12.8f %12.3e %12s\n\n", "RK4", ir.steps, ir.evaluations, Yr(end), abs(Yr(end) - exact(end)), "O(h^4)");

% 1. Numerical solutions against the analytical solution.
fig1 = figure("name", "ODE comparison: solutions");
plot(t, exact, "k-", "LineWidth", 2.2);
hold on;
plot(t, Ye, "bo--", "LineWidth", 1.2, "MarkerSize", 4);
plot(t, Yh, "gs-.", "LineWidth", 1.2, "MarkerSize", 4);
plot(t, Yr, "rd:", "LineWidth", 1.4, "MarkerSize", 4);
grid on;
xlabel("Time t");
ylabel("y(t)");
title("ODE Methods vs Analytical Solution (dy/dt = y)");
legend("Analytical", "Euler", "Heun", "RK4", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "ode_method_solutions.png"), "-dpng");

% 2. Absolute error against time.
fig2 = figure("name", "ODE comparison: absolute error");
semilogy(t, max(abs(Ye - exact), eps), "bo--", "LineWidth", 1.2, "MarkerSize", 4);
hold on;
semilogy(t, max(abs(Yh - exact), eps), "gs-.", "LineWidth", 1.2, "MarkerSize", 4);
semilogy(t, max(abs(Yr - exact), eps), "rd:", "LineWidth", 1.4, "MarkerSize", 4);
grid on;
xlabel("Time t");
ylabel("|y_{num}(t) - y_{exact}(t)|");
title("Absolute Error vs Time");
legend("Euler", "Heun", "RK4", "Location", "southeast");
hold off;
print(fig2, fullfile(results_dir, "ode_absolute_error.png"), "-dpng");

% 3. Final absolute error against step size.
n_values = [10 20 40 80 160 320 640];
h_values = (tspan(2) - tspan(1)) ./ n_values;
err_e = zeros(size(n_values));
err_h = zeros(size(n_values));
err_r = zeros(size(n_values));
for k = 1:numel(n_values)
    [~, Yk, ~] = euler(f, tspan, y0, n_values(k));
    err_e(k) = abs(Yk(end) - exp(tspan(2)));
    [~, Yk, ~] = heun(f, tspan, y0, n_values(k));
    err_h(k) = abs(Yk(end) - exp(tspan(2)));
    [~, Yk, ~] = rk4(f, tspan, y0, n_values(k));
    err_r(k) = abs(Yk(end) - exp(tspan(2)));
end

fig3 = figure("name", "ODE comparison: error vs step size");
loglog(h_values, max(err_e, eps), "bo-", "LineWidth", 1.4, "MarkerSize", 6);
hold on;
loglog(h_values, max(err_h, eps), "gs-", "LineWidth", 1.4, "MarkerSize", 6);
loglog(h_values, max(err_r, eps), "rd-", "LineWidth", 1.4, "MarkerSize", 6);
grid on;
xlabel("Step size h");
ylabel("Final absolute error");
title("Final Absolute Error vs Step Size (log-log)");
legend("Euler", "Heun", "RK4", "Location", "southeast");
hold off;
print(fig3, fullfile(results_dir, "ode_error_vs_step_size.png"), "-dpng");

% 4. Performance analysis: evaluations and execution time.
n_bench = 2000;
times = zeros(1, 3);
for rep = 1:3
    t0 = tic(); [~, ~, ib_e] = euler(f, tspan, y0, n_bench); times(1) = times(1) + toc(t0);
    t0 = tic(); [~, ~, ib_h] = heun(f, tspan, y0, n_bench); times(2) = times(2) + toc(t0);
    t0 = tic(); [~, ~, ib_r] = rk4(f, tspan, y0, n_bench); times(3) = times(3) + toc(t0);
end
times = times / 3;

fprintf("Benchmark with n = %d steps (average of 3 runs):\n", n_bench);
fprintf("  Euler: %d evaluations, %.4f ms\n", ib_e.evaluations, 1000 * times(1));
fprintf("  Heun : %d evaluations, %.4f ms\n", ib_h.evaluations, 1000 * times(2));
fprintf("  RK4  : %d evaluations, %.4f ms\n\n", ib_r.evaluations, 1000 * times(3));

fig4 = figure("name", "ODE comparison: cost");
subplot(1, 2, 1);
bar([ib_e.evaluations, ib_h.evaluations, ib_r.evaluations]);
set(gca, "XTickLabel", {"Euler", "Heun", "RK4"});
ylabel("Derivative evaluations");
title("Evaluations");
grid on;
subplot(1, 2, 2);
bar(max(1000 * times, eps));
set(gca, "XTickLabel", {"Euler", "Heun", "RK4"});
ylabel("Execution time (ms)");
title("Execution Time");
grid on;
print(fig4, fullfile(results_dir, "ode_performance.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
