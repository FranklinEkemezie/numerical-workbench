% DFT_DEMO  Demonstrate the direct Discrete Fourier Transform.
%
% Computes the DFT of a sum of two sinusoids, compares it against Octave's
% fft() (used only as a reference), plots the time-domain sampled signal,
% the single-sided amplitude spectrum of a single sinusoid, and the
% single-sided spectrum of the two-tone signal, and reports peak details.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "signal_processing"));

results_dir = fullfile(script_dir, "..", "..", "results", "signal_processing");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

fs = 1000;                  % sampling frequency [Hz]
N = 64;                     % number of samples
t = (0:N-1)' / fs;
f1 = 62.5;  f2 = 125;       % bin-centred signal frequencies [Hz]

% Multi-frequency signal: DFT, reference check, and spectrum plot.
x = sin(2 * pi * f1 * t) + 0.5 * sin(2 * pi * f2 * t);

[X, info] = discrete_fourier_transform(x, fs);
X_ref = fft(x);

fprintf("=== Discrete Fourier Transform Demonstration ===\n");
fprintf("Signal: sin(2*pi*%g*t) + 0.5*sin(2*pi*%g*t), fs = %g Hz, N = %d\n", ...
    f1, f2, fs, N);
fprintf("Max |DFT - fft| : %.3e\n", norm(X - X_ref));
fprintf("Samples: %d\n", info.samples);
fprintf("Sampling frequency: %g Hz\n", info.sampling_frequency);
fprintf("Single-sided spectrum length: %d\n", numel(info.amplitude_spectrum));
fprintf("Status: %s\n\n", info.status);

% Plot the time-domain representation of the sampled signal.
fig_time = figure("name", "DFT: time-domain sampled signal");
plot(t, x, "b.-", "MarkerSize", 8, "LineWidth", 1.2);
grid on;
xlabel("Time (s)");
ylabel("Amplitude x[n]");
title("Time-Domain Representation of the Sampled Signal");
print(fig_time, fullfile(results_dir, "dft_time_domain.png"), "-dpng");

% Plot the single-sided amplitude spectrum of the two-tone signal.
fig1 = figure("name", "DFT: single-sided amplitude spectrum");
f_single = info.single_sided_frequencies;
A = info.amplitude_spectrum;
plot(f_single, A, "b.-", "MarkerSize", 6, "LineWidth", 1.5);
grid on;
xlabel("Frequency (Hz)");
ylabel("|X[k]| / N (single-sided)");
title("Single-Sided Amplitude Spectrum (DFT)");
hold off;
print(fig1, fullfile(results_dir, "dft_spectrum.png"), "-dpng");

% Report the two expected peaks.
[peak1, idx1] = max(A);
fprintf("Largest spectral peak in two-tone signal: %.3f at %.1f Hz\n", ...
    peak1, f_single(idx1));

% Single-frequency sinusoidal signal: DFT and spectrum plot.
x_tone = sin(2 * pi * f1 * t);
[X_tone, info_tone] = discrete_fourier_transform(x_tone, fs);
f_tone = info_tone.single_sided_frequencies;
A_tone = info_tone.amplitude_spectrum;

fig2 = figure("name", "DFT: single-frequency sinusoid spectrum");
plot(f_tone, A_tone, "r.-", "MarkerSize", 8, "LineWidth", 1.5);
grid on;
xlabel("Frequency (Hz)");
ylabel("|X[k]| / N (single-sided)");
title(sprintf("Single-Sided Amplitude Spectrum of sin(2*pi*%g*t)", f1));
print(fig2, fullfile(results_dir, "dft_single_tone_spectrum.png"), "-dpng");

[peak_tone, idx_tone] = max(A_tone);
fprintf("Single-tone peak: %.3f at %.1f Hz (expected %g Hz)\n", ...
    peak_tone, f_tone(idx_tone), f1);
fprintf("Max |DFT(tone) - fft(tone)| : %.3e\n", norm(X_tone - fft(x_tone)));

fprintf("Plots saved to %s\n", results_dir);
