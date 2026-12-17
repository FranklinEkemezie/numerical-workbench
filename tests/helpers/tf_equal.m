function tf_equal(actual, expected, name, hint)
% TF_EQUAL  Assert exact equality (using isequal) with diagnostics.
%
%   tf_equal(actual, expected, name) reports actual and expected values when
%   they differ. Use tf_close for floating-point comparisons.

    if nargin < 4
        hint = "";
    end
    if nargin < 3
        name = "value";
    end

    if isequal(actual, expected)
        tf_pass();
    else
        detail = sprintf("Values are not exactly equal.\n      Expected: %s\n      Actual:   %s", ...
            tf_repr(expected), tf_repr(actual));
        tf_fail(name, detail, hint);
    end
end
