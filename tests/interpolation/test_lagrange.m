function results = test_lagrange()
% TEST_LAGRANGE  Spec tests for docs/5 - Interpolation and Approximation.md, Section 4.1.
%
% Interface under test:
%   [yq, info] = lagrange_interpolation(x, y, xq)
% info fields: method, data_points, query_points, status, coefficients,
%              extrapolated

    here = fileparts(mfilename("fullpath"));
    addpath(fullfile(here, "..", "helpers"));
    addpath(genpath(fullfile(here, "..", "..", "src")));

    tf_reset("Interpolation / Lagrange Polynomial (TRD Section 4.1)");

    base_hint = ["Implement [yq, info] = lagrange_interpolation(x, y, xq) in " ...
        "src/interpolation/lagrange_interpolation.m per docs/5 - Interpolation " ...
        "and Approximation.md sections 3 and 4.1. Validate finite real vectors, " ...
        "equal lengths, >= 2 distinct x values and finite real xq; sort x " ...
        "ascending with y reordered; evaluate sum_i y_i * prod_{j~=i}(xq-x_j)/" ...
        "(x_i-x_j); preserve xq shape and report method, data_points, " ...
        "query_points, status, coefficients and extrapolated."];

    tf_run_test("linear data", base_hint, @case_linear);
    tf_run_test("quadratic data", base_hint, @case_quadratic);
    tf_run_test("cubic data", base_hint, @case_cubic);
    tf_run_test("trigonometric function samples", base_hint, @case_trigonometric);
    tf_run_test("query points coinciding with data points", base_hint, @case_data_points);
    tf_run_test("multiple query points and scalar query", base_hint, @case_query_shapes);
    tf_run_test("duplicate independent values rejected", base_hint, @case_duplicate_x);
    tf_run_test("extrapolation is flagged", base_hint, @case_extrapolation);
    tf_run_test("unsorted data is sorted consistently", base_hint, @case_unsorted);
    tf_run_test("output structure fields", base_hint, @case_info_structure);
    tf_run_test("invalid data vectors", base_hint, @case_invalid_data);
    tf_run_test("invalid query points", base_hint, @case_invalid_xq);
    tf_run_test("non-finite interpolation results are handled", base_hint, @case_nonfinite_result);

    results = tf_summary("Interpolation / Lagrange Polynomial");
end

function case_linear()
    x = [0 1 2 3];
    y = 2 * x + 3;
    xq = [0.5 1.5 2.5];
    [yq, info] = lagrange_interpolation(x, y, xq);

    tf_check(isequal(size(yq), size(xq)), "output size matches xq", ...
        sprintf("Expected yq size %s; got %s.", mat2str(size(xq)), mat2str(size(yq))));
    tf_close(yq, 2 * xq + 3, 1e-10, "linear interpolation is exact");
    tf_check(info.extrapolated == false, "extrapolated flag is false", ...
        sprintf("All query points lie inside [%g, %g]; got extrapolated=%s.", min(x), max(x), tf_repr(info.extrapolated)));
end

function case_quadratic()
    x = [-1 0 1 2 3];
    y = x.^2 - 2 * x + 1;
    xq = linspace(-1, 3, 21);
    [yq, ~] = lagrange_interpolation(x, y, xq);

    tf_close(yq, xq.^2 - 2 * xq + 1, 1e-9, "quadratic interpolation is exact");
end

function case_cubic()
    x = 0:5;
    y = x.^3 - 2 * x.^2 + x + 1;
    xq = [0.25 0.5 1.75 2.5 4.25];
    [yq, ~] = lagrange_interpolation(x, y, xq);

    expected = xq.^3 - 2 * xq.^2 + xq + 1;
    tf_close(yq, expected, 1e-8, "cubic interpolation is exact");
end

function case_trigonometric()
    % Sample sin(x) at selected points; the interpolant is compared with sin
    % at the sample points and at intermediate query points.
    x = linspace(0, pi, 7);
    y = sin(x);
    xq = linspace(0, pi, 25);
    [yq, info] = lagrange_interpolation(x, y, xq);

    tf_close(yq(xq == 0), 0, 1e-10, "sin interpolant matches known endpoint value");
    tf_close(yq(xq == pi), 0, 1e-8, "sin interpolant matches known endpoint at pi");
    tf_check(max(abs(yq - sin(xq))) < 0.1, "sampled sin interpolation is reasonably accurate", ...
        sprintf("Expected max error < 0.1 for 6th-degree interpolation of sin on [0, pi]; got %.3e.", max(abs(yq - sin(xq)))));
    tf_check(info.data_points == numel(x), "data_points equals number of samples", ...
        sprintf("Expected %d; got %s.", numel(x), tf_repr(info.data_points)));
