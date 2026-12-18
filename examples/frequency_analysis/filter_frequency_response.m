% FILTER_FREQUENCY_RESPONSE  Plot the low-pass filter magnitude and phase responses.
%
% Evaluates H(z) = alpha / (1 - (1 - alpha) z^-1), z = exp(j*w), for the
% backward-Euler first-order low-pass filter (docs/8 section 2.2) on a
% linear frequency grid up to Nyquist. Plots magnitude in dB, phase in
% degrees, and compares magnitude responses for several cutoff frequencies.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "frequency_analysis"));

results_dir = fullfile(script_dir, "..", "..", "results", "frequency_analysis");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

fs = 1000;                  % sampling frequency [Hz]
fc = 50;                    % nominal cutoff frequency [Hz]
freqs = linspace(0, fs / 2, 1001);   % frequency grid [Hz]
w = 2 * pi * freqs / fs;              % normalised angular frequency [rad/sample]
z_inv = exp(-1j * w);

[~, info] = low_pass_filter(ones(8, 1), fs, fc);
H = info.b(1) ./ (info.a(1) + info.a(2) * z_inv);
mag_dB = 20 * log10(abs(H));
phase_deg = angle(H) * 180 / pi;

fprintf("=== Low-Pass Filter Frequency Response ===\n");
fprintf("fs = %g Hz, fc = %g Hz, alpha = %.6f\n", fs, fc, info.alpha);
fprintf("|H| at DC: %.2f dB (expected 0 dB)\n", mag_dB(1));
fprintf("|H| at Nyquist: %.2f dB\n\n", mag_dB(end));

% Magnitude response in decibels.
fig1 = figure("name", "Low-pass filter: magnitude response (dB)");
plot(freqs, mag_dB, "b-", "LineWidth", 2);
hold on;
grid on;
plot([0 fs / 2], [-3 -3], "r--", "LineWidth", 1.2);
plot([fc fc], ylim(), "k:", "LineWidth", 1.2);
xlabel("Frequency (Hz)");
ylabel("Magnitude (dB)");
title(sprintf("Magnitude Frequency Response (fs = %g Hz, fc = %g Hz)", fs, fc));
legend("|H(e^{j\\omega})| (dB)", "-3 dB level", "Nominal cutoff fc", ...
    "Location", "southwest");
hold off;
print(fig1, fullfile(results_dir, "low_pass_filter_magnitude_db.png"), "-dpng");

% Phase response.
fig2 = figure("name", "Low-pass filter: phase response");
plot(freqs, phase_deg, "r-", "LineWidth", 2);
grid on;
xlabel("Frequency (Hz)");
ylabel("Phase (degrees)");
title(sprintf("Phase Frequency Response (fs = %g Hz, fc = %g Hz)", fs, fc));
print(fig2, fullfile(results_dir, "low_pass_filter_phase.png"), "-dpng");

% Comparison of magnitude responses for different cutoff frequencies.
fcs = [20 50 100 200];
fig3 = figure("name", "Low-pass filter: cutoff comparison");
hold on;
grid on;
line_handles = zeros(1, numel(fcs));
labels = cell(1, numel(fcs));
for k = 1:numel(fcs)
    [~, info_k] = low_pass_filter(ones(8, 1), fs, fcs(k));
    H_k = info_k.b(1) ./ (info_k.a(1) + info_k.a(2) * z_inv);
    line_handles(k) = plot(freqs, 20 * log10(abs(H_k)), "-", "LineWidth", 1.5);
    labels{k} = sprintf("fc = %g Hz", fcs(k));
end
h_ref = plot([0 fs / 2], [-3 -3], "k--", "LineWidth", 1.2);
xlabel("Frequency (Hz)");
ylabel("Magnitude (dB)");
title("Magnitude Response Comparison for Different Cutoff Frequencies");
legend([line_handles, h_ref], [labels, {"-3 dB"}], "Location", "southwest");
hold off;
print(fig3, fullfile(results_dir, "low_pass_filter_cutoff_comparison.png"), "-dpng");

fprintf("Plots saved to %s\n", results_dir);
