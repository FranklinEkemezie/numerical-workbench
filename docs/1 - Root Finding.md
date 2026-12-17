# Technical Requirements Document

## Section 01: Root Finding

**Project:** Numerical Methods Workbench  
**Section:** Root Finding  
**Technology:** GNU Octave  
**Algorithms:** Bisection Method, Newton-Raphson Method, Secant Method  
**Version:** 1.0  
**Status:** Draft

---

## 1. Overview

### 1.1 Purpose

This section defines the technical requirements for implementing numerical root-finding algorithms in the Numerical Methods Workbench.

The section shall provide numerical methods for approximating solutions to nonlinear equations of the form:

$$
f(x) = 0
$$

The implementation shall include three root-finding algorithms:

1. Bisection Method
2. Newton-Raphson Method
3. Secant Method

Each algorithm shall be implemented independently as a reusable GNU Octave function.

### 1.2 Objectives

The implementation shall:

- Demonstrate different approaches to solving nonlinear equations.
- Provide configurable convergence criteria.
- Track and report iterative convergence behaviour.
- Estimate numerical errors.
- Handle invalid inputs and failure conditions.
- Allow comparison of convergence rates and computational performance.

## 2. General Requirements

### 2.1 Function Interface

Each algorithm shall accept:

- A function handle representing the equation $f(x) = 0$.
- Initial values appropriate to the selected algorithm.
- A convergence tolerance.
- A maximum iteration count.

The Newton-Raphson implementation shall additionally accept a derivative function handle.

### 2.2 Convergence Criteria

The algorithms shall support configurable convergence criteria.

The following stopping conditions shall be supported where mathematically applicable:

**A. Absolute error in successive approximations**

$$
\left| x_{n+1} - x_n \right| \leq \epsilon_x
$$

**B. Residual error**

$$
\left| f(x_{n+1}) \right| \leq \epsilon_f
$$

The implementation shall allow the user to configure these tolerances independently.

Convergence shall be declared when either configured criterion is satisfied.

The default tolerance values shall be:

- Absolute approximation tolerance: $10^{-8}$
- Function residual tolerance: $10^{-8}$
- Maximum iterations: 100

The default values shall be overridable by the caller.

### 2.3 Output Requirements

Each algorithm shall return:

1. Estimated root.
2. Number of iterations performed.
3. Final function residual.
4. Estimated approximation error, where applicable.
5. Convergence status.
6. Iteration history.

The iteration history shall contain sufficient information to analyse convergence.

At minimum, it shall record:

- Iteration number.
- Current root approximation.
- Function value at the approximation.
- Relevant error estimate.

Algorithm-specific history fields may be included where necessary.

### 2.4 Failure Handling

The implementations shall detect and appropriately handle:

- Invalid function handles.
- Invalid initial values.
- Non-finite function evaluations.
- Invalid tolerance values.
- Non-positive iteration limits.
- Failure to converge within the iteration limit.
- Algorithm-specific mathematical restrictions.

A failure to converge shall not be silently reported as successful completion.

## 3. Algorithm 1: Bisection Method

### 3.1 Description

The Bisection Method is a bracketing root-finding algorithm that repeatedly divides an interval into two halves and retains the half containing a sign change.

It requires a continuous function over the initial interval.

### 3.2 Mathematical Formulation

Given an initial interval:

$$
[a, b]
$$

such that:

$$
f(a) f(b) < 0
$$

The midpoint is calculated as:

$$
c_n = \frac{a_n + b_n}{2}
$$

The interval is updated according to the sign of the function at the midpoint.

If:

$$
f(a_n) f(c_n) < 0
$$

then:

$$
a_{n+1} = a_n, \qquad b_{n+1} = c_n
$$

Otherwise:

$$
a_{n+1} = c_n, \qquad b_{n+1} = b_n
$$

The process continues until a convergence criterion is satisfied.

### 3.3 Function Interface

Proposed function signature:

```matlab
[root, info] = bisection(f, a, b, options)
```

**Inputs:**

| Parameter | Description |
| --- | --- |
| `f` | Function handle |
| `a` | Lower interval boundary |
| `b` | Upper interval boundary |
| `options` | Convergence and iteration configuration |

