# Technical Requirements Document

## Section 5: Interpolation and Approximation

**Project:** Numerical Methods Workbench  
**Section:** Interpolation and Approximation  
**Target Environment:** GNU Octave  
**Algorithms:** Lagrange Polynomial Interpolation, Cubic Spline Interpolation

---

## 1. Purpose

This section implements numerical interpolation methods for estimating unknown function values from a set of known data points.

The implementation should demonstrate polynomial interpolation, piecewise polynomial interpolation, interpolation accuracy, and the numerical behaviour of different interpolation approaches.

The methods shall work with both analytically generated data and experimentally sampled data.

## 2. Scope

### 2.1 Algorithms

| Algorithm | Description |
| --- | --- |
| Lagrange Polynomial Interpolation | Constructs a polynomial passing through all supplied data points using Lagrange basis polynomials. |
| Cubic Spline Interpolation | Constructs piecewise cubic polynomials that interpolate the supplied data while satisfying specified continuity and boundary conditions. |

### 2.2 General Requirements

Both algorithms shall:

- Accept a set of known data points.
- Validate the input data.
- Evaluate the interpolated function at one or more query points.
- Support scalar and vector-valued query points.
- Return interpolation results and relevant execution information.
- Include tests using functions with known analytical expressions.
- Support visualisation of the original data and interpolated curve.

The initial implementation shall support real-valued independent and dependent variables.

---

## 3. Common Input and Output Requirements

### 3.1 Input Interface

Both algorithms shall use the following interface:

```matlab
[yq, info] = lagrange_interpolation(x, y, xq)
[yq, info] = cubic_spline(x, y, xq, boundary)
```

Where:

| Argument | Description |
| --- | --- |
| `x` | Vector containing known independent-variable values. |
| `y` | Vector containing corresponding dependent-variable values. |
| `xq` | Scalar or vector containing query points. |
| `boundary` | Boundary condition specification for cubic spline interpolation. |
| `yq` | Interpolated values at the query points. |
| `info` | Structure containing method-specific information. |

The input vectors `x` and `y` must have the same number of elements.

The implementation shall internally use column vectors for consistent processing.

### 3.2 Input Validation

The following conditions shall be checked:

1. `x` and `y` must be non-empty numerical vectors.
2. Both vectors must contain finite real values.
3. `x` and `y` must have the same number of elements.
4. At least two data points must be provided.
5. The independent-variable values in `x` must be distinct.
6. Cubic spline interpolation requires at least two data points.
7. Query points must contain finite real values.

The data points shall be sorted in ascending order of `x`, with corresponding `y` values reordered consistently.

Alternatively, the implementation may reject unsorted input. The chosen behaviour must be consistent and documented.

### 3.3 Output Requirements

The information structure should include:

| Field | Description |
| --- | --- |
| `method` | Name of the interpolation method. |
| `data_points` | Number of supplied data points. |
| `query_points` | Number of query points evaluated. |
| `status` | Execution status. |
| `coefficients` | Interpolation coefficients, where applicable. |
| `extrapolated` | Indicates whether any query point lies outside the supplied data interval. |

Method-specific information may be added where appropriate.

---

## 4. Algorithm Requirements

### 4.1 Lagrange Polynomial Interpolation

Function interface:

```matlab
[yq, info] = lagrange_interpolation(x, y, xq)
```

**Objective:**

Construct a polynomial that passes through all supplied data points and evaluate it at specified query points.

**Mathematical formulation:**

Given $n + 1$ distinct data points:

$$
(x_0, y_0), (x_1, y_1), \ldots, (x_n, y_n)
$$

The Lagrange interpolation polynomial is:

$$
P_n(x) = \sum_{i=0}^{n} y_i L_i(x)
$$

where the Lagrange basis polynomial is:

$$
L_i(x) = \prod_{\substack{j=0\\j \ne i}}^{n} \frac{x - x_j}{x_i - x_j}
$$

Each basis polynomial satisfies:

$$
L_i(x_j) =
\begin{cases}
1 & i = j \\
0 & i \ne j
\end{cases}
$$

Consequently, the interpolation polynomial passes through every supplied data point.

**Algorithm requirements:**

1. Accept and validate the data points and query points.
2. Ensure that all independent-variable values are distinct.
3. Initialise the interpolated result.
4. For each data point:
   - Calculate its corresponding Lagrange basis polynomial at each query point.
   - Multiply the basis polynomial by the corresponding dependent-variable value.
   - Accumulate the contribution to the final result.
5. Return the interpolated values and information structure.

**Numerical requirements:**

