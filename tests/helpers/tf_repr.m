function text = tf_repr(value)
% TF_REPR  Compact human-readable representation of a value for reports.

    if ischar(value)
        if size(value, 1) > 1
            text = sprintf("<char matrix %s>", mat2str(size(value)));
        else
            text = strcat("'", value, "'");
        end
    elseif isnumeric(value) || islogical(value)
        if isempty(value)
            text = sprintf("[] (%s, size %s)", class(value), mat2str(size(value)));
        elseif numel(value) <= 12
            text = mat2str(double(value), 8);
        else
            text = sprintf("<%s %s, first values: %s ...>", class(value), mat2str(size(value)), mat2str(double(value(1:4)), 6));
        end
    elseif isstruct(value)
        fields = fieldnames(value);
        if isempty(fields)
            text = "struct()";
        else
            text = sprintf("<struct with fields: %s>", strjoin(fields(:)', ", "));
        end
    elseif iscell(value)
        text = sprintf("<cell %s>", mat2str(size(value)));
    elseif isa(value, "function_handle")
        text = "<function handle>";
    else
        text = sprintf("<%s>", class(value));
    end
end