**Outputs:**

| Output | Description |
| --- | --- |
| `root` | Estimated root |
| `info` | Structure containing convergence information and iteration history |

### 3.4 Functional Requirements

The implementation shall:

- Evaluate the function at both interval boundaries.
- Verify that the initial interval brackets a root.
- Reject intervals where the endpoint function values have the same non-zero sign.
- Handle cases where either endpoint is already a root.
- Calculate successive interval midpoints.
- Update the interval according to the sign of the function.
- Track the interval width and approximation error.
- Stop when an applicable convergence criterion is satisfied.
- Detect non-convergence when the maximum iteration count is reached.

The implementation shall use a numerically safer midpoint calculation where appropriate to avoid unnecessary overflow.

### 3.5 Algorithm-Specific Outputs

The iteration history shall additionally record:

- Lower interval boundary.
- Upper interval boundary.
- Midpoint.
- Interval width.

### 3.6 Validation Requirements

The implementation shall be tested using:

1. A polynomial with a known real root.
2. A transcendental function with a known root.
3. An interval where the root lies exactly at an endpoint.
4. An interval that does not bracket a root.
5. A function with multiple roots, using an interval containing only one sign-changing root.

The implementation shall also be tested to verify that the interval width decreases consistently during iteration.

---

## 4. Algorithm 2: Newton-Raphson Method

### 4.1 Description

The Newton-Raphson Method is an iterative root-finding algorithm that uses the derivative of a function to estimate successive approximations to a root.

It generally exhibits quadratic convergence near a simple root under suitable conditions.

### 4.2 Mathematical Formulation

Given an initial approximation $x_0$, successive approximations are calculated using:

