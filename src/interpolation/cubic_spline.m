function [yq, info] = cubic_spline(x, y, xq, boundary)
% CUBIC_SPLINE  Interpolate data with a piecewise cubic spline.
%
%   [yq, info] = cubic_spline(x, y, xq)
%   [yq, info] = cubic_spline(x, y, xq, boundary)
%
%   Constructs a C^2-continuous piecewise cubic polynomial through all
%   supplied data points using natural or clamped boundary conditions.
%
%   Mathematical formulation (docs/5 - Interpolation and Approximation.md,
%   section 4.2):
%     For interval [x_i, x_{i+1}] with h_i = x_{i+1} - x_i:
%       S_i(x) = a_i + b_i*(x - x_i) + c_i*(x - x_i)^2
%                    + d_i*(x - x_i)^3
%     Interpolation: S_i(x_i) = y_i, S_i(x_{i+1}) = y_{i+1}.
%     At interior knots: S, S' and S'' are continuous.
%
%   Boundary conditions:
%     "natural" - S''(x_0) = S''(x_N) = 0 (default when boundary omitted).
%     Clamped   - boundary struct with fields:
%                   type        : "clamped"
%                   left_slope  : m0 = S'(x_0)
%                   right_slope : mN = S'(x_N)
%
%   Inputs:
%     x        - real numeric vector of independent-variable values
%                (at least 2 points); implementation sorts ascending with
%                y reordered consistently.
%     y        - real numeric vector of the same length as x.
%     xq       - scalar or vector of finite real query points.
%     boundary - optional; either the string "natural" or a scalar struct
%                describing a clamped boundary condition as above.
%
%   Outputs:
%     yq   - interpolated values at xq, with the same shape/size as xq.
%     info - scalar struct with at least:
%              method        : "cubic_spline".
%              data_points   : number of supplied data points.
%              query_points  : number of query points evaluated.
%              status        : execution status.
%              coefficients  : (N-1)-by-4 matrix [a_i, b_i, c_i, d_i] for
%                              the local representation above (one row
%                              per interval).
%              boundary      : boundary condition used ("natural" or
%                              "clamped" / user struct).
%              extrapolated   : logical true if ANY query point lies
%                              outside [min(x), max(x)].
%              knot_second_derivatives : second derivative values at knots.
%              interval_widths : h_i values for each interval.
%              segments        : number of spline segments (N-1).
%
%   Validation and failure handling:
%     - x and y must be non-empty real numeric vectors of equal length
%       with at least 2 data points and finite values.
%     - Reject duplicate x values; no built-in spline function may be used
%       as the primary implementation.
%     - xq must contain finite real values.
%     - Validate boundary: unknown string/type, missing slopes or
%       non-finite slopes must be rejected with a clear error.
%     - Detect non-finite results.
%
%   Notes:
%     A clamped spline reproduces a cubic polynomial exactly when its exact
%     endpoint slopes are supplied. A natural spline does not generally
%     reproduce an arbitrary cubic because its endpoint second derivatives
%     are forced to zero. Extrapolated query points use the first/last
%     segment and must be flagged in info.extrapolated.
%
%   Reference:
%     docs/5 - Interpolation and Approximation.md, sections 3-5;
%     docs/PRD.md section 5.
%
%   See also: lagrange_interpolation.
end
