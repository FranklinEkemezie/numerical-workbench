% MOVING_AVERAGE_DEMO  Demonstrate the causal moving-average filter.
%
% Filters a noisy step-like signal with a moving average of window length
% M, plots the original and smoothed signals, and reports the filter
% coefficients and group delay.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "signal_processing"));

results_dir = fullfile(script_dir, "..", "..", "results", "signal_processing");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

% Noisy step signal.
rng(0);
N = 100;
x = zeros(N, 1);
x(51:end) = 5;
x = x + 0.5 * randn(N, 1);

M = 11;
[y, info] = moving_average(x, M);

fprintf("=== Moving-Average Filter Demonstration ===\n");
fprintf("Window length M = %d\n", M);
fprintf("Filter coefficients: %s\n", mat2str(info.coefficients));
fprintf("Group delay: %g samples\n", info.delay);
fprintf("Output length: %d (matches input)\n", numel(y));
fprintf("Status: %s\n\n", info.status);

% Plot original vs smoothed signal.
fig1 = figure("name", "Moving average: signal smoothing");
t = (1:N)';
plot(t, x, "k-", "LineWidth", 1, "Color", [0.7 0.7 0.7]);
hold on;
grid on;
plot(t, y, "b-", "LineWidth", 2);
plot([51 51], ylim(), "r--", "LineWidth", 1.2);
xlabel("Sample index");
ylabel("Amplitude");
title("Causal Moving-Average Smoothing (M = 11)");
legend("Noisy signal", "Smoothed signal", "Step location", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "moving_average_smoothing.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
