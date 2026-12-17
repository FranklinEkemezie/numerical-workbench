function [X, info] = fast_fourier_transform(x, fs)
% FAST_FOURIER_TRANSFORM  Compute the DFT using the radix-2 Cooley-Tukey FFT.
%
%   [X, info] = fast_fourier_transform(x)
%   [X, info] = fast_fourier_transform(x, fs)
%
%   Implements an efficient radix-2 decimation-in-time/decomposition FFT
%   for power-of-two signal lengths, O(N log2 N) instead of O(N^2).
%
%   Mathematical formulation (docs/8 - Frequency-Domain Analysis and
%   Filtering.md, section 2.1):
%     For N = 2^m and k = 0, ..., N/2 - 1:
%       W_N^k = exp(-j*2*pi*k/N)
%       X[k]       = E[k] + W_N^k * O[k]
%       X[k + N/2] = E[k] - W_N^k * O[k]
%     where E is the DFT of even-indexed samples and O the DFT of
%     odd-indexed samples. Recursive or iterative radix-2 structure is
%     acceptable provided the decomposition is explicit.
%   Frequency axis: f_k = k*fs/N; normalised single-sided amplitude uses
%   A[k] = |X[k]|/N with doubling for positive interior bins (excluding DC
%   and the Nyquist bin when N is even).
%
%   Inputs:
%     x  - finite, non-empty real numeric vector (row or column) whose
%          length N is a power of two (N >= 1).
%     fs - optional sampling frequency in Hz; finite positive real scalar.
%          Default: 1 Hz.
%
%   Outputs:
%     X    - complex N-point FFT coefficients, orientation matching x
%            where practical.
%     info - scalar struct with at least:
%              method               : "fast_fourier_transform" (or
%                                     "radix-2 Cooley-Tukey FFT").
%              samples              : N.
%              sampling_frequency   : fs (Hz).
%              frequencies          : N-by-1 frequency bins k*fs/N.
%              single_sided_frequencies : bins 0..floor(N/2).
%              amplitude_spectrum   : column vector containing the normalised
%                                    single-sided amplitude spectrum for
%                                    real input (length floor(N/2)+1).
%              stages               : log2(N).
%              status               : execution status.
%
%   Validation and failure handling:
%     - Reject empty inputs, non-vector inputs, non-real/non-finite
%       samples, invalid fs, and non-power-of-two lengths N with a clear
%       error explaining the expected condition.
%     - Do NOT use Octave's built-in fft() as the primary computation.
%     - Complexity: O(N log2 N) time and O(N) storage.
%
%   Reference:
%     docs/8 - Frequency-Domain Analysis and Filtering.md, sections 2.1,
%     4.1, 5.1, 6.1, 8; docs/PRD.md section 5.
%
%   See also: discrete_fourier_transform, low_pass_filter.
end