- The implementation must handle scalar and vector query points.
- The original data points must be reproduced, subject to floating-point accuracy.
- Duplicate independent-variable values must be rejected.
- Extrapolation outside the supplied data interval may be permitted, but the output must identify extrapolated query points.
- The implementation must detect non-finite results.

The interpolation polynomial is unique for distinct data points.

However, high-degree polynomial interpolation can exhibit numerical instability and oscillations, particularly for equally spaced data points. This behaviour should be demonstrated rather than hidden.

**Coefficient requirements:**

The implementation should expose the polynomial coefficients where practical.

The direct Lagrange evaluation algorithm does not need to construct an expanded polynomial in the standard power basis. If coefficients are returned, their representation must be clearly documented.

**Test cases:**

1. Linear data:

$$
y = 2x + 3
$$

2. Quadratic data:

$$
y = x^2 - 2x + 1
$$

3. Cubic data:

$$
y = x^3 - 2x^2 + x + 1
$$

4. A trigonometric function sampled at selected points.
5. Query points coinciding with original data points.
6. Multiple query points.
7. Duplicate independent-variable values.
8. Extrapolation outside the supplied interval.

For polynomial test cases of degree $n$ or lower, interpolation using at least $n + 1$ distinct data points should reproduce the polynomial within floating-point accuracy.

**Visualisation requirements:**

- Plot the original data points.
- Plot the interpolating polynomial.
- Show the original analytical function where available.
- Highlight extrapolated regions where applicable.
- Plot interpolation error against the query points for functions with known analytical expressions.

---

### 4.2 Cubic Spline Interpolation

Function interface:

```matlab
[yq, info] = cubic_spline(x, y, xq, boundary)
```

**Objective:**

Construct piecewise cubic polynomials that pass through all supplied data points while maintaining the required continuity conditions between adjacent polynomial segments.

**Mathematical formulation:**

For each interval:

$$
[x_i, x_{i+1}]
$$

Construct a cubic polynomial:

$$
S_i(x) = a_i + b_i(x - x_i) + c_i(x - x_i)^2 + d_i(x - x_i)^3
$$

The spline shall satisfy the interpolation conditions:

$$
S_i(x_i) = y_i
$$

$$
S_i(x_{i+1}) = y_{i+1}
$$

At interior knots, the adjacent cubic segments shall satisfy continuity of the function and its first two derivatives:

$$
S_{i-1}(x_i) = S_i(x_i)
$$

$$
S'_{i-1}(x_i) = S'_i(x_i)
$$

$$
S''_{i-1}(x_i) = S''_i(x_i)
$$

These conditions ensure that the resulting spline is twice continuously differentiable.

**Boundary Conditions**

The initial implementation shall support two boundary conditions:

1. **Natural spline**

The second derivatives at both endpoints are zero:

$$
S''(x_0) = 0
$$

$$
S''(x_n) = 0
$$

2. **Clamped spline**

The first derivatives at both endpoints are specified:

$$
S'(x_0) = m_0
$$

$$
S'(x_n) = m_n
$$

The user shall supply the endpoint derivatives when selecting the clamped condition.

**Boundary interface:**

For a natural spline:

```matlab
[yq, info] = cubic_spline(x, y, xq, "natural")
```

For a clamped spline:

```matlab
boundary.type = "clamped";
boundary.left_slope = m0;
boundary.right_slope = mn;

[yq, info] = cubic_spline(x, y, xq, boundary)
```

**Algorithm requirements:**

1. Accept and validate the data points and boundary condition.
2. Calculate the interval widths:

$$
h_i = x_{i+1} - x_i
$$

3. Formulate the system of equations required to determine the spline coefficients or knot second derivatives.
4. Apply the selected boundary conditions.
5. Solve the resulting system.
6. Calculate the cubic coefficients for every interval.
7. Evaluate the appropriate cubic polynomial at each query point.
8. Return the interpolated values and spline information.

The implementation may use a tridiagonal system solver or another appropriate linear-system solution technique.

It must not rely on Octave's built-in spline interpolation function as the primary implementation.

**Numerical requirements:**

- The independent-variable values must be strictly increasing after preprocessing.
- At least two data points must be supplied.
- The natural spline must satisfy zero second derivatives at both endpoints.
- The clamped spline must satisfy the supplied endpoint slopes.
- Adjacent spline segments must satisfy continuity of the function and its first two derivatives.
- Every original data point must be reproduced within floating-point accuracy.
- Query points outside the interpolation interval shall be identified as extrapolated points.

**Coefficient requirements:**

For each interval, return the coefficients:

$$
[a_i, b_i, c_i, d_i]
$$

The coefficients shall correspond to the local polynomial representation:

$$
S_i(x) = a_i + b_i(x - x_i) + c_i(x - x_i)^2 + d_i(x - x_i)^3
$$

