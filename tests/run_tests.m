function all_results = run_tests()
% RUN_TESTS  Run all specification test suites and print an aggregate summary.
%
%   run_tests() discovers every tests/<section>/test_*.m suite, runs each
%   one in the current Octave process, and prints an aggregate summary
%   across all suites. Suites that cannot even be parsed are reported as
%   errors instead of aborting the remaining suites.
%
%   all_results = run_tests() returns a struct with fields:
%     suites          : struct array with per-suite counters and error_message
%     suites_total    : number of suites discovered
%     suites_failed   : number of suites with failures or errors
%     cases_total     : total test cases registered
%     cases_passed    : total test cases passed
%     cases_failed    : total test cases failed
%     checks_total    : total individual assertions
%     checks_passed   : total assertions passed
%     checks_failed   : total assertions failed
%
%   When called without an output argument and any suite fails or errors,
%   run_tests raises an error so command-line/CI invocations return a
%   non-zero exit status.
%
%   Usage (from the repository root):
%     octave --eval "addpath('tests'); run_tests"

    tests_dir = fileparts(mfilename("fullpath"));
    repo_root = fileparts(tests_dir);
    helpers_dir = fullfile(tests_dir, "helpers");

    addpath(tests_dir);
    addpath(helpers_dir);
    addpath(genpath(fullfile(repo_root, "src")));

    % Discover section directories (every subdirectory except helpers).
    entries = dir(tests_dir);
    sections = {};
    for k = 1:numel(entries)
        name = entries(k).name;
        if entries(k).isdir && ~any(strcmp(name, {".", "..", "helpers"}))
            sections{end+1} = name; %#ok<AGROW>
        end
    end
    sections = sort(sections);

    suite_results = struct("file", {}, "suite", {}, "cases_total", {}, ...
        "cases_passed", {}, "cases_failed", {}, "checks_passed", {}, ...
        "checks_failed", {}, "error_message", {});

    for s = 1:numel(sections)
        section_name = sections{s};
        section_dir = fullfile(tests_dir, section_name);
        addpath(section_dir);

        test_files = dir(fullfile(section_dir, "test_*.m"));
        if isempty(test_files)
            continue;
        end
        [~, order] = sort({test_files.name});
        test_files = test_files(order);

        for t = 1:numel(test_files)
            [~, suite_name] = fileparts(test_files(t).name);
            rel_file = fullfile(section_name, test_files(t).name);
            r = run_single_suite(suite_name, rel_file);
            suite_results(end+1) = r; %#ok<AGROW>
        end
    end

    % Aggregate counters.
    totals = struct("cases_total", 0, "cases_passed", 0, "cases_failed", 0, ...
        "checks_passed", 0, "checks_failed", 0);
    failing = {};
    for k = 1:numel(suite_results)
        r = suite_results(k);
        totals.cases_total = totals.cases_total + r.cases_total;
        totals.cases_passed = totals.cases_passed + r.cases_passed;
        totals.cases_failed = totals.cases_failed + r.cases_failed;
        totals.checks_passed = totals.checks_passed + r.checks_passed;
        totals.checks_failed = totals.checks_failed + r.checks_failed;
        if r.cases_failed > 0 || ~isempty(r.error_message)
            failing{end+1} = r; %#ok<AGROW>
        end
    end

    n_suites = numel(suite_results);
    n_failing = numel(failing);

    fprintf("\n====================================================================\n");
    fprintf("AGGREGATE TEST SUMMARY\n");
    fprintf("  Suites: %d run, %d failed or errored\n", n_suites, n_failing);
    fprintf("  Cases:  %d passed, %d failed, %d total\n", ...
        totals.cases_passed, totals.cases_failed, totals.cases_total);
    fprintf("  Checks: %d passed, %d failed\n", ...
        totals.checks_passed, totals.checks_failed);

    if n_failing > 0
        fprintf("\nSUITES NEEDING ATTENTION\n");
        for k = 1:numel(failing)
            r = failing{k};
            if ~isempty(r.error_message)
                fprintf("  [ERROR] %s (%s): %s\n", r.file, r.suite, r.error_message);
            else
                fprintf("  [FAIL]  %s (%s): %d of %d cases failed\n", ...
                    r.file, r.suite, r.cases_failed, r.cases_total);
            end
        end
    else
        fprintf("  All suites passed.\n");
    end
    fprintf("====================================================================\n");

    all_results = struct();
    all_results.suites = suite_results;
    all_results.suites_total = n_suites;
    all_results.suites_failed = n_failing;
    all_results.cases_total = totals.cases_total;
    all_results.cases_passed = totals.cases_passed;
    all_results.cases_failed = totals.cases_failed;
    all_results.checks_total = totals.checks_passed + totals.checks_failed;
    all_results.checks_passed = totals.checks_passed;
    all_results.checks_failed = totals.checks_failed;

    if nargout == 0 && n_failing > 0
        error("run_tests: %d of %d suites failed or errored (see aggregate summary above)", ...
            n_failing, n_suites);
    end
end

function r = run_single_suite(suite_name, rel_file)
% RUN_SINGLE_SUITE  Run one test_*.m function and capture its summary.
    r = struct("file", rel_file, "suite", suite_name, "cases_total", 0, ...
        "cases_passed", 0, "cases_failed", 0, "checks_passed", 0, ...
        "checks_failed", 0, "error_message", "");

    fprintf("\n>>> Running %s (%s)\n", suite_name, rel_file);
    try
        summary = feval(suite_name);
        if isstruct(summary) && isfield(summary, "cases_total")
            r.suite = summary.suite;
            r.cases_total = summary.cases_total;
            r.cases_passed = summary.cases_passed;
            r.cases_failed = summary.cases_failed;
            r.checks_passed = summary.passed;
            r.checks_failed = summary.failed;
        else
            r.error_message = "test function returned no tf_summary struct";
            fprintf("  [ERROR] %s\n", r.error_message);
        end
    catch err
        r.error_message = err.message;
        fprintf("  [ERROR] Suite aborted before producing a summary: %s\n", err.message);
    end
end
