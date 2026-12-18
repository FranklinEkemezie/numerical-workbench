% FFT_DEMO  Demonstrate the radix-2 Cooley-Tukey FFT.
%
% Computes the FFT of a single sinusoid and of a two-tone sinusoid, checks
% both against Octave's fft() (used only as a reference), plots the
% single-sided amplitude spectra, and compares direct DFT versus FFT
% execution time across power-of-two lengths.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(script_dir, "..", "..", "src", "frequency_analysis"));
addpath(fullfile(script_dir, "..", "..", "src", "signal_processing"));

results_dir = fullfile(script_dir, "..", "..", "results", "frequency_analysis");
if ~exist(results_dir, "dir")
    mkdir(results_dir);
end

fs = 1000;                  % sampling frequency [Hz]
N = 64;                     % power-of-two number of samples
t = (0:N-1)' / fs;
f1 = 62.5;  f2 = 125;       % bin-centred signal frequencies [Hz]

fprintf("=== Radix-2 FFT Demonstration ===\n");

% Single-frequency sinusoidal signal.
x_single = sin(2 * pi * f1 * t);
[X_single, info_single] = fast_fourier_transform(x_single, fs);
fprintf("Single-tone signal: sin(2*pi*%g*t), fs = %g Hz, N = %d\n", f1, fs, N);
fprintf("Max |FFT - fft| (single tone): %.3e\n", norm(X_single - fft(x_single)));
fprintf("Radix-2 stages: %d (log2(%d))\n", info_single.stages, N);
fprintf("Single-sided spectrum length: %d\n", numel(info_single.amplitude_spectrum));
fprintf("Status: %s\n\n", info_single.status);

fig1 = figure("name", "FFT: single-frequency sinusoid spectrum");
f_single = info_single.single_sided_frequencies;
A_single = info_single.amplitude_spectrum;
plot(f_single, A_single, "r.-", "MarkerSize", 8, "LineWidth", 1.5);
grid on;
xlabel("Frequency (Hz)");
ylabel("|X[k]| / N (single-sided)");
title(sprintf("Single-Sided Amplitude Spectrum of sin(2*pi*%g*t)", f1));
print(fig1, fullfile(results_dir, "fft_single_tone_spectrum.png"), "-dpng");

[peak_single, idx_single] = max(A_single);
fprintf("Single-tone peak: %.3f at %.1f Hz (expected %g Hz)\n", ...
    peak_single, f_single(idx_single), f1);

% Multi-frequency signal.
x = sin(2 * pi * f1 * t) + 0.5 * sin(2 * pi * f2 * t);
[X, info] = fast_fourier_transform(x, fs);
X_ref = fft(x);

fprintf("\nTwo-tone signal: sin(2*pi*%g*t) + 0.5*sin(2*pi*%g*t)\n", f1, f2);
fprintf("Max |FFT - fft| : %.3e\n", norm(X - X_ref));
fprintf("Samples: %d\n", info.samples);
fprintf("Radix-2 stages: %d (log2(%d))\n", info.stages, N);
fprintf("Status: %s\n\n", info.status);

fig2 = figure("name", "FFT: multi-frequency spectrum");
f_multi = info.single_sided_frequencies;
A = info.amplitude_spectrum;
plot(f_multi, A, "b.-", "MarkerSize", 6, "LineWidth", 1.5);
grid on;
xlabel("Frequency (Hz)");
ylabel("|X[k]| / N (single-sided)");
title("Single-Sided Amplitude Spectrum (radix-2 FFT)");
hold off;
print(fig2, fullfile(results_dir, "fft_spectrum.png"), "-dpng");

[peak_multi, idx_multi] = max(A);
fprintf("Largest spectral peak in two-tone signal: %.3f at %.1f Hz\n", ...
    peak_multi, f_multi(idx_multi));

% DFT versus FFT execution-time comparison over power-of-two lengths.
Ns = [16 32 64 128 256];
reps = 5;
t_dft = zeros(size(Ns));
t_fft = zeros(size(Ns));

% Warm-up call so first-call parsing does not distort the timings.
[~, ~] = discrete_fourier_transform(x, fs);
[~, ~] = fast_fourier_transform(x, fs);

for k = 1:numel(Ns)
    Nk = Ns(k);
    tk = (0:Nk-1)' / fs;
    xk = sin(2 * pi * f1 * tk) + 0.5 * sin(2 * pi * f2 * tk);

    t0 = tic();
    for r = 1:reps
        [~, ~] = discrete_fourier_transform(xk, fs);
    end
    t_dft(k) = toc(t0) / reps;

    t0 = tic();
    for r = 1:reps
        [~, ~] = fast_fourier_transform(xk, fs);
    end
    t_fft(k) = toc(t0) / reps;
end

fprintf("\nDFT vs FFT execution time (mean of %d calls per length):\n", reps);
fprintf("%8s %14s %14s %10s\n", "N", "DFT (s)", "FFT (s)", "DFT/FFT");
for k = 1:numel(Ns)
    fprintf("%8d %14.6e %14.6e %10.2f\n", Ns(k), t_dft(k), t_fft(k), ...
        t_dft(k) / max(t_fft(k), eps));
end

fig3 = figure("name", "DFT vs FFT execution time");
loglog(Ns, max(t_dft, eps), "ro-", "LineWidth", 1.5, "MarkerSize", 8);
hold on;
grid on;
loglog(Ns, max(t_fft, eps), "bs-", "LineWidth", 1.5, "MarkerSize", 8);
xlabel("Transform length N");
ylabel("Mean execution time (s)");
title("DFT vs Radix-2 FFT Execution Time");
legend("Direct DFT", "Radix-2 FFT", "Location", "northwest");
hold off;
print(fig3, fullfile(results_dir, "dft_vs_fft_timing.png"), "-dpng");

fprintf("\nPlots saved to %s\n", results_dir);
