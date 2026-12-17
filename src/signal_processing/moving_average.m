function [y, info] = moving_average(x, M)
% MOVING_AVERAGE  Smooth a discrete signal with a causal moving-average filter.
%
%   [y, info] = moving_average(x, M)
%
%   Computes the average of the current sample and the preceding M-1
%   samples. At the start of the signal, fewer than M samples exist; the
%   available samples are averaged instead of zero-padding.
%
%   Mathematical formulation (docs/7 - Signal Processing.md, section 2.2):
%     y[n] = (1/M) * sum_{k=0}^{M-1} x[n-k]   when n >= M-1.
%     Startup (partial window) convention:
%       y[0] = x[0]
%       y[1] = (x[0] + x[1])/2
%       ...
%       y[n] = mean(x[0:n]) for 0 <= n < M-1.
%     Group delay for the full window: tau_g = (M-1)/2 samples.
%
%   Inputs:
%     x - finite, non-empty real numeric vector (row or column).
%     M - positive integer window length. M > numel(x) is allowed and
%         results in averaging all samples available so far.
%
%   Outputs:
%     y    - filtered output with the same number of samples and the same
%            orientation as x.
%     info - scalar struct with at least:
%              method        : "moving_average".
%              window_length : M.
%              coefficients  : filter coefficients (1/M)*ones(1, M).
%              delay         : effective group delay (M-1)/2 samples.
%              status        : execution status.
%
%   Validation and failure handling:
%     - Reject empty inputs, non-vector inputs, non-real/non-finite values,
%       and non-positive/non-integer M.
%     - Implement the summation directly; do not rely on Octave's built-in
%       filter()/conv() as the primary computation.
%     - Complexity: O(N*M) for the direct implementation, O(N) storage.
%
%   Reference:
%     docs/7 - Signal Processing.md, sections 2.2, 3-5;
%     docs/PRD.md section 5.
%
%   See also: discrete_fourier_transform, low_pass_filter.
end
