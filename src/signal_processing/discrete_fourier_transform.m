function [X, info] = discrete_fourier_transform(x, fs)
% DISCRETE_FOURIER_TRANSFORM  Compute the DFT of a discrete-time signal.
%
%   [X, info] = discrete_fourier_transform(x)
%   [X, info] = discrete_fourier_transform(x, fs)
%
%   Computes the N-point Discrete Fourier Transform directly from its
%   definition (O(N^2)); no power-of-two length restriction applies.
%
%   Mathematical formulation (docs/7 - Signal Processing.md, section 2.1):
%     X[k] = sum_{n=0}^{N-1} x[n] * exp(-j*2*pi*k*n/N),
%            k = 0, 1, ..., N-1.
%   Frequency axis for sampling frequency fs:
%     f_k = k*fs/N,  k = 0, 1, ..., N-1.
%   Normalised amplitude: A[k] = |X[k]|/N. For a single-sided spectrum of
%   a real signal, use bins 0..floor(N/2) and double the positive-frequency
%   interior bins (excluding DC and, when N is even, the Nyquist bin).
%
%   Inputs:
%     x  - finite, non-empty real numeric vector (row or column).
%     fs - optional sampling frequency in Hz; finite positive real scalar.
%          Default: 1 Hz.
%
%   Outputs:
%     X    - complex N-point DFT coefficients. The orientation (row/column)
%            of the output matches the orientation of x where practical.
%     info - scalar struct with at least:
%              method               : "discrete_fourier_transform".
%              samples              : N.
%              sampling_frequency   : fs (Hz).
%              frequencies          : N-by-1 frequency bin values k*fs/N.
%              single_sided_frequencies : frequencies for bins
%                                      0..floor(N/2), as a column vector.
%              amplitude_spectrum   : column vector containing the normalised
%                                    single-sided amplitude spectrum for the
%                                    real input signal (length
%                                    floor(N/2)+1).
%              status               : execution status.
%
%   Validation and failure handling:
%     - Reject empty inputs, non-vector inputs (matrices), non-real or
%       non-finite sample values, and invalid/non-finite/non-positive fs.
%     - Do NOT use Octave's built-in fft() as the primary computation;
%       fft() may only be used in tests/examples as a reference.
%     - Complexity: O(N^2) time and O(N) output storage.
%
%   Reference:
%     docs/7 - Signal Processing.md, sections 2.1, 3-5;
%     docs/PRD.md section 5.
%
%   See also: fast_fourier_transform, moving_average.
end
