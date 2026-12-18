function results = test_cubic_spline()
% TEST_CUBIC_SPLINE  Spec tests for docs/5 - Interpolation and Approximation.md, Section 4.2.
%
% Interface under test:
%   [yq, info] = cubic_spline(x, y, xq, boundary)
% info fields: method, data_points, query_points, status, coefficients,
%              boundary, extrapolated, knot_second_derivatives,
%              interval_widths, segments

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Interpolation / Cubic Spline (TRD Section 4.2)");

    base_hint = ["Implement [yq, info] = cubic_spline(x, y, xq, boundary) in " ...
        "src/interpolation/cubic_spline.m per docs/5 - Interpolation and " ...
        "Approximation.md sections 3 and 4.2. Validate finite real vectors " ...
        "(>= 2 points, equal lengths, distinct x) and boundary (default " ...
        "'natural'; clamped struct with left_slope and right_slope); sort x " ...
        "ascending with y reordered; build the tridiagonal system for knot " ...
        "second derivatives, solve it, form local coefficients [a b c d] " ...
        "with S_i(x)=a+b(x-x_i)+c(x-x_i)^2+d(x-x_i)^3, preserve xq shape, " ...
        "and report all documented info fields."];

    tf_run_test("two data points produce one natural linear segment", base_hint, @case_two_points);
    tf_run_test("linear data", base_hint, @case_linear);
    tf_run_test("quadratic data with clamped slopes", base_hint, @case_quadratic_clamped);
    tf_run_test("cubic data with exact endpoint slopes (clamped)", base_hint, @case_cubic_clamped);
    tf_run_test("natural spline endpoint second derivatives", base_hint, @case_natural_boundary);
    tf_run_test("uneven spacing, knot reproduction and C2 continuity", base_hint, @case_continuity_uneven);
    tf_run_test("query points at knots and between knots", base_hint, @case_query_shapes);
    tf_run_test("extrapolation is flagged", base_hint, @case_extrapolation);
    tf_run_test("omitted boundary defaults to natural", base_hint, @case_default_boundary);
    tf_run_test("unsorted data is sorted consistently", base_hint, @case_unsorted);
    tf_run_test("output structure and history fields", base_hint, @case_info_structure);
    tf_run_test("invalid boundary conditions", base_hint, @case_invalid_boundary);
    tf_run_test("invalid data vectors", base_hint, @case_invalid_data);
    tf_run_test("invalid query points", base_hint, @case_invalid_xq);
    tf_run_test("non-finite interpolation results are handled", base_hint, @case_nonfinite_result);

    results = tf_summary("Interpolation / Cubic Spline");
end

function boundary = clamped(m0, mN)
    boundary = struct("type", "clamped", "left_slope", m0, "right_slope", mN);
end

function case_two_points()
    x = [0 2];
    y = [1 5];
    xq = linspace(0, 2, 9);
    [yq, info] = cubic_spline(x, y, xq, "natural");

    tf_close(yq, 1 + 2 * xq, 1e-10, "two-point natural spline is linear");
    tf_check(isequal(size(info.coefficients), [1 4]), "one segment has one row of four coefficients", ...
        sprintf("Expected 1-by-4 coefficients; got %s.", mat2str(size(info.coefficients))));
    tf_check(info.segments == 1, "segments == 1", ...
        sprintf("Expected info.segments == 1; got %s.", tf_repr(info.segments)));
    if isequal(size(info.coefficients), [1 4])
        tf_close(info.coefficients(1, :), [1 2 0 0], 1e-9, "local coefficients [a b c d] for linear segment");
    end
end

function case_linear()
    x = [0 1 2 3 4];
    y = 2 * x + 3;
    xq = linspace(0, 4, 17);
    [yq_nat, ~] = cubic_spline(x, y, xq, "natural");
    [yq_cl, ~] = cubic_spline(x, y, xq, clamped(2, 2));

    tf_close(yq_nat, 2 * xq + 3, 1e-10, "natural spline reproduces linear data");
    tf_close(yq_cl, 2 * xq + 3, 1e-10, "clamped spline with exact slopes reproduces linear data");
end

function case_quadratic_clamped()
    x = [-1 0 1 2];
    y = x.^2 - 2 * x + 1;
    dy = @(x) 2 * x - 2;
    xq = linspace(-1, 2, 13);
    [yq, info] = cubic_spline(x, y, xq, clamped(dy(-1), dy(2)));

    expected = xq.^2 - 2 * xq + 1;
    tf_close(yq, expected, 1e-8, "clamped spline with exact endpoint slopes reproduces quadratic");
    tf_check(info.extrapolated == false, "quadratic query range not extrapolated", ...
        sprintf("All queries lie in [-1, 2]; got extrapolated=%s.", tf_repr(info.extrapolated)));
