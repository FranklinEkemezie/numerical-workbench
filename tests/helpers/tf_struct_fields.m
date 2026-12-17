function tf_struct_fields(s, fields, context, hint)
% TF_STRUCT_FIELDS  Check that a value is a struct containing named fields.
%
%   tf_struct_fields(s, fields, context) checks that s is a struct and has
%   every field named in the cell array fields. context is used in failure
%   reports (for example, "info" or "info.history").

    if nargin < 4
        hint = "";
    end
    if nargin < 3 || isempty(context)
        context = "struct";
    end

    if ~isstruct(s)
        tf_fail(sprintf("%s is a struct", context), ...
            sprintf("Expected %s to be a struct; actual value: %s", context, tf_repr(s)), hint);
        return;
    end

    for k = 1:numel(fields)
        field = fields{k};
        present = fieldnames(s);
        tf_check(isfield(s, field), sprintf("%s.%s exists", context, field), ...
            sprintf("%s is missing required field '%s'. Present fields: %s", ...
                context, field, strjoin(present(:)', ", ")), hint);
    end
end
