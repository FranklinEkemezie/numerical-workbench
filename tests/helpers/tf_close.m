function tf_close(actual, expected, tol, name, hint)
% TF_CLOSE  Assert that numeric values match within an absolute tolerance.
%
%   tf_close(actual, expected, tol, name) reports the expected and actual
%   values, the maximum absolute error, its location and the tolerance.
%   tf_close(..., hint) overrides the case-level continuation hint.
%
%   actual and expected must have identical dimensions. Complex values are
%   compared by absolute difference as well.

    if nargin < 5
        hint = "";
    end
    if nargin < 4
        name = "numeric value";
    end

    if ~(isnumeric(actual) || islogical(actual)) || ~(isnumeric(expected) || islogical(expected))
        tf_fail(name, sprintf("Expected numeric values, but got actual=%s and expected=%s.", tf_repr(actual), tf_repr(expected)), hint);
        return;
    end

    if ~isequal(size(actual), size(expected))
        detail = sprintf(["Dimension mismatch.\n" ...
            "      Expected size: %s, value: %s\n" ...
            "      Actual size:   %s, value: %s"], ...
            mat2str(size(expected)), tf_repr(expected), mat2str(size(actual)), tf_repr(actual));
        tf_fail(name, detail, hint);
        return;
    end

    if any(~isfinite(actual(:)))
        tf_fail(name, sprintf("Actual result contains non-finite values: %s", tf_repr(actual)), hint);
        return;
    end

    differences = abs(double(actual) - double(expected));
    [max_diff, linear_index] = max(differences(:));
    if isempty(max_diff) || isnan(max_diff) || max_diff > tol
        [row, col] = ind2sub(size(actual), linear_index);
        detail = sprintf(["Numeric result outside tolerance.\n" ...
            "      Expected: %s (± %.3e)\n" ...
            "      Actual:   %s\n" ...
            "      Max error: %.6e at index (row %d, col %d)"], ...
            tf_repr(expected), tol, tf_repr(actual), max_diff, row, col);
        tf_fail(name, detail, hint);
        return;
    end

    tf_pass();
end
