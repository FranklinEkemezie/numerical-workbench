% GAUSSIAN_ELIMINATION_DEMO  Solve A*x = b with partially pivoted elimination.
%
% Example system has the exact integer solution [2; 3; -1]. The demo prints
% solution diagnostics, plots selected pivot magnitudes, and saves a PNG.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "linear_algebra"));

results_dir = fullfile(script_dir, "..", "..", "results", "linear_algebra");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

A = [2 1 -1; -3 -1 2; -2 1 2];
b = [8; -11; -3];
exact = [2; 3; -1];

[x, info] = gaussian_elimination(A, b);

fprintf("=== Gaussian Elimination Demonstration ===\n");
fprintf("Expected solution : [%g; %g; %g]\n", exact(1), exact(2), exact(3));
fprintf("Computed solution : [%.10f; %.10f; %.10f]\n", x(1), x(2), x(3));
fprintf("Residual norm     : %.3e\n", info.residual);
fprintf("Iterations        : %d\n", info.iterations);
fprintf("Converged         : %d (%s)\n", info.converged, info.status);
fprintf("Max abs error     : %.3e\n\n", max(abs(x - exact)));

% Plot pivot magnitudes recorded during forward elimination.
fig1 = figure("name", "Gaussian elimination: pivot magnitudes");
pivots = abs(info.history.pivots(:));
bar(1:numel(pivots), pivots, "FaceColor", [0.2 0.45 0.75]);
grid on;
xlabel("Elimination step");
ylabel("|pivot|");
title("Gaussian Elimination with Partial Pivoting: Pivot Magnitudes");
print(fig1, fullfile(results_dir, "gaussian_pivots.png"), "-dpng");

fprintf("Plot saved to %s\n", results_dir);