This representation must be documented clearly.

**History requirements:**

Record:

- Interval widths.
- Computed spline coefficients.
- Boundary condition used.
- Knot second derivatives, where applicable.
- Number of spline segments.

**Test cases:**

1. Two data points, producing a single cubic segment.
2. Linear data.
3. Quadratic data.
4. Cubic data with known endpoint derivatives, using a clamped spline.
5. Natural spline with known endpoint second-derivative conditions.
6. Multiple data points with uneven spacing.
7. Query points exactly at the original knots.
8. Query points between knots.
9. Extrapolation outside the interpolation interval.
10. Invalid boundary conditions and duplicate data points.

For a clamped spline, a cubic polynomial should be reproduced to floating-point accuracy when its exact endpoint derivatives are supplied.

A natural spline is not guaranteed to reproduce an arbitrary cubic polynomial because its endpoint second derivatives may not be zero.

**Visualisation requirements:**

- Plot the original data points.
- Plot the complete piecewise cubic spline.
- Show individual spline segments where useful.
- Highlight the boundary conditions.
- Compare natural and clamped splines on the same dataset.
- Plot interpolation error against query points where an analytical reference function is available.

---

## 5. Comparative Analysis

A major objective of this section is to investigate the differences between global polynomial interpolation and piecewise cubic interpolation.

### 5.1 Common Test Datasets

Use identical datasets to compare both methods.

Include:

- Linear data.
- Quadratic data.
- Cubic data.
- Samples from a trigonometric function.
- Unevenly spaced data.
- A dataset with a relatively large number of points.

### 5.2 Comparison Metrics

Compare the methods using:

| Metric | Lagrange | Cubic Spline |
| --- | --- | --- |
| Interpolation at supplied points | Yes | Yes |
| Interpolated values | Yes | Yes |
| Maximum absolute error | Yes | Yes |
| Mean absolute error | Yes | Yes |
| Extrapolation behaviour | Yes | Yes |
| Execution time | Yes | Yes |
| Coefficients | Global polynomial representation, if provided | Coefficients per interval |

For functions with known analytical expressions, calculate:

$$
E(x) = \left| f(x) - P(x) \right|
$$

or, for spline interpolation:

$$
E(x) = \left| f(x) - S(x) \right|
$$

### 5.3 Visualisation

Produce the following plots:

1. Original data points and Lagrange interpolating polynomial.
2. Original data points and natural cubic spline.
3. Original data points and clamped cubic spline.
4. Comparison of Lagrange and spline interpolation on the same dataset.
5. Absolute interpolation error for both methods.
6. Comparison of natural and clamped spline boundary conditions.

The visualisations should demonstrate how interpolation behaviour changes with data-point distribution and boundary conditions.

---

## 6. Project Structure

```text
interpolation/
├── lagrange_interpolation.m
├── cubic_spline.m
│
├── examples/
│   ├── lagrange_demo.m
│   ├── natural_spline_demo.m
│   ├── clamped_spline_demo.m
│   └── interpolation_comparison.m
│
└── tests/
    ├── test_lagrange.m
    └── test_cubic_spline.m
```

---

## 7. Acceptance Criteria

This section is considered complete when:

1. Both algorithms are implemented independently.
2. Both methods validate their inputs.
3. Lagrange interpolation correctly constructs and evaluates the interpolation polynomial.
4. Cubic spline interpolation correctly constructs piecewise cubic polynomials.
5. Natural and clamped boundary conditions are supported.
6. The spline satisfies interpolation and continuity conditions.
7. All required test cases pass.
8. Interpolation errors are calculated and visualised.
9. The methods are compared using common datasets.
10. Functions and their limitations are documented.

---

## 8. Limitations

The initial implementation will not include:

- Newton's Divided Difference Interpolation.
- Hermite Interpolation.
- Barycentric Lagrange Interpolation.
- Cubic Hermite Splines.
- B-splines.
- Bézier curves.
- Least-squares polynomial fitting.
- Regression analysis.
- Multidimensional interpolation.
- Scattered-data interpolation.
- Adaptive knot selection.

These may be considered for future extensions.

## 9. Reference Implementations

GNU Octave provides built-in interpolation functions, including `interp1`.

After validating the custom implementations, use appropriate built-in interpolation options as independent references.

For example, `interp1` supports spline interpolation and other interpolation schemes. The exact correspondence between its spline options and the custom boundary-condition implementation must be checked before treating the results as equivalent.

The built-in functions must not replace the algorithms being implemented. Their purpose is to help verify numerical results and provide additional comparisons.

---

*End of Technical Requirements Document*
