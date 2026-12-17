function tf_error(fn, pattern, name, hint)
% TF_ERROR  Assert that calling fn raises an error matching a pattern.
%
%   tf_error(fn, pattern, name) passes only if fn() raises an error whose
%   message matches the regular expression pattern. An unexpectedly
%   successful call or a mismatching message is reported as a failure.

    if nargin < 4
        hint = "";
    end
    if nargin < 3
        name = "invalid input rejection";
    end
    if nargin < 2
        pattern = "";
    end

    raised = false;
    message = "";
    try
        fn();
    catch err
        raised = true;
        message = err.message;
    end

    if ~raised
        detail = sprintf("Expected an error matching /%s/, but the call returned normally.", pattern);
        tf_fail(name, detail, hint);
        return;
    end

    if ~isempty(pattern) && isempty(regexp(message, pattern, "once"))
        detail = sprintf("Error was raised, but its message does not match the expected pattern.\n      Expected pattern: /%s/\n      Actual message:   %s", pattern, message);
        tf_fail(name, detail, hint);
        return;
    end

    tf_pass();
end
