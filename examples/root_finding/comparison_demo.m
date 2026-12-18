% COMPARISON_DEMO  Compare bisection, Newton-Raphson and Secant on one root.
%
% All three methods solve f(x) = x^3 - x - 2 for the root near 1.52138 and
% the script reports iterations, residuals, errors and execution times, and
% produces error convergence, root-estimate convergence and function plots.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "root_finding"));

results_dir = fullfile(script_dir, "..", "..", "results", "root_finding");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

f = @(x) x.^3 - x - 2;
df = @(x) 3 * x.^2 - 1;
exact = 1.5213797068045676;

opts_b = struct("xtol", 1e-10, "ftol", 1e-12, "max_iter", 200);
opts_n = struct("xtol", 1e-10, "ftol", 1e-12, "max_iter", 100);
opts_s = struct("xtol", 1e-10, "ftol", 1e-12, "max_iter", 100);

t0 = tic();
[r_b, i_b] = bisection(f, 1, 2, opts_b);
t_b = toc(t0);

t0 = tic();
[r_n, i_n] = newton_raphson(f, df, 2, opts_n);
t_n = toc(t0);

t0 = tic();
[r_s, i_s] = secant(f, 1, 2, opts_s);
t_s = toc(t0);

fprintf("=== Root-Finding Method Comparison ===\n");
fprintf("f(x) = x^3 - x - 2, exact root = %.12f\n\n", exact);
fprintf("%-18s %10s %14s %12s %12s %12s\n", "Method", "Iterations", "Root", "Residual", "Error", "Time (s)");
fprintf("%-18s %10d %14.10f %12.3e %12.3e %12.3e\n", "Bisection", i_b.iterations, r_b, i_b.residual, abs(r_b - exact), t_b);
fprintf("%-18s %10d %14.10f %12.3e %12.3e %12.3e\n", "Newton-Raphson", i_n.iterations, r_n, i_n.residual, abs(r_n - exact), t_n);
fprintf("%-18s %10d %14.10f %12.3e %12.3e %12.3e\n\n", "Secant", i_s.iterations, r_s, i_s.residual, abs(r_s - exact), t_s);

% Convergence comparison: approximation error vs iteration.
err_b = max(abs(i_b.history.c - exact), eps);
err_n = max(abs(i_n.history.x - exact), eps);
err_s = max(abs(i_s.history.x_new - exact), eps);

fig1 = figure("name", "Root-finding convergence comparison");
semilogy(i_b.history.iteration, err_b, "b.-", "LineWidth", 1.5, "MarkerSize", 10);
hold on;
semilogy(i_n.history.iteration, err_n, "ro-", "LineWidth", 1.5, "MarkerSize", 7);
semilogy(i_s.history.iteration, err_s, "gs-", "LineWidth", 1.5, "MarkerSize", 7);
grid on;
xlabel("Iteration");
ylabel("|x_n - x^*|");
title("Convergence Comparison: Bisection vs Newton-Raphson vs Secant");
legend("Bisection", "Newton-Raphson", "Secant", "Location", "northeast");
print(fig1, fullfile(results_dir, "root_finding_comparison_convergence.png"), "-dpng");

% Function plot with the estimated roots.
fig2 = figure("name", "Root-finding function and roots");
x = linspace(1, 2.2, 400);
plot(x, f(x), "k-", "LineWidth", 2);
hold on;
grid on;
plot(r_b, f(r_b), "bo", "MarkerSize", 9, "LineWidth", 1.5);
plot(r_n, f(r_n), "r+", "MarkerSize", 11, "LineWidth", 1.5);
plot(r_s, f(r_s), "gx", "MarkerSize", 11, "LineWidth", 1.5);
plot([x(1) x(end)], [0 0], "k--");
xlabel("x");
ylabel("f(x)");
title("Root Estimates on f(x) = x^3 - x - 2");
legend("f(x)", "Bisection", "Newton-Raphson", "Secant", "y = 0", "Location", "northwest");
hold off;
print(fig2, fullfile(results_dir, "root_finding_comparison_function.png"), "-dpng");

% Estimated root estimate against iteration for all three methods.
max_iter_plot = max([numel(i_b.history.iteration), numel(i_n.history.iteration), ...
    numel(i_s.history.iteration)]);
fig3 = figure("name", "Root-finding: estimated root vs iteration");
plot(i_b.history.iteration, i_b.history.c, "b.-", "LineWidth", 1.5, "MarkerSize", 10);
hold on;
plot(i_n.history.iteration, i_n.history.x, "ro-", "LineWidth", 1.5, "MarkerSize", 7);
plot(i_s.history.iteration, i_s.history.x_new, "gs-", "LineWidth", 1.5, "MarkerSize", 7);
plot([1, max_iter_plot], [exact, exact], "k--", "LineWidth", 1.2);
grid on;
xlabel("Iteration");
ylabel("Root estimate x_n");
title("Estimated Root vs Iteration: Bisection vs Newton-Raphson vs Secant");
legend("Bisection", "Newton-Raphson", "Secant", "Exact root", "Location", "northeast");
hold off;
print(fig3, fullfile(results_dir, "root_finding_comparison_root_estimates.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
