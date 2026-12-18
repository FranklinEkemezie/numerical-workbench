% LOW_PASS_FILTER_DEMO  Demonstrate the first-order backward-Euler low-pass filter.
%
% Filters a signal containing a low-frequency component plus high-frequency
% noise, compares the -3 dB cutoff behaviour, plots the original and
% filtered signals, and reports the filter coefficients alpha, b, a.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "frequency_analysis"));

results_dir = fullfile(script_dir, "..", "..", "results", "frequency_analysis");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

fs = 1000;                  % sampling frequency [Hz]
fc = 50;                    % cutoff frequency [Hz]
N = 500;
t = (0:N-1)' / fs;

% Signal: low-frequency sine plus high-frequency noise.
x = sin(2 * pi * 10 * t) + 0.5 * sin(2 * pi * 400 * t);

[y, info] = low_pass_filter(x, fs, fc);

fprintf("=== Low-Pass Filter Demonstration ===\n");
fprintf("Cutoff fc = %g Hz, sampling fs = %g Hz (Nyquist: %g Hz)\n", fc, fs, fs / 2);
fprintf("Time constant tau = %.6f s\n", info.time_constant);
fprintf("Coefficient alpha = %.6f\n", info.alpha);
fprintf("Filter b = %s\n", mat2str(info.b));
fprintf("Filter a = %s\n", mat2str(info.a));
fprintf("Initial output y0 = %g\n", info.initial_output);
fprintf("Status: %s\n\n", info.status);

% Plot original vs filtered signal.
fig1 = figure("name", "Low-pass filter: signal smoothing");
t_plot = t(1:200);
plot(t_plot, x(1:200), "k-", "LineWidth", 1, "Color", [0.7 0.7 0.7]);
hold on;
grid on;
plot(t_plot, y(1:200), "b-", "LineWidth", 2);
xlabel("Time (s)");
ylabel("Amplitude");
title(sprintf("First-Order Low-Pass Filter (fc = %g Hz)", fc));
legend("Original signal", "Filtered signal", "Location", "northwest");
hold off;
print(fig1, fullfile(results_dir, "low_pass_filter_smoothing.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
