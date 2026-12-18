% MOVING_AVERAGE_DEMO  Demonstrate the causal moving-average filter.
%
% Filters a clean step signal and a noisy step signal with moving-average
% windows of different lengths, plots the original and filtered clean
% signal, plots the noisy signal against smoothed outputs for M = 5, 11
% and 21, and reports the filter coefficients and group delay.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "signal_processing"));

results_dir = fullfile(script_dir, "..", "..", "results", "signal_processing");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

N = 100;
t = (1:N)';

% Clean step signal and noisy version.
clean = zeros(N, 1);
clean(51:end) = 5;
rng(0);
x = clean + 0.5 * randn(N, 1);

M = 11;
[y_clean, ~] = moving_average(clean, M);
[y, info] = moving_average(x, M);
[y_small, info_small] = moving_average(x, 5);
[y_large, info_large] = moving_average(x, 21);

fprintf("=== Moving-Average Filter Demonstration ===\n");
fprintf("Window length M = %d\n", M);
fprintf("Filter coefficients: %s\n", mat2str(info.coefficients));
fprintf("Group delay: %g samples\n", info.delay);
fprintf("Output length: %d (matches input)\n", numel(y));
fprintf("Status: %s\n\n", info.status);

% Plot original clean signal vs filtered signal.
fig1 = figure("name", "Moving average: original vs filtered");
plot(t, clean, "k-", "LineWidth", 1.5);
hold on;
grid on;
plot(t, y_clean, "b-", "LineWidth", 2);
plot([51 51], ylim(), "r--", "LineWidth", 1.2);
xlabel("Sample index");
ylabel("Amplitude");
title(sprintf("Original Step Signal vs Moving-Average Output (M = %d)", M));
legend("Original signal", "Filtered signal", "Step location", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "moving_average_original_filtered.png"), "-dpng");

% Plot noisy signal vs smoothed outputs for different window lengths.
fig2 = figure("name", "Moving average: noisy signal vs smoothed outputs");
plot(t, x, "k-", "LineWidth", 1, "Color", [0.7 0.7 0.7]);
hold on;
grid on;
plot(t, y_small, "g-", "LineWidth", 1.5);
plot(t, y, "b-", "LineWidth", 2);
plot(t, y_large, "m-", "LineWidth", 2);
plot([51 51], ylim(), "r--", "LineWidth", 1.2);
xlabel("Sample index");
ylabel("Amplitude");
title(sprintf("Noisy Signal vs Moving-Average Smoothing (delays: %.1f, %.1f, %.1f samples)", ...
    info_small.delay, info.delay, info_large.delay));
legend("Noisy signal", "M = 5", "M = 11", "M = 21", "Step location", ...
    "Location", "northwest");
hold off;
print(fig2, fullfile(results_dir, "moving_average_smoothing.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
