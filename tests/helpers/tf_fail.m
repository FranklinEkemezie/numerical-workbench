function tf_fail(name, detail, hint)
% TF_FAIL  Record and print one failed check with actionable diagnostics.
%
%   tf_fail(name, detail) records a failed check under the current test case.
%   tf_fail(name, detail, hint) overrides the case-level continuation hint.

    global TF_STATE
    if nargin < 3 || isempty(hint)
        hint = TF_STATE.current_hint;
    end
    if isempty(hint)
        hint = "Review the corresponding technical requirements document and implement the required behaviour.";
    end

    TF_STATE.failed = TF_STATE.failed + 1;
    idx = numel(TF_STATE.failures) + 1;
    TF_STATE.failures(idx) = struct( ...
        "case", TF_STATE.current_case, ...
        "name", name, ...
        "detail", detail, ...
        "hint", hint);

    fprintf("\n  [FAIL] %s :: %s\n", TF_STATE.current_case, name);
    fprintf("    What's wrong: %s\n", detail);
    fprintf("    How to continue: %s\n", hint);
end
