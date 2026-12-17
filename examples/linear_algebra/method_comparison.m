% METHOD_COMPARISON  Compare direct and iterative linear solvers.
%
% Uses a common diagonally dominant system with the known exact solution
% [1; 2; -1; 3] and produces residual, error, combined convergence and
% performance plots for Gaussian elimination, Jacobi and Gauss-Seidel.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "linear_algebra"));

results_dir = fullfile(script_dir, "..", "..", "results", "linear_algebra");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

A = [10 -1 2 0; -1 11 -1 3; 2 -1 10 -1; 0 3 -1 8];
exact = [1; 2; -1; 3];
b = A * exact;
x0 = zeros(4, 1);
opts = struct("tol", 1e-10, "max_iter", 500);

t0 = tic();
[x_g, i_g] = gaussian_elimination(A, b);
t_g = toc(t0);

t0 = tic();
[x_j, i_j] = jacobi(A, b, x0, struct("tol", opts.tol, "max_iter", opts.max_iter));
t_j = toc(t0);

t0 = tic();
[x_gs, i_gs] = gauss_seidel(A, b, x0, struct("tol", opts.tol, "max_iter", opts.max_iter));
t_gs = toc(t0);

fprintf("=== Linear Algebra Method Comparison ===\n");
fprintf("%-20s %10s %12s %12s %12s\n", "Method", "Iterations", "Residual", "Max error", "Time (s)");
fprintf("%-20s %10d %12.3e %12.3e %12.3e\n", "Gaussian elim.", i_g.iterations, i_g.residual, max(abs(x_g - exact)), t_g);
fprintf("%-20s %10d %12.3e %12.3e %12.3e\n", "Jacobi", i_j.iterations, i_j.residual, max(abs(x_j - exact)), t_j);
fprintf("%-20s %10d %12.3e %12.3e %12.3e\n\n", "Gauss-Seidel", i_gs.iterations, i_gs.residual, max(abs(x_gs - exact)), t_gs);

err_j = sqrt(sum((i_j.history.x - repmat(exact', i_j.iterations, 1)).^2, 2));
err_gs = sqrt(sum((i_gs.history.x - repmat(exact', i_gs.iterations, 1)).^2, 2));

% 1. Iterative residual norms against iteration.
fig1 = figure("name", "Residual convergence comparison");
semilogy(i_j.history.iteration, i_j.history.residual, "b.-", "LineWidth", 1.5, "MarkerSize", 10);
hold on;
semilogy(i_gs.history.iteration, i_gs.history.residual, "g.-", "LineWidth", 1.5, "MarkerSize", 10);
grid on;
xlabel("Iteration");
ylabel("Residual norm ||A x - b||_2");
title("Jacobi vs Gauss-Seidel Residual Convergence");
legend("Jacobi", "Gauss-Seidel", "Location", "northeast");
hold off;
print(fig1, fullfile(results_dir, "residual_convergence_comparison.png"), "-dpng");

% 2. True solution error against iteration.
fig2 = figure("name", "Solution error comparison");
semilogy(i_j.history.iteration, max(err_j, eps), "b.-", "LineWidth", 1.5, "MarkerSize", 10);
hold on;
semilogy(i_gs.history.iteration, max(err_gs, eps), "g.-", "LineWidth", 1.5, "MarkerSize", 10);
grid on;
xlabel("Iteration");
ylabel("||x^{(k)} - x^*||_2");
title("Jacobi vs Gauss-Seidel Solution Error");
legend("Jacobi", "Gauss-Seidel", "Location", "northeast");
hold off;
print(fig2, fullfile(results_dir, "solution_error_comparison.png"), "-dpng");

% 3. Comparative convergence on common axes with both residual and error.
fig3 = figure("name", "Comparative convergence");
subplot(1, 2, 1);
semilogy(i_j.history.iteration, i_j.history.residual, "b.-", "LineWidth", 1.5);
hold on;
semilogy(i_gs.history.iteration, i_gs.history.residual, "g.-", "LineWidth", 1.5);
grid on;
xlabel("Iteration");
ylabel("Residual norm");
title("Residual");
legend("Jacobi", "Gauss-Seidel", "Location", "northeast");
subplot(1, 2, 2);
semilogy(i_j.history.iteration, max(err_j, eps), "b.-", "LineWidth", 1.5);
hold on;
semilogy(i_gs.history.iteration, max(err_gs, eps), "g.-", "LineWidth", 1.5);
grid on;
xlabel("Iteration");
ylabel("Solution error");
title("Error");
legend("Jacobi", "Gauss-Seidel", "Location", "northeast");
print(fig3, fullfile(results_dir, "method_comparison_convergence.png"), "-dpng");

% 4. Performance comparison: iteration counts and execution times.
fig4 = figure("name", "Performance comparison");
subplot(1, 2, 1);
bar([i_g.iterations, i_j.iterations, i_gs.iterations], 0.6);
set(gca, "XTickLabel", {"Gaussian", "Jacobi", "Gauss-Seidel"});
ylabel("Iterations / elimination steps");
title("Iteration Count");
grid on;
subplot(1, 2, 2);
bar(1000 * [t_g, t_j, t_gs], 0.6);
set(gca, "XTickLabel", {"Gaussian", "Jacobi", "Gauss-Seidel"});
ylabel("Execution time (ms)");
title("Execution Time");
grid on;
print(fig4, fullfile(results_dir, "performance_comparison.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