end

function case_data_points()
    x = [-2 -0.5 1 3];
    y = x.^2 - 1;
    [yq, ~] = lagrange_interpolation(x, y, x);

    tf_close(yq, y, 1e-10, "original data points are reproduced");
end

function case_query_shapes()
    x = [0 1 2];
    y = 4 * x - 1;
    xq_vec = [-0.5 0.5 1.5 2.5];
    xq_col = xq_vec(:);

    [yq_row, info_row] = lagrange_interpolation(x, y, xq_vec);
    tf_check(isequal(size(yq_row), size(xq_vec)), "row query returns row output", ...
        sprintf("Expected %s; got %s.", mat2str(size(xq_vec)), mat2str(size(yq_row))));
    tf_close(yq_row, 4 * xq_vec - 1, 1e-10, "row query values");
    tf_check(info_row.query_points == numel(xq_vec), "query_points counts vector elements", ...
        sprintf("Expected %d; got %s.", numel(xq_vec), tf_repr(info_row.query_points)));

    [yq_col, info_col] = lagrange_interpolation(x, y, xq_col);
    tf_check(isequal(size(yq_col), size(xq_col)), "column query returns column output", ...
        sprintf("Expected %s; got %s.", mat2str(size(xq_col)), mat2str(size(yq_col))));
    tf_close(yq_col, 4 * xq_col - 1, 1e-10, "column query values");
    tf_check(info_col.query_points == numel(xq_col), "query_points counts column elements", ...
        sprintf("Expected %d; got %s.", numel(xq_col), tf_repr(info_col.query_points)));

    [yq_scalar, info_scalar] = lagrange_interpolation(x, y, 1.25);
    tf_check(isscalar(yq_scalar), "scalar query returns scalar output", ...
        sprintf("Expected scalar; got size %s.", mat2str(size(yq_scalar))));
    tf_close(yq_scalar, 4 * 1.25 - 1, 1e-10, "scalar query value");
    tf_check(info_scalar.query_points == 1, "query_points is 1 for scalar query", ...
        sprintf("Expected 1; got %s.", tf_repr(info_scalar.query_points)));
end

function case_duplicate_x()
    tf_error(@() lagrange_interpolation([0 1 1 2], [0 1 4 9], 1.5), ...
        "distinct|duplicate|unique|repeated", "duplicate x values rejected");
    tf_error(@() lagrange_interpolation([2 2], [1 3], 2), ...
        "distinct|duplicate|unique|repeated", "two equal x values rejected");
end

function case_extrapolation()
    x = [0 1 2];
    y = x.^2;
    xq = [-1 0.5 3];
    [yq, info] = lagrange_interpolation(x, y, xq);

    tf_close(yq, xq.^2, 1e-10, "quadratic extrapolation matches analytical quadratic");
    tf_check(info.extrapolated == true, "extrapolated flag is true", ...
        sprintf("Query points include points outside [0, 2]; expected extrapolated=true, got %s.", tf_repr(info.extrapolated)));
end

function case_unsorted()
    % x is given in descending order with matching y; the prototype documents
    % sorting x ascending and reordering y consistently.
    x = [3 1 0 2];
    y = [7 3 1 5];   % y = 2x + 1 matched to the unsorted x
    xq = [0.5 1.5 2.5];
    [yq, info] = lagrange_interpolation(x, y, xq);

    tf_close(yq, 2 * xq + 1, 1e-10, "unsorted x data are sorted with y reordered");
    tf_check(info.data_points == 4, "all data points retained", ...
        sprintf("Expected 4 data points; got %s.", tf_repr(info.data_points)));
end