end

function case_cubic_clamped()
    x = [-1 0 0.5 1.2 2];
    y = x.^3 - 2 * x.^2 + x + 1;
    dy = @(x) 3 * x.^2 - 4 * x + 1;
    m0 = dy(x(1));
    mN = dy(x(end));
    xq = linspace(-1, 2, 25);
    [yq, info] = cubic_spline(x, y, xq, clamped(m0, mN));

    expected = xq.^3 - 2 * xq.^2 + xq + 1;
    tf_close(yq, expected, 1e-8, "clamped spline reproduces cubic with exact slopes");

    % Local coefficients on the first interval should match the monomials of
    % the cubic represented around x_i = -1:
    % S(x) = y_i + y'(x_i)(x-x_i) + (y''(x_i)/2)(x-x_i)^2 + (x-x_i)^3.
    i = 1;
    xi = x(i);
    expected_coeffs = [y(i), dy(xi), 3 * xi - 2, 1];
    if isequal(size(info.coefficients), [numel(x) - 1, 4])
        tf_close(info.coefficients(i, :), expected_coeffs, 1e-8, ...
            "first interval coefficients follow local [a b c d] ordering");
    else
        tf_check(false, "coefficient matrix shape", ...
            sprintf("Expected coefficients size [%d 4]; got %s.", numel(x) - 1, mat2str(size(info.coefficients))));
    end
    tf_check(strcmpi(tf_string(info.boundary), "clamped"), "info.boundary identifies clamped condition", ...
        sprintf("Expected info.boundary to indicate clamped; got %s.", tf_repr(info.boundary)));
end

function case_natural_boundary()
    x = [0 0.5 1.4 2.2 3.0];
    y = [0 0.48 0.91 0.35 -0.76];
    [yq, info] = cubic_spline(x, y, x, "natural");

    tf_close(yq, y, 1e-9, "natural spline reproduces data at knots");
    tf_check(numel(info.knot_second_derivatives) == numel(x), "one second derivative per knot", ...
        sprintf("Expected %d knot second derivatives; got %d.", numel(x), numel(info.knot_second_derivatives)));
    if numel(info.knot_second_derivatives) == numel(x)
        tf_close(info.knot_second_derivatives(1), 0, 1e-9, "natural left endpoint S''(x_0) == 0");
        tf_close(info.knot_second_derivatives(end), 0, 1e-9, "natural right endpoint S''(x_N) == 0");
    end
    tf_check(strcmpi(tf_string(info.boundary), "natural"), "info.boundary identifies natural condition", ...
        sprintf("Expected info.boundary to indicate natural; got %s.", tf_repr(info.boundary)));
end

