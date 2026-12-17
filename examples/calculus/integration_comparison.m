% INTEGRATION_COMPARISON  Compare composite trapezoidal and Simpson rules.
%
% Integrates sin(x) over [0, pi] for increasing even n, tabulates absolute
% and relative errors, evaluations and execution time, and plots both
% convergence curves on the same logarithmic axes.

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
n_values = [4 8 16 32 64 128];

err_trap = zeros(size(n_values));
err_simp = zeros(size(n_values));
time_trap = zeros(size(n_values));
time_simp = zeros(size(n_values));

fprintf("=== Integration Method Comparison ===\n");
fprintf("%4s | %12s %12s %10s | %12s %12s %10s\n", ...
    "n", "Trap abs err", "Trap rel err", "Trap time", "Simp abs err", "Simp rel err", "Simp time");

for k = 1:numel(n_values)
    n = n_values(k);

    t0 = tic();
    [r_trap, info_trap] = composite_trapezoidal(f, a, b, n);
    time_trap(k) = toc(t0);

    t0 = tic();
    [r_simp, info_simp] = composite_simpson(f, a, b, n);
    time_simp(k) = toc(t0);

    err_trap(k) = abs(r_trap - exact);
    err_simp(k) = abs(r_simp - exact);

    fprintf("%4d | %12.3e %12.3e %10.3f | %12.3e %12.3e %10.3f\n", ...
        n, err_trap(k), err_trap(k) / abs(exact), time_trap(k), ...
        err_simp(k), err_simp(k) / abs(exact), time_simp(k));
    fprintf("     evaluations: trapezoidal=%d, Simpson=%d; statuses: %s / %s\n", ...
        info_trap.evaluations, info_simp.evaluations, info_trap.status, info_simp.status);
end
fprintf("\n");

fig1 = figure("name", "Integration error comparison");
loglog(n_values, max(err_trap, realmin), "bo-", "LineWidth", 1.8, "MarkerSize", 7);
hold on;
loglog(n_values, max(err_simp, realmin), "gs-", "LineWidth", 1.8, "MarkerSize", 7);
grid on;
xlabel("Number of subintervals n");
ylabel("Absolute integration error");
title("Trapezoidal vs Simpson Error for sin(x) on [0, pi]");
legend("Composite Trapezoidal", "Composite Simpson 1/3", "Location", "southwest");
hold off;
print(fig1, fullfile(results_dir, "integration_error_comparison.png"), "-dpng");

fig2 = figure("name", "Integration performance comparison");
subplot(1, 2, 1);
loglog(n_values, max(time_trap, eps), "bo-", "LineWidth", 1.5);
hold on;
loglog(n_values, max(time_simp, eps), "gs-", "LineWidth", 1.5);
grid on;
xlabel("n");
ylabel("Execution time (s)");
title("Execution Time");
legend("Trapezoidal", "Simpson", "Location", "northwest");
subplot(1, 2, 2);
bar([info_trap.evaluations, info_simp.evaluations]);
set(gca, "XTickLabel", {"Trapezoidal", "Simpson"});
ylabel("Function evaluations");
title(sprintf("Evaluations at n = %d", n_values(end)));
grid on;
print(fig2, fullfile(results_dir, "integration_performance.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
