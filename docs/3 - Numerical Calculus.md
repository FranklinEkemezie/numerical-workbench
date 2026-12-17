# Technical Requirements Document

## Section 3: Numerical Calculus

**Project:** Numerical Methods Workbench  
**Section:** Numerical Calculus  
**Target Environment:** GNU Octave  
**Algorithms:** Central Difference Differentiation, Composite Trapezoidal Rule, Composite Simpson's 1/3 Rule

---

## 1. Purpose

This section implements numerical methods for approximating derivatives and definite integrals of real-valued functions.

The implementation should demonstrate how numerical differentiation and integration work, the effect of discretisation, and the relationship between step size and numerical accuracy.

## 2. Scope

### 2.1 Algorithms

| Algorithm | Operation | Description |
| --- | --- | --- |
| Central Difference | Differentiation | Estimates the first derivative at a point using function evaluations on either side of that point. |
| Composite Trapezoidal Rule | Integration | Approximates a definite integral by dividing the interval into subintervals and applying the trapezoidal rule. |
| Composite Simpson's 1/3 Rule | Integration | Approximates a definite integral using quadratic interpolation over pairs of subintervals. |

### 2.2 General Requirements

All implementations shall:

- Accept function handles as inputs.
- Validate numerical inputs.
- Return the numerical approximation and an information structure.
- Support visualisation of the numerical results.
- Include test cases with functions whose exact derivatives or integrals are known.
- Allow accuracy to be investigated by varying the step size or number of subintervals.

The initial implementation shall support real-valued functions of one real variable.

---

## 3. Common Input and Output Requirements

### 3.1 Input Validation

The following conditions shall be checked:

1. The function argument must be a valid function handle.
2. Numerical inputs must be finite real values.
3. Step sizes must be strictly positive.
4. The number of integration subintervals must be a positive integer.
5. Function evaluations must produce finite numerical results of the expected dimensions.

The implementation should handle invalid function evaluations without silently returning an incorrect approximation.

### 3.2 Output Structure

Each algorithm shall return:

- `result`: the computed derivative or integral.
- `info`: structure containing relevant execution information.

The information structure should include:

| Field | Description |
| --- | --- |
| `method` | Name of the numerical method. |
| `result` | Computed approximation. |
| `evaluations` | Number of function evaluations. |
| `status` | Execution status. |
| `history` | Intermediate values useful for analysis. |

Additional method-specific fields may be included where appropriate.

---

## 4. Algorithm Requirements

### 4.1 Central Difference Differentiation

Function interface:

```matlab
[result, info] = central_difference(f, x, h)
```

**Objective:**

Approximate the first derivative of a function at a specified point using function evaluations on both sides of that point.

**Mathematical formulation:**

$$
f'(x) \approx \frac{f(x+h) - f(x-h)}{2h}
$$

where:

- $f$ is the function being differentiated.
- $x$ is the evaluation point.
- $h$ is the step size.

**Algorithm requirements:**

1. Accept a function handle, evaluation point, and step size.
2. Validate the inputs.
3. Evaluate the function at $x+h$ and $x-h$.
4. Calculate the derivative approximation.
5. Return the result and execution information.

**Numerical requirements:**

- The step size must be positive and non-zero.
- Both function evaluations must produce finite real scalar values.
- The implementation must account for the possibility that the selected step size is too large or too small.
- The function must be defined at both $x+h$ and $x-h$.

The central difference method has a truncation error of:

$$
E_t = O(h^2)
$$

This means that, under suitable smoothness conditions, reducing the step size generally improves the truncation accuracy quadratically.

However, reducing $h$ indefinitely does not guarantee better accuracy. Floating-point round-off error becomes increasingly significant when the two function evaluations are very close.

**History requirements:**

Record:

- Evaluation point $x$.
- Step size $h$.
- $f(x+h)$.
- $f(x-h)$.
- Computed derivative.

**Test cases:**

Use functions with known analytical derivatives.

1. Polynomial:

$$
f(x) = x^3 + 2x^2 - 5x + 1
$$

$$
f'(x) = 3x^2 + 4x - 5
$$

2. Trigonometric:

$$
f(x) = \sin(x)
$$

$$
f'(x) = \cos(x)
$$

3. Exponential:

$$
f(x) = e^x
$$

$$
f'(x) = e^x
$$

