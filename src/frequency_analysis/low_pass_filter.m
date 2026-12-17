function [y, info] = low_pass_filter(x, fs, fc, y0)
% LOW_PASS_FILTER  First-order digital low-pass filter (backward Euler).
%
%   [y, info] = low_pass_filter(x, fs, fc)
%   [y, info] = low_pass_filter(x, fs, fc, y0)
%
%   Attenuates high-frequency components using a first-order low-pass
%   difference equation obtained from the continuous-time model
%   H(s) = 1/(tau*s + 1) via the backward Euler approximation
%   s ~= (1 - z^-1)/Ts.
%
%   Mathematical formulation (docs/8 - Frequency-Domain Analysis and
%   Filtering.md, section 2.2):
%     Ts    = 1/fs
%     tau   = 1/(2*pi*fc)
%     alpha = Ts/(tau + Ts)
%     H(z)  = alpha / (1 - (1 - alpha)*z^-1)
%     Difference equation:
%       y[n] = alpha*x[n] + (1 - alpha)*y[n-1].
%   The continuous-time cutoff is fc. The actual digital -3 dB frequency
%   differs because of backward Euler discretisation; magnitude and phase
%   responses are obtained by substituting z = exp(j*omega):
%     |H(e^{jw})| = alpha / sqrt(1 + (1-alpha)^2 - 2(1-alpha)*cos(w))
%     angle H    = -atan2((1-alpha)*sin(w), 1 - (1-alpha)*cos(w))
%     f = omega*fs/(2*pi),  magnitude_dB = 20*log10(|H|).
%
%   Inputs:
%     x  - finite, non-empty real numeric vector (row or column).
%     fs - finite positive real sampling frequency in Hz.
%     fc - finite positive real cutoff frequency in Hz; must satisfy
%          the Nyquist condition 0 < fc < fs/2.
%     y0 - optional finite real scalar initial previous output value.
%          Default: y0 = x(1). The first output sample is computed with
%          the same difference equation using the supplied/default y0 as
%          y[-1]; with the default, y(1) equals x(1).
%
%   Outputs:
%     y    - filtered output vector with the same length and orientation
%            as x.
%     info - scalar struct with at least:
%              method      : "low_pass_filter".
%              sampling_frequency : fs.
%              cutoff_frequency  : fc.
%              sampling_period   : Ts = 1/fs.
%              time_constant     : tau = 1/(2*pi*fc).
%              alpha             : filter coefficient.
%              initial_output    : y0 actually used.
%              b, a              : digital filter coefficients
%                                  b = alpha, a = [1, -(1-alpha)]
%                                  such that filter(b, a, x) agrees under
%                                  equivalent initial conditions.
%              status            : execution status.
%
%   Validation and failure handling:
%     - Reject empty inputs, non-vector inputs, non-real/non-finite
%       samples, non-positive/non-finite fs or fc, fc >= fs/2 (Nyquist),
%       and non-finite y0.
%     - Implement the difference equation directly; do not use built-in
%       filter() as the primary computation.
%     - Output must remain finite for valid finite inputs/parameters.
%     - Complexity: O(N) time, O(N) output storage. Causal filter.
%
%   Reference:
%     docs/8 - Frequency-Domain Analysis and Filtering.md, sections 2.2,
%     3, 4.2, 6.2, 8; docs/PRD.md section 5.
%
%   See also: moving_average, fast_fourier_transform.
end