function case_info_structure()
    x = [0 1 2];
    y = x.^2;
    [~, info] = lagrange_interpolation(x, y, [0.5 1.5]);

    tf_struct_fields(info, {"method", "data_points", "query_points", "status", "coefficients", "extrapolated"}, "info");
    tf_check(strcmp(info.method, "lagrange_interpolation"), "method name", ...
        sprintf("Expected info.method == 'lagrange_interpolation'; got %s.", tf_repr(info.method)));
    tf_check(info.data_points == 3, "data_points value", ...
        sprintf("Expected 3; got %s.", tf_repr(info.data_points)));
    tf_check(info.query_points == 2, "query_points value", ...
        sprintf("Expected 2; got %s.", tf_repr(info.query_points)));
    tf_check(ischar(info.status) && ~isempty(info.status), "non-empty status", ...
        sprintf("Expected descriptive status; got %s.", tf_repr(info.status)));
    tf_check(islogical(info.extrapolated), "extrapolated is logical", ...
        sprintf("Expected logical extrapolated flag; got %s.", tf_repr(info.extrapolated)));

    % If power-basis coefficients are supplied (descending order), they must
    % reproduce the interpolated values; otherwise the field may be empty.
    if ~isempty(info.coefficients)
        xq = [0.25 0.75 1.5];
        [yq, ~] = lagrange_interpolation(x, y, xq);
        coeffs = info.coefficients(:)';
        tf_check(isnumeric(coeffs) && all(isfinite(coeffs)), "coefficients are finite numeric", ...
            sprintf("Expected numeric finite coefficients; got %s.", tf_repr(info.coefficients)));
        if isnumeric(coeffs) && all(isfinite(coeffs))
            tf_close(polyval(coeffs, xq), yq, 1e-8, "coefficients reproduce interpolated values");
        end
    end
end

function case_invalid_data()
    tf_error(@() lagrange_interpolation([], [], 1), "empty|vector|data", "empty x and y rejected");
    tf_error(@() lagrange_interpolation([0 1], [1 2 3], 0.5), "same|length|equal|elements|match", "mismatched x/y lengths rejected");
    tf_error(@() lagrange_interpolation(2, 4, 2), "two|2|at least|points|data", "single data point rejected");
    tf_error(@() lagrange_interpolation([0 NaN], [1 2], 0.5), "finite|real", "NaN in x rejected");
    tf_error(@() lagrange_interpolation([0 1], [1 Inf], 0.5), "finite|real", "Inf in y rejected");
    tf_error(@() lagrange_interpolation([1 2; 3 4], [1 2; 3 4], 0.5), "vector|matrix|2|two|length|elements", "matrix data rejected");
    tf_error(@() lagrange_interpolation([0 1], [1 1i], 0.5), "finite|real", "complex y rejected");
    tf_error(@() lagrange_interpolation([0 1i], [1 2], 0.5), "finite|real", "complex x rejected");
end

function case_invalid_xq()
    x = [0 1];
    y = [1 2];
    tf_error(@() lagrange_interpolation(x, y, NaN), "finite|real|query|xq", "NaN query point rejected");
    tf_error(@() lagrange_interpolation(x, y, [0.5 Inf]), "finite|real|query|xq", "Inf query point rejected");
    tf_error(@() lagrange_interpolation(x, y, [0.5 + 1i]), "finite|real|query|xq", "complex query point rejected");
    tf_error(@() lagrange_interpolation(x, y, []), "empty|query|xq", "empty query rejected");
end

function case_nonfinite_result()
    % x^2 extrapolated very far overflows double precision; the implementation
    % must detect the non-finite result and report failure instead of silently
    % returning Inf.
    x = [0 1 2];
    y = x.^2;
    handled = false;
    try
        [yq, info] = lagrange_interpolation(x, y, 1e200);
        bad = any(~isfinite(yq(:)));
        if bad
            status_text = "";
            if isstruct(info) && isfield(info, "status") && ischar(info.status)
                status_text = info.status;
            end
            handled = ~isempty(regexpi(status_text, "non-?finite|overflow|inf|fail|error"));
        else
            handled = false;
        end
    catch err
        handled = ~isempty(regexpi(err.message, "finite|overflow|non-?finite|inf"));
    end
    tf_check(handled, "non-finite result detected and reported", ...
        "Extrapolating x^2 to x=1e200 overflows; raise a descriptive error or set info.status to report the non-finite result.");
end
