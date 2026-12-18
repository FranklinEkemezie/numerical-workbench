% LOW_PASS_FILTER_DEMO  Demonstrate the first-order backward-Euler low-pass filter.
%
% Filters low-frequency, high-frequency and combined sinusoids at
% fs = 1000 Hz with cutoff fc = 50 Hz. Plots before/after comparisons for
% each case and reports the filter coefficients alpha, b and a.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "frequency_analysis"));

results_dir = fullfile(script_dir, "..", "..", "results", "frequency_analysis");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

fs = 1000;                  % sampling frequency [Hz]
fc = 50;                    % cutoff frequency [Hz]
N = 500;                    % number of samples (0.5 s)
t = (0:N-1)' / fs;
n_show = 1:250;             % 0.25 s display window for low/combined signals
n_show_hi = 1:50;           % 0.05 s display window resolves the 400 Hz tone

% Low-frequency sinusoid (10 Hz, well below cutoff).
f_low = 10;
f_high = 400;
x_low = sin(2 * pi * f_low * t);
[y_low, info_low] = low_pass_filter(x_low, fs, fc);

fprintf("=== Low-Pass Filter Demonstration ===\n");
fprintf("Cutoff fc = %g Hz, sampling fs = %g Hz (Nyquist: %g Hz)\n", fc, fs, fs / 2);
fprintf("Time constant tau = %.6f s\n", info_low.time_constant);
fprintf("Coefficient alpha = %.6f\n", info_low.alpha);
fprintf("Filter b = %s\n", mat2str(info_low.b));
fprintf("Filter a = %s\n", mat2str(info_low.a));
fprintf("Initial output y0 = %g\n", info_low.initial_output);
fprintf("Status: %s\n\n", info_low.status);

% Low-frequency sinusoid before and after filtering.
fig1 = figure("name", "Low-pass filter: low-frequency sinusoid");
plot(t(n_show), x_low(n_show), "k-", "LineWidth", 1, "Color", [0.6 0.6 0.6]);
hold on;
grid on;
plot(t(n_show), y_low(n_show), "b-", "LineWidth", 2);
xlabel("Time (s)");
ylabel("Amplitude");
title(sprintf("Low-Frequency Sinusoid (%g Hz): Before and After Filtering", f_low));
legend("Input signal", "Filtered output", "Location", "northeast");
hold off;
print(fig1, fullfile(results_dir, "low_pass_filter_low_frequency.png"), "-dpng");

% High-frequency sinusoid (400 Hz, well above cutoff).
x_high = 0.5 * sin(2 * pi * f_high * t);
[y_high, ~] = low_pass_filter(x_high, fs, fc);

fig2 = figure("name", "Low-pass filter: high-frequency sinusoid");
plot(t(n_show_hi), x_high(n_show_hi), "k-", "LineWidth", 1, "Color", [0.6 0.6 0.6]);
hold on;
grid on;
plot(t(n_show_hi), y_high(n_show_hi), "b-", "LineWidth", 2);
xlabel("Time (s)");
ylabel("Amplitude");
title(sprintf("High-Frequency Sinusoid (%g Hz): Before and After Filtering", f_high));
legend("Input signal", "Filtered output", "Location", "northeast");
hold off;
print(fig2, fullfile(results_dir, "low_pass_filter_high_frequency.png"), "-dpng");

% Input signal versus filtered output (two-tone input: 10 Hz + 400 Hz).
x_mix = sin(2 * pi * f_low * t) + 0.5 * sin(2 * pi * f_high * t);
[y_mix, ~] = low_pass_filter(x_mix, fs, fc);

fig3 = figure("name", "Low-pass filter: input vs filtered output");
plot(t(n_show), x_mix(n_show), "k-", "LineWidth", 1, "Color", [0.6 0.6 0.6]);
hold on;
grid on;
plot(t(n_show), y_mix(n_show), "b-", "LineWidth", 2);
xlabel("Time (s)");
ylabel("Amplitude");
title(sprintf("Input Signal vs Filtered Output (fc = %g Hz)", fc));
legend(sprintf("Input (%g Hz + %g Hz)", f_low, f_high), "Filtered output", ...
    "Location", "northeast");
hold off;
print(fig3, fullfile(results_dir, "low_pass_filter_input_output.png"), "-dpng");

% Combined-frequency signal before and after filtering (10 Hz + 100 Hz + 400 Hz).
x_combined = sin(2 * pi * f_low * t) + 0.5 * sin(2 * pi * 100 * t) + ...
    0.25 * sin(2 * pi * f_high * t);
[y_combined, ~] = low_pass_filter(x_combined, fs, fc);

fig4 = figure("name", "Low-pass filter: combined-frequency signal");
plot(t(n_show), x_combined(n_show), "k-", "LineWidth", 1, "Color", [0.6 0.6 0.6]);
hold on;
grid on;
plot(t(n_show), y_combined(n_show), "b-", "LineWidth", 2);
xlabel("Time (s)");
ylabel("Amplitude");
title(sprintf("Combined-Frequency Signal: Before and After Filtering (fc = %g Hz)", fc));
legend("Input (10 + 100 + 400 Hz)", "Filtered output", "Location", "northeast");
hold off;
print(fig4, fullfile(results_dir, "low_pass_filter_combined.png"), "-dpng");

% Report RMS change for each case over the display window.
rmsv = @(v) sqrt(mean(v(:).^2));
fprintf("RMS amplitude over first %d samples:\n", numel(n_show));
fprintf("  Low-frequency (%g Hz) : input %.4f, output %.4f\n", ...
    f_low, rmsv(x_low(n_show)), rmsv(y_low(n_show)));
fprintf("  High-frequency (%g Hz): input %.4f, output %.4f (first %d samples)\n", ...
    f_high, rmsv(x_high(n_show_hi)), rmsv(y_high(n_show_hi)), numel(n_show_hi));
fprintf("  Two-tone mix          : input %.4f, output %.4f\n", ...
    rmsv(x_mix(n_show)), rmsv(y_mix(n_show)));
fprintf("  Combined 3-tone       : input %.4f, output %.4f\n", ...
    rmsv(x_combined(n_show)), rmsv(y_combined(n_show)));

fprintf("\nPlots saved to %s\n", results_dir);
