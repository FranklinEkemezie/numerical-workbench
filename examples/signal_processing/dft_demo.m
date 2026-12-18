% DFT_DEMO  Demonstrate the direct Discrete Fourier Transform.
%
% Computes the DFT of a sum of two sinusoids, compares it against Octave's
% fft() (used only as a reference), plots the single-sided amplitude
% spectrum, and reports the normalised spectrum values.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "signal_processing"));

results_dir = fullfile(script_dir, "..", "..", "results", "signal_processing");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

fs = 1000;                  % sampling frequency [Hz]
N = 64;                     % number of samples
t = (0:N-1)' / fs;
f1 = 50;   f2 = 120;        % signal frequencies [Hz]
x = sin(2 * pi * f1 * t) + 0.5 * sin(2 * pi * f2 * t);

[X, info] = discrete_fourier_transform(x, fs);
X_ref = fft(x);

fprintf("=== Discrete Fourier Transform Demonstration ===\n");
fprintf("Signal: sin(2*pi*50*t) + 0.5*sin(2*pi*120*t), fs = %g Hz, N = %d\n", fs, N);
fprintf("Max |DFT - fft| : %.3e\n", norm(X - X_ref));
fprintf("Samples: %d\n", info.samples);
fprintf("Sampling frequency: %g Hz\n", info.sampling_frequency);
fprintf("Single-sided spectrum length: %d\n", numel(info.amplitude_spectrum));
fprintf("Status: %s\n\n", info.status);

% Plot the single-sided amplitude spectrum.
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
fprintf("Largest spectral peak: %.3f at %.1f Hz\n", peak1, f_single(idx1));

fprintf("Plots saved to %s\n", results_dir);
