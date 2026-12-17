function tf_history_fields(info, fields, n, hint)
% TF_HISTORY_FIELDS  Check that info.history is a struct with per-iteration fields.
%
%   tf_history_fields(info, fields, n) checks that info.history is a struct
%   and that every name in the cell array fields is present. Each field must
%   have one entry per iteration: numel(value) == n, or one of its matrix
%   dimensions must equal n (allowing an n-by-m state-history matrix or a
%   cell array with n entries).
%
%   tf_history_fields(..., hint) overrides the continuation hint for any
%   failed checks.

    if nargin < 4
        hint = "";
    end

    if ~isstruct(info) || ~isfield(info, "history") || ~isstruct(info.history)
        tf_fail("info.history is a struct", ...
            sprintf("Expected info.history to be a struct; actual info is: %s", tf_repr(info)), hint);
        return;
    end

    for k = 1:numel(fields)
        field = fields{k};
        if ~isfield(info.history, field)
            present = fieldnames(info.history);
            tf_fail(sprintf("history.%s exists", field), ...
                sprintf("Missing required history field '%s'. Present fields: %s", ...
                    field, strjoin(present(:)', ", ")), hint);
            continue;
        end

        value = info.history.(field);
        count_ok = (numel(value) == n) || (size(value, 1) == n) || (size(value, 2) == n);
        tf_check(count_ok, sprintf("history.%s has %d entries", field, n), ...
            sprintf("history.%s has size %s (numel %d), which does not record one entry per iteration (%d iterations).", ...
                field, mat2str(size(value)), numel(value), n), hint);
    end
end