function case_continuity_uneven()
    x = [0 0.4 1.1 2.0 3.3 4.1];
    y = [0 0.9 1.4 2.6 2.1 0.3];
    [yq_knots, info] = cubic_spline(x, y, x, "natural");
    tf_close(yq_knots, y, 1e-8, "spline interpolates every knot on uneven grid");

    N = numel(x);
    n_seg = N - 1;
    tf_check(isequal(size(info.coefficients), [n_seg 4]), "coefficient matrix shape", ...
        sprintf("Expected [%d 4]; got %s.", n_seg, mat2str(size(info.coefficients))));
    tf_check(numel(info.interval_widths) == n_seg, "one interval width per segment", ...
        sprintf("Expected %d widths; got %d.", n_seg, numel(info.interval_widths)));
    if numel(info.interval_widths) == n_seg
        tf_close(info.interval_widths(:)', diff(x), 1e-12, "interval widths equal diff(x)");
    end
    if ~isequal(size(info.coefficients), [n_seg 4])
        return;
    end

    C = info.coefficients;
    for i = 1:n_seg
        h = x(i + 1) - x(i);
        a = C(i, 1); b = C(i, 2); c = C(i, 3); d = C(i, 4);
        S_left = a;
        S_right = a + b * h + c * h^2 + d * h^3;
        tf_close(S_left, y(i), 1e-7, sprintf("segment %d matches left knot", i));
        tf_close(S_right, y(i + 1), 1e-7, sprintf("segment %d matches right knot", i));

        if i < n_seg
            next = C(i + 1, :);
            S1_right = b + 2 * c * h + 3 * d * h^2;
            S2_right = 2 * c + 6 * d * h;
            tf_close(S1_right, next(2), 1e-6, sprintf("S' continuous at knot %d", i));
            tf_close(S2_right, 2 * next(3), 1e-6, sprintf("S'' continuous at knot %d", i));
        end
    end
end

function case_query_shapes()
    x = [0 1 2 3];
    y = sin(x);
    xq_row = [0 0.5 1 1.75 2 3];
    xq_col = xq_row(:);

    [yq_knots, ~] = cubic_spline(x, y, x, "natural");
    tf_close(yq_knots, y, 1e-9, "query points exactly at knots reproduce data");

    [yq_row, i_row] = cubic_spline(x, y, xq_row, "natural");
    tf_check(isequal(size(yq_row), size(xq_row)), "row query gives row output", ...
        sprintf("Expected %s; got %s.", mat2str(size(xq_row)), mat2str(size(yq_row))));
    tf_check(i_row.query_points == numel(xq_row), "query_points counts row elements", ...
        sprintf("Expected %d; got %s.", numel(xq_row), tf_repr(i_row.query_points)));

    [yq_col, i_col] = cubic_spline(x, y, xq_col, "natural");
    tf_check(isequal(size(yq_col), size(xq_col)), "column query gives column output", ...
        sprintf("Expected %s; got %s.", mat2str(size(xq_col)), mat2str(size(yq_col))));
    tf_close(yq_row(:), yq_col, 1e-12, "row and column queries give the same values");
    tf_check(i_col.query_points == numel(xq_col), "query_points counts column elements", ...
        sprintf("Expected %d; got %s.", numel(xq_col), tf_repr(i_col.query_points)));

    [yq_scalar, i_scalar] = cubic_spline(x, y, 1.5, "natural");
    tf_check(isscalar(yq_scalar), "scalar query gives scalar output", ...
        sprintf("Expected scalar; got size %s.", mat2str(size(yq_scalar))));
    tf_check(i_scalar.query_points == 1, "query_points is 1 for scalar query", ...
        sprintf("Expected 1; got %s.", tf_repr(i_scalar.query_points)));
end

function case_extrapolation()
    x = [0 1 2];
    y = [0 1 0];
    [yq_in, info_in] = cubic_spline(x, y, [0 0.5 1 1.5 2], "natural");
    [yq_out, info_out] = cubic_spline(x, y, [-0.5 0.5 2.5], "natural");

    tf_check(info_in.extrapolated == false, "inside queries are not flagged", ...
        sprintf("All queries in [0, 2]; got extrapolated=%s.", tf_repr(info_in.extrapolated)));
    tf_check(info_out.extrapolated == true, "outside queries are flagged", ...
        sprintf("Queries include -0.5 and 2.5 outside [0, 2]; got extrapolated=%s.", tf_repr(info_out.extrapolated)));
    tf_check(all(isfinite(yq_out)), "extrapolated values are finite", ...
        sprintf("Expected finite extrapolated values; got %s.", mat2str(yq_out)));
    tf_check(all(isfinite(yq_in)), "interpolated values are finite", ...
        "Expected finite interpolated values.");
end

function case_default_boundary()
    x = [0 0.7 1.9 3.2];
    y = [1 -0.5 1.2 0.4];
    xq = linspace(0, 3.2, 15);
    [y1, i1] = cubic_spline(x, y, xq);
    [y2, i2] = cubic_spline(x, y, xq, "natural");

    tf_close(y1, y2, 1e-12, "omitted boundary matches explicit natural boundary");
    tf_close(i1.coefficients, i2.coefficients, 1e-12, "coefficients match explicit natural boundary");
    tf_check(i1.extrapolated == false && i2.extrapolated == false, "extrapolation flags agree", ...
        "Both calls use the same interior query grid.");
end

function case_unsorted()
    x = [3 0 2 1];
    y = [7 1 5 3];   % y = 2x + 1 matched to unsorted x
    xq = [0.25 1.25 2.75];
    [yq, info] = cubic_spline(x, y, xq, "natural");

    tf_close(yq, 2 * xq + 1, 1e-10, "unsorted x is sorted with y reordered");
    tf_check(info.extrapolated == false, "sorted interval contains queries", ...
        sprintf("Expected queries inside sorted range [0, 3]; got extrapolated=%s.", tf_repr(info.extrapolated)));
end

function case_info_structure()
    x = [0 0.8 1.7 2.5 3.6];
    y = [0.1 0.7 -0.2 0.9 0.3];
    xq = [0.2 1.0 1.5 2.2];
    [~, info] = cubic_spline(x, y, xq, "natural");

    tf_struct_fields(info, {"method", "data_points", "query_points", "status", "coefficients", ...
        "boundary", "extrapolated", "knot_second_derivatives", "interval_widths", "segments"}, "info");
    tf_check(strcmp(info.method, "cubic_spline"), "method name", ...
        sprintf("Expected info.method == 'cubic_spline'; got %s.", tf_repr(info.method)));
    tf_check(info.data_points == numel(x), "data_points value", ...
        sprintf("Expected %d; got %s.", numel(x), tf_repr(info.data_points)));
    tf_check(info.query_points == numel(xq), "query_points value", ...
        sprintf("Expected %d; got %s.", numel(xq), tf_repr(info.query_points)));
    tf_check(info.segments == numel(x) - 1, "segments value", ...
        sprintf("Expected %d; got %s.", numel(x) - 1, tf_repr(info.segments)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));
    tf_check(islogical(info.extrapolated), "extrapolated is logical", ...
        sprintf("Expected logical extrapolated flag; got %s.", tf_repr(info.extrapolated)));
end

function case_invalid_boundary()
    x = [0 1 2];
    y = [0 1 4];
    xq = 1.5;
    tf_error(@() cubic_spline(x, y, xq, "unknown"), "boundary|natural|clamped|condition|type", "unknown boundary string rejected");
    tf_error(@() cubic_spline(x, y, xq, struct("type", "other")), "boundary|natural|clamped|condition|type", "unknown boundary type rejected");
    tf_error(@() cubic_spline(x, y, xq, struct("type", "clamped")), "left_slope|right_slope|slope|field", "clamped boundary missing slopes rejected");
    tf_error(@() cubic_spline(x, y, xq, struct("type", "clamped", "left_slope", 0)), ...
        "right_slope|slope|field", "clamped boundary missing right slope rejected");
    tf_error(@() cubic_spline(x, y, xq, struct("type", "clamped", "left_slope", NaN, "right_slope", 1)), ...
        "slope|finite|real", "NaN clamped slope rejected");
    tf_error(@() cubic_spline(x, y, xq, struct("type", "clamped", "left_slope", 0, "right_slope", Inf)), ...
        "slope|finite|real", "Inf clamped slope rejected");
    tf_error(@() cubic_spline(x, y, xq, 3), "boundary|natural|clamped|struct|string", "numeric boundary rejected");
end

function case_invalid_data()
    tf_error(@() cubic_spline([], [], 1), "empty|vector|data", "empty x and y rejected");
    tf_error(@() cubic_spline([0 1], [1 2 3], 0.5), "same|length|equal|elements|match", "mismatched x/y lengths rejected");
    tf_error(@() cubic_spline(2, 4, 2), "two|2|at least|points|data", "single data point rejected");
    tf_error(@() cubic_spline([0 1 1 2], [0 1 1 2], 0.5), "distinct|duplicate|unique|repeated", "duplicate x rejected");
    tf_error(@() cubic_spline([0 NaN], [1 2], 0.5), "finite|real", "NaN in x rejected");
    tf_error(@() cubic_spline([0 1], [1 Inf], 0.5), "finite|real", "Inf in y rejected");
    tf_error(@() cubic_spline([0 1; 2 3], [0 1; 2 3], 0.5), "vector|matrix|2|two|length|elements", "matrix data rejected");
    tf_error(@() cubic_spline([0 1], [1 1i], 0.5), "finite|real", "complex y rejected");
    tf_error(@() cubic_spline([0 1i], [1 2], 0.5), "finite|real", "complex x rejected");
end

function case_invalid_xq()
    x = [0 1 2];
    y = [0 1 0];
    tf_error(@() cubic_spline(x, y, NaN), "finite|real|query|xq", "NaN query point rejected");
    tf_error(@() cubic_spline(x, y, [0.5 Inf]), "finite|real|query|xq", "Inf query point rejected");
    tf_error(@() cubic_spline(x, y, [0.5 + 1i]), "finite|real|query|xq", "complex query point rejected");
    tf_error(@() cubic_spline(x, y, []), "empty|query|xq", "empty query rejected");
end

function case_nonfinite_result()
    % Linear extrapolation of a huge slope overflows double precision.
    x = [0 1];
    y = [0 1e308];
    xq = 2;
    handled = false;
    try
        [yq, info] = cubic_spline(x, y, xq, "natural");
        if any(~isfinite(yq(:)))
            status_text = "";
            if isstruct(info) && isfield(info, "status") && ischar(info.status)
                status_text = info.status;
            end
            handled = ~isempty(regexpi(status_text, "non-?finite|overflow|inf|fail|error"));
        end
    catch err
        handled = ~isempty(regexpi(err.message, "finite|overflow|non-?finite|inf"));
    end
    tf_check(handled, "non-finite result detected and reported", ...
        "Extrapolating a 1e308 slope to x=2 overflows; raise a descriptive error or report failure in info.status.");
end

function out = tf_string(value)
    % Normalise a boundary descriptor to a string for loose comparisons.
    if ischar(value)
        out = value;
    elseif isstruct(value) && isfield(value, "type") && ischar(value.type)
        out = value.type;
    else
        out = "";
    end
end
