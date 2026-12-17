% GAUSS_SEIDEL_DEMO  Solve a diagonally dominant system with Gauss-Seidel.
%
% Plots the residual history and solution error against the known exact
% solution, then saves both figures as PNG files.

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
options = struct("tol", 1e-10, "max_iter", 500);

[x, info] = gauss_seidel(A, b, x0, options);

fprintf("=== Gauss-Seidel Iterative Method Demonstration ===\n");
fprintf("Exact solution    : [%g; %g; %g; %g]\n", exact);
fprintf("Computed solution : [%.10f; %.10f; %.10f; %.10f]\n", x);
fprintf("Residual norm     : %.3e\n", info.residual);
fprintf("Relative residual : %.3e\n", info.relative_residual);
fprintf("Iterations        : %d\n", info.iterations);
fprintf("Converged         : %d (%s)\n\n", info.converged, info.status);

errors = sqrt(sum((info.history.x - repmat(exact', info.iterations, 1)).^2, 2));

fig1 = figure("name", "Gauss-Seidel: residual convergence");
semilogy(info.history.iteration, info.history.residual, "g.-", "LineWidth", 1.5, "MarkerSize", 10);
grid on;
xlabel("Iteration");
ylabel("Residual norm ||A x - b||_2");
title("Gauss-Seidel Method: Residual Convergence");
print(fig1, fullfile(results_dir, "gauss_seidel_residual_convergence.png"), "-dpng");

fig2 = figure("name", "Gauss-Seidel: solution error");
semilogy(info.history.iteration, max(errors, eps), "m.-", "LineWidth", 1.5, "MarkerSize", 10);
grid on;
xlabel("Iteration");
ylabel("||x^{(k)} - x^*||_2");
title("Gauss-Seidel Method: Solution Error");
print(fig2, fullfile(results_dir, "gauss_seidel_solution_error.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
