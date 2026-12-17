function tf_run_test(name, hint, fn)
% TF_RUN_TEST  Run one named test case with a case-specific continuation hint.
%
%   tf_run_test(name, hint, fn) executes the zero-argument function handle
%   fn inside a try/catch block. Any unexpected error is recorded as a
%   failure instead of aborting the whole suite. If no assertion in the case
%   failed, the case is counted as passed.
%
%   hint should explain, in actionable terms, what to fix/implement if the
%   case fails (for example which file and which requirements section).

    global TF_STATE
    if isempty(TF_STATE)
        error("tf_run_test: call tf_reset before running tests");
    end

    TF_STATE.current_case = name;
    TF_STATE.current_hint = hint;
    TF_STATE.cases_total = TF_STATE.cases_total + 1;
    failures_before = TF_STATE.failed;

    try
        fn();
    catch err
        detail = sprintf("The test case aborted with an error: %s", err.message);
        tf_fail("unexpected error", detail, hint);
    end

    if TF_STATE.failed == failures_before
        TF_STATE.cases_passed = TF_STATE.cases_passed + 1;
        fprintf("  [PASS] %s\n", name);
    else
        TF_STATE.cases_failed = TF_STATE.cases_failed + 1;
    end
end
