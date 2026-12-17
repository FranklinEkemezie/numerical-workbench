function tf_reset(suite_name)
% TF_RESET  Initialise global state for a specification test suite.
%
%   tf_reset(suite_name) clears counters and failure records and prints a
%   header. Test files should call this once before running test cases.

    global TF_STATE
    TF_STATE = struct();
    TF_STATE.suite = suite_name;
    TF_STATE.current_case = "";
    TF_STATE.current_hint = "";
    TF_STATE.passed = 0;
    TF_STATE.failed = 0;
    TF_STATE.cases_total = 0;
    TF_STATE.cases_passed = 0;
    TF_STATE.cases_failed = 0;
    TF_STATE.failures = struct("case", {}, "name", {}, "detail", {}, "hint", {});

    fprintf("\n====================================================================\n");
    fprintf("SUITE: %s\n", suite_name);
    fprintf("====================================================================\n");
end