$$
x_{n+1} = x_n - \frac{f(x_n)}{f'(x_n)}
$$

The iteration continues until a convergence criterion is satisfied.

### 4.3 Function Interface

Proposed function signature:

```matlab
[root, info] = newton_raphson(f, df, x0, options)
```

**Inputs:**

| Parameter | Description |
| --- | --- |
| `f` | Function handle |
| `df` | Derivative function handle |
| `x0` | Initial root approximation |
| `options` | Convergence and iteration configuration |

**Outputs:**

| Output | Description |
| --- | --- |
| `root` | Estimated root |
| `info` | Structure containing convergence information and iteration history |

### 4.4 Functional Requirements

The implementation shall:

- Evaluate the function and its derivative at the current approximation.
- Calculate successive approximations using the Newton-Raphson formula.
- Track changes between successive approximations.
- Evaluate the residual at each new approximation.
- Apply the configured convergence criteria.
- Detect cases where the derivative is zero or numerically too close to zero.
- Detect non-finite intermediate calculations.
- Detect divergence or failure to converge within the iteration limit.

The implementation shall not silently divide by zero or continue with invalid numerical values.

The derivative shall initially be supplied explicitly as a function handle. Automatic symbolic or numerical differentiation is outside the scope of this implementation.

### 4.5 Algorithm-Specific Outputs

The iteration history shall additionally record:

- Current approximation.
- Function value.
- Derivative value.
- Successive approximation difference.

### 4.6 Validation Requirements

The implementation shall be tested using:

1. A polynomial with a known simple root.
2. A transcendental function with a known root.
3. An initial approximation close to the root.
4. An initial approximation that causes divergence or poor convergence.
5. A function whose derivative becomes zero at an iteration point.

Testing shall demonstrate the effect of different initial approximations on convergence.

---

## 5. Algorithm 3: Secant Method

### 5.1 Description

The Secant Method is an iterative root-finding algorithm that approximates the derivative of a function using two previous function evaluations.

Unlike Newton-Raphson, it does not require an explicitly supplied derivative.

### 5.2 Mathematical Formulation

Given two initial approximations $x_0$ and $x_1$, successive approximations are calculated using:

$$
x_{n+1} = x_n - f(x_n) \frac{x_n - x_{n-1}}{f(x_n) - f(x_{n-1})}
$$

The iteration continues until a convergence criterion is satisfied.

### 5.3 Function Interface

Proposed function signature:

```matlab
[root, info] = secant(f, x0, x1, options)
```

**Inputs:**

| Parameter | Description |
| --- | --- |
| `f` | Function handle |
| `x0` | First initial approximation |
| `x1` | Second initial approximation |
| `options` | Convergence and iteration configuration |

**Outputs:**

| Output | Description |
| --- | --- |
| `root` | Estimated root |
| `info` | Structure containing convergence information and iteration history |

### 5.4 Functional Requirements

The implementation shall:

- Evaluate the function at both initial approximations.
- Calculate successive approximations using the Secant formula.
- Update the two previous approximations after each iteration.
- Track successive approximation differences.
- Evaluate the residual at each new approximation.
- Apply the configured convergence criteria.
- Detect zero or numerically negligible denominators.
- Detect non-finite intermediate calculations.
- Report non-convergence when the maximum iteration count is reached.

### 5.5 Algorithm-Specific Outputs

The iteration history shall additionally record:

- Previous approximation.
- Current approximation.
- Function values at both approximations.
- New approximation.
- Approximation difference.

### 5.6 Validation Requirements

The implementation shall be tested using:

1. A polynomial with a known root.
2. A transcendental function with a known root.
3. Two initial approximations close to the root.
4. Initial approximations that produce poor convergence.
5. Two initial approximations with equal function values, causing a zero denominator.

Testing shall demonstrate how the choice of initial approximations affects convergence.

---

## 6. Comparative Analysis

The workbench shall include a demonstration that compares the three algorithms using common test functions.

### 6.1 Comparison Parameters

The following properties shall be compared:

- Number of iterations.
- Final approximation.
- Final residual.
- Approximation error.
- Convergence behaviour.
- Computational execution time.

### 6.2 Convergence Visualisation

The demonstration shall provide plots showing:

**A. Approximation convergence**

Plot the estimated root against iteration number.

**B. Error convergence**

Plot the approximation error against iteration number, preferably using a logarithmic vertical axis where appropriate.

**C. Function behaviour**

Plot the test function and indicate the estimated root.

### 6.3 Comparative Test Functions

The following functions are proposed:

1. Polynomial:

$$
f(x) = x^3 - x - 2
$$

2. Transcendental function:

$$
f(x) = e^{-x} - x
$$

3. Trigonometric function:

$$
f(x) = \cos(x) - x
$$

The initial values or intervals shall be selected appropriately for each algorithm.

Where possible, all three algorithms shall be evaluated against the same root and test function to allow meaningful comparison.

## 7. Software Organisation

The root-finding section shall be organised as follows:

```text
root_finding/
│
├── bisection.m
├── newton_raphson.m
├── secant.m
│
├── examples/
│   ├── bisection_demo.m
│   ├── newton_raphson_demo.m
│   ├── secant_demo.m
│   └── comparison_demo.m
│
└── tests/
    ├── test_bisection.m
    ├── test_newton_raphson.m
    └── test_secant.m
```

The implementation shall maintain separation between algorithm functions, demonstration scripts and test scripts.

## 8. Acceptance Criteria

The root-finding section shall be considered complete when:

- All three algorithms have been independently implemented.
- Each algorithm accepts its specified inputs and returns the required outputs.
- Configurable convergence criteria are supported.
- Appropriate input validation and failure handling are implemented.
- All specified validation tests pass.
- Iteration histories are available for analysis.
- Demonstration scripts execute successfully.
- Comparative convergence visualisations are produced.
- Results are verified against known roots or sufficiently accurate reference solutions.
- The implementations are documented and reusable.

## 9. Constraints and Limitations

- GNU Octave shall be the primary implementation environment.
- All three algorithms shall operate on real-valued scalar inputs and return real-valued scalar root approximations.
- Complex root-finding methods are outside the scope of this section.
- The algorithms shall not assume that convergence is guaranteed for arbitrary initial values.
- Newton-Raphson shall require an explicitly supplied derivative.
- Bisection shall require a valid sign-changing interval unless an endpoint is already a root.
- The Secant Method shall not require an initial sign-changing interval.
- Multiple-root isolation and polynomial root enumeration are outside the scope of this section.

---

*End of Technical Requirements Document*
