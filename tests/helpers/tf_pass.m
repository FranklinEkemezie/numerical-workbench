function tf_pass()
% TF_PASS  Increment the passed-check counter.

    global TF_STATE
    TF_STATE.passed = TF_STATE.passed + 1;
end
