function [yq, info] = lagrange_interpolation(x, y, xq)
% LAGRANGE_INTERPOLATION  Interpolate data with the Lagrange polynomial.
%
%   [yq, info] = lagrange_interpolation(x, y, xq)
%
%   Constructs the unique polynomial of degree at most N-1 passing through
%   N distinct data points and evaluates it at each query point.
%
%   Mathematical formulation (docs/5 - Interpolation and Approximation.md,
%   section 4.1):
%     P(x) = sum_{i=1}^{N} y_i * L_i(x)
%     L_i(x) = prod_{j~=i} (x - x_j)/(x_i - x_j)
%     Each L_i satisfies L_i(x_j) = delta_ij, so P(x_i) = y_i.
%
%   Inputs:
%     x  - non-empty real numeric vector of independent-variable values.
%          All values must be distinct. The implementation sorts the data
%          in ascending x order (with y reordered consistently); document
%          this choice clearly.
%     y  - real numeric vector of the same length as x.
%     xq - scalar or vector of finite real query points. Supported query
%          points may lie outside the data interval (extrapolation).
%
%   Outputs:
%     yq   - interpolated values at xq, with the same shape/size as xq.
%            Non-finite results must be detected and reported.
%     info - scalar struct with at least:
%              method        : "lagrange_interpolation".
%              data_points   : number of supplied data points N.
%              query_points  : number of query points evaluated.
%              status        : execution status.
%              coefficients  : polynomial coefficients where practical.
%                              The direct Lagrange evaluation need not
%                              expand the polynomial; if coefficients are
%                              returned (e.g. power-basis coefficients in
%                              descending order) document the convention.
%              extrapolated   : logical true if ANY query point lies
%                              outside [min(x), max(x)].
%
%   Validation and failure handling:
%     - x and y must be non-empty real numeric vectors of equal length
%       with at least 2 data points and finite values.
%     - Reject duplicate independent-variable values (x_i == x_j).
%     - xq must contain finite real values.
%     - Detect and report non-finite interpolated results.
%
%   Numerical notes:
%     The interpolating polynomial is unique for distinct x values. High
%     degree interpolation (especially on equally spaced nodes) can be
%     numerically unstable or oscillatory (e.g. Runge phenomenon); this
%     should be demonstrated, not hidden.
%
%   Reference:
%     docs/5 - Interpolation and Approximation.md, sections 3-5;
%     docs/PRD.md section 5.
%
%   See also: cubic_spline.
end