4. Test different step sizes and compare the numerical result with the analytical derivative.
5. Test invalid step sizes and non-finite function evaluations.

**Visualisation requirements:**

- Plot the original function.
- Mark the evaluation point.
- Show the tangent line obtained using the numerical derivative.
- Plot absolute derivative error against step size.

Use a logarithmic scale for the error plot where appropriate.

---

### 4.2 Composite Trapezoidal Rule

Function interface:

```matlab
[result, info] = composite_trapezoidal(f, a, b, n)
```

**Objective:**

Approximate the definite integral of a function over an interval by dividing the interval into equally spaced subintervals and approximating the area under the curve using trapezoids.

**Mathematical formulation:**

For:

$$
I = \int_a^b f(x)\,dx
$$

Divide the interval into $n$ equally spaced subintervals:

$$
h = \frac{b-a}{n}
$$

The composite trapezoidal approximation is:

$$
I \approx \frac{h}{2} \left[ f(x_0) + 2\sum_{i=1}^{n-1} f(x_i) + f(x_n) \right]
$$

where:

$$
x_i = a + ih
$$

**Algorithm requirements:**

1. Accept a function handle, lower bound, upper bound, and number of subintervals.
2. Validate all inputs.
3. Calculate the step size.
4. Generate the equally spaced evaluation points.
5. Evaluate the function at all required points.
6. Apply the composite trapezoidal formula.
7. Return the approximation and execution information.

**Numerical requirements:**

- The number of subintervals must be a positive integer.
- The method must support both $a < b$ and $a > b$.
- When $a = b$, the integral must return zero.
- The implementation must correctly handle functions that are not defined throughout the requested interval by reporting evaluation errors.
- The function evaluations must be finite real values.

The composite trapezoidal rule has a global truncation error of:

$$
E_t = O(h^2)
$$

for sufficiently smooth functions.

**History requirements:**

Record:

- Evaluation points.
- Function values at each point.
- Step size.
- Individual trapezoidal contributions.
- Cumulative integral approximation.

**Test cases:**

1. Constant function:

$$
f(x) = 5
$$

2. Linear function:

$$
f(x) = 2x + 3
$$

3. Quadratic function:

$$
f(x) = x^2
$$

4. Trigonometric function:

$$
f(x) = \sin(x)
$$

5. Test reversed integration bounds.
6. Test equal integration bounds.
7. Test invalid subinterval counts.

Compare numerical results with analytical integrals wherever available.

**Visualisation requirements:**

- Plot the original function.
- Illustrate the trapezoids used in the approximation.
- Show the exact integral and numerical approximation where the exact result is known.
- Plot absolute integration error against the number of subintervals.

---

### 4.3 Composite Simpson's 1/3 Rule

Function interface:

```matlab
[result, info] = composite_simpson(f, a, b, n)
```

**Objective:**

Approximate a definite integral by fitting quadratic polynomials over pairs of adjacent subintervals.

**Mathematical formulation:**

For:

$$
I = \int_a^b f(x)\,dx
$$

Divide the interval into $n$ equally spaced subintervals:

$$
h = \frac{b-a}{n}
$$

The composite Simpson's 1/3 approximation is:

$$
I \approx \frac{h}{3} \left[
f(x_0)
+ 4\sum_{\substack{i=1\\i\text{ odd}}}^{n-1} f(x_i)
+ 2\sum_{\substack{i=2\\i\text{ even}}}^{n-2} f(x_i)
+ f(x_n)
\right]
$$

where:

$$
x_i = a + ih
$$

**Algorithm requirements:**

1. Accept a function handle, lower bound, upper bound, and number of subintervals.
2. Validate all inputs.
3. Verify that the number of subintervals is even.
4. Calculate the step size.
5. Generate the equally spaced evaluation points.
6. Evaluate the function at all required points.
7. Apply the composite Simpson's 1/3 formula.
8. Return the approximation and execution information.

**Numerical requirements:**

- The number of subintervals must be a positive even integer.
- The method must support both $a < b$ and $a > b$.
- When $a = b$, the integral must return zero.
- Function evaluations must be finite real values.
- Invalid odd subinterval counts must be rejected rather than silently modified.

The composite Simpson's 1/3 rule has a global truncation error of:

$$
E_t = O(h^4)
$$

for sufficiently smooth functions.

