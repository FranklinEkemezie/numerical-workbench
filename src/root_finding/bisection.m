
function [root, info] = bisection(f, a, b, options)

    has_same_sign = @(x, y) (x < 0 && y < 0) || (x > 0 && y > 0);
    midpoint = @(x, y) x + (y - x) / 2;

    function value = get_field(object, field, default)
        if isfield(object, field)
            value = object.(field);
        else
            value = default;
        end
    end

    if a > b
        error("a = %d  must be less than b = %d.", a, b);
    end

    f_a = f(a);
    f_b = f(b);

    info.iterations = 0;

    if f_a == 0
        root = a;
    elseif f_b == 0
        root = b;
    elseif has_same_sign(f_a, f_b)
        error("f(a = %d) = %d and f(b = %d) = %d do not have opposite signs.", a, f_a, b, f_b);
    end

    DEFAULT_TOLERANCE           = 0.0001;
    DEFAULT_MAX_ITERATIONS      = 1000;

    if nargin() < 4
        options.tolerance       = DEFAULT_TOLERANCE;
        options.max_iterations  = DEFAULT_MAX_ITERATIONS;
    end

    tolerance       = get_field(options, "tolerance", DEFAULT_TOLERANCE);
    max_iterations  = get_field(options, "max_iterations", DEFAULT_MAX_ITERATIONS);

    iterations = 1;
    c = a;
    while (b - a) / 2 > tolerance && iterations <= max_iterations
        c = midpoint(a, b);
        f_c = f(c);

        if f_c == 0
            break;
        elseif has_same_sign(f_c, f_a)
            a = c;
        else
            b = c;
        end

        info.iterations++;
    end

    root = c;
end
