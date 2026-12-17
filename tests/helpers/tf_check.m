function tf_check(condition, name, detail, hint)
% TF_CHECK  Assert that a scalar condition is true.
%
%   tf_check(condition, name) passes when condition is scalar true.
%   tf_check(condition, name, detail) includes detail in the failure report.
%   tf_check(condition, name, detail, hint) overrides the continuation hint.

    if nargin < 3 || isempty(detail)
        detail = "The required condition was false.";
    end
    if nargin < 4
        hint = "";
    end

    if ~isscalar(condition) || ~(islogical(condition) || isnumeric(condition)) || ~isfinite(double(condition))
        tf_fail(name, sprintf("Expected a single true/false condition, but received: %s", tf_repr(condition)), hint);
        return;
    end

    if logical(condition)
        tf_pass();
    else
        tf_fail(name, char(detail), hint);
    end
end