It is exact, apart from floating-point round-off, for polynomials of degree three or lower when applied under the standard equally spaced formulation.

**History requirements:**

Record:

- Evaluation points.
- Function values at each point.
- Step size.
- Simpson's weighted contributions.
- Cumulative integral approximation.

**Test cases:**

1. Constant function:

$$
f(x) = 5
$$

2. Linear function:

$$
f(x) = 2x + 3
$$

3. Quadratic function:

$$
f(x) = x^2
$$

4. Cubic function:

$$
f(x) = x^3 - 2x^2 + x + 1
$$

5. Trigonometric function:

$$
f(x) = \sin(x)
$$

6. Test reversed integration bounds.
7. Test equal integration bounds.
8. Test odd and invalid subinterval counts.

Compare numerical results with analytical integrals wherever available.

**Visualisation requirements:**

- Plot the original function.
- Illustrate the quadratic interpolation over pairs of subintervals where practical.
- Show the numerical approximation and exact integral.
- Plot absolute integration error against the number of subintervals.

---

## 5. Comparative Analysis

A major objective of this section is to investigate the accuracy and numerical behaviour of the three methods.

### 5.1 Differentiation Analysis

For central difference differentiation:

- Compare numerical derivatives with analytical derivatives.
- Investigate the effect of different step sizes.
- Observe how truncation and round-off errors affect accuracy.
- Identify a practical step-size range for selected test functions.

### 5.2 Integration Analysis

Compare the composite trapezoidal and Simpson's 1/3 rules using the same functions and integration intervals.

Use the following metrics:

| Metric | Trapezoidal | Simpson's 1/3 |
| --- | --- | --- |
| Numerical approximation | Yes | Yes |
| Absolute error | Yes | Yes |
| Relative error | Yes | Yes |
| Function evaluations | Yes | Yes |
| Execution time | Yes | Yes |
| Convergence behaviour | Yes | Yes |

Investigate how increasing the number of subintervals affects the accuracy of both methods.

For sufficiently smooth functions, the expected global error orders are:

- Trapezoidal: $O(h^2)$
- Simpson's 1/3: $O(h^4)$

### 5.3 Visualisation

Produce the following plots:

1. Central difference derivative approximation against the analytical derivative.
2. Central difference absolute error against step size.
3. Trapezoidal approximation with illustrated trapezoids.
4. Simpson's 1/3 approximation with illustrated quadratic segments.
5. Integration error against number of subintervals for both integration methods.
6. Comparative error plot for the two integration methods.

Use logarithmic axes where appropriate to make convergence rates easier to observe.

---

## 6. Project Structure

```text
calculus/
├── central_difference.m
├── composite_trapezoidal.m
├── composite_simpson.m
│
├── examples/
│   ├── central_difference_demo.m
│   ├── trapezoidal_demo.m
│   ├── simpson_demo.m
│   └── integration_comparison.m
│
└── tests/
    ├── test_central_difference.m
    ├── test_composite_trapezoidal.m
    └── test_composite_simpson.m
```

---

## 7. Acceptance Criteria

This section is considered complete when:

1. All three algorithms are implemented independently.
2. Each implementation validates its inputs.
3. Central difference produces accurate derivative estimates for the test functions.
4. The composite trapezoidal rule handles arbitrary positive integer subinterval counts.
5. Composite Simpson's 1/3 rule correctly enforces an even subinterval count.
6. Both integration methods handle reversed and equal bounds correctly.
7. All required test cases pass.
8. The effect of step size and subinterval count is demonstrated.
9. The required plots are generated.
10. Functions and their limitations are documented.

---

## 8. Limitations

The initial implementation will not include:

- Forward and backward difference differentiation.
- Higher-order finite differences.
- Richardson extrapolation.
- Adaptive quadrature.
- Romberg integration.
- Gaussian quadrature.
- Numerical integration of improper integrals.
- Partial differentiation.
- Multiple integration.
- Numerical differentiation of noisy experimental data.

These may be considered for future extensions.

## 9. Reference Implementations

GNU Octave provides built-in numerical integration and differentiation-related functions.

After validating the custom implementations, use suitable built-in functions, such as `quadgk` for numerical integration, as independent references where applicable.

The built-in functions must not replace the algorithms being implemented. Their purpose is to help verify numerical results and provide additional comparisons.

---

*End of Technical Requirements Document*
