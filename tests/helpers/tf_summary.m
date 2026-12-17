function results = tf_summary(suite_short_name)
% TF_SUMMARY  Print the suite summary and return counters for the runner.
%
%   results = tf_summary(suite_short_name) returns a struct with fields:
%     suite, passed, failed, cases_total, cases_passed, cases_failed,
%     failures (table of case, name, detail, hint).

    global TF_STATE
    if nargin < 1
        suite_short_name = TF_STATE.suite;
    end

    results = struct();
    results.suite = TF_STATE.suite;
    results.passed = TF_STATE.passed;
    results.failed = TF_STATE.failed;
    results.cases_total = TF_STATE.cases_total;
    results.cases_passed = TF_STATE.cases_passed;
    results.cases_failed = TF_STATE.cases_failed;
    results.failures = TF_STATE.failures;

    fprintf("\n--------------------------------------------------------------------\n");
    fprintf("SUMMARY [%s]\n", suite_short_name);
    fprintf("  Cases:  %d passed, %d failed, %d total\n", ...
        TF_STATE.cases_passed, TF_STATE.cases_failed, TF_STATE.cases_total);
    fprintf("  Checks: %d passed, %d failed\n", TF_STATE.passed, TF_STATE.failed);

    if TF_STATE.failed > 0
        fprintf("\nFAILED CASES AND NEXT STEPS\n");
        for k = 1:numel(TF_STATE.failures)
            f = TF_STATE.failures(k);
            fprintf("  %d. [%s] %s\n", k, f.case, f.name);
            fprintf("     What's wrong: %s\n", f.detail);
            fprintf("     How to continue: %s\n", f.hint);
        end
    else
        fprintf("  All specification checks passed.\n");
    end
    fprintf("--------------------------------------------------------------------\n");
end
