# Technical Requirements Document

## Section 6: Numerical Optimisation

**Project:** Numerical Methods Workbench  
**Section:** Numerical Optimisation  
**Target Environment:** GNU Octave  
**Algorithms:** Golden-Section Search, Gradient Descent

---

## 1. Purpose

This section implements numerical optimisation algorithms for finding approximate minima of real-valued objective functions.

The implementation should demonstrate how optimisation algorithms search for optimal solutions, how their parameters affect convergence, and how numerical optimisation can be applied to engineering problems.

The initial implementation shall focus on unconstrained and bounded optimisation problems without introducing advanced constraint-handling techniques.

## 2. Scope

### 2.1 Algorithms

| Algorithm | Optimisation Type | Description |
| --- | --- | --- |
| Golden-Section Search | One-dimensional, bounded | Uses successive interval reduction to locate a minimum without requiring derivatives. |
| Gradient Descent | Multivariable, unconstrained | Iteratively updates the solution in the direction opposite to the gradient. |

Both algorithms shall be implemented for minimisation.

Maximisation may be performed by minimising the negative of the objective function, but a separate maximisation interface is not required.

### 2.2 General Requirements

Both algorithms shall:

- Accept an objective function handle.
- Validate numerical inputs and optimisation parameters.
- Return the estimated minimiser and minimum function value.
- Report convergence status and iteration count.
- Record optimisation history.
- Include test cases with known analytical minima.
- Support visualisation of the optimisation process.

---

## 3. Common Input and Output Requirements

### 3.1 Output Structure

Each algorithm shall return:

- `xmin`: estimated minimiser.
- `fmin`: objective function value at the estimated minimiser.
- `info`: structure containing execution information.

The information structure should include:

| Field | Description |
| --- | --- |
| `converged` | Indicates whether the convergence criteria were satisfied. |
| `iterations` | Number of iterations performed. |
| `function_evaluations` | Number of objective function evaluations. |
| `status` | Termination status. |
| `history` | Intermediate optimisation results. |

### 3.2 Input Validation

The implementations shall check:

1. The objective function is a valid function handle.
2. Numerical inputs are finite real values.
3. Optimisation tolerances are positive.
4. Maximum iteration counts are positive integers.
5. Objective function evaluations return finite real scalar values.
6. Initial guesses and search intervals have valid dimensions.

---

## 4. Algorithm Requirements

### 4.1 Golden-Section Search

Function interface:

```matlab
[xmin, fmin, info] = golden_section(f, a, b, options)
```

**Objective:**

Find the approximate minimum of a unimodal function within a specified closed interval without requiring derivative information.

**Mathematical formulation:**

Given:

$$
\min_{x \in [a,b]} f(x)
$$

Define the golden ratio:

$$
\phi = \frac{1 + \sqrt{5}}{2}
$$

The two interior evaluation points are:

$$
x_1 = b - \frac{b-a}{\phi}
$$

$$
x_2 = a + \frac{b-a}{\phi}
$$

Evaluate:

$$
f(x_1), \qquad f(x_2)
$$

If:

$$
f(x_1) < f(x_2)
$$

the minimum is retained in the interval:

$$
[a, x_2]
$$

Otherwise, the retained interval becomes:

$$
[x_1, b]
$$

The process is repeated until the interval is sufficiently small.

**Algorithm requirements:**

1. Accept an objective function, lower bound, upper bound, and options structure.
2. Validate that the lower bound is strictly less than the upper bound.
3. Calculate the two interior evaluation points.
4. Evaluate the objective function at both points.
5. Compare the function values.
6. Discard the portion of the interval that cannot contain the minimum under the unimodality assumption.
7. Reuse the surviving interior point and its function value in the next iteration.
8. Continue until the interval-width tolerance is satisfied or the maximum iteration count is reached.
9. Return the estimated minimiser and its objective function value.

**Options structure:**

| Option | Default | Description |
| --- | --- | --- |
| `tol` | $10^{-8}$ | Absolute interval-width tolerance. |
| `max_iter` | 100 | Maximum number of iterations. |

**Convergence requirements:**

The primary stopping condition shall be:

$$
b_k - a_k \leq \text{tol}
$$

The estimated minimiser may be taken as the midpoint of the final interval:

$$
x_{\min} = \frac{a_k + b_k}{2}
$$

The final objective value shall be evaluated at the returned minimiser.

The algorithm shall report non-convergence if the maximum iteration count is reached before the interval-width condition is satisfied.

**Numerical requirements:**

- The function must be defined and finite throughout the search interval.
- The algorithm assumes the objective function is unimodal on the selected interval.
- The implementation must not claim global optimality when the unimodality assumption has not been established.
- The surviving interior point and its function value should be reused to minimise unnecessary function evaluations.
- Equal function values shall be handled consistently.

**History requirements:**

Record at each iteration:

- Iteration number.
- Current lower and upper bounds.
- Both interior points.
- Both objective function values.
- Current interval width.

**Test cases:**

1. Quadratic function:

$$
f(x) = (x-3)^2 + 2
$$

Expected minimum:

$$
x_{\min} = 3, \qquad f_{\min} = 2
$$

2. Another shifted quadratic:

$$
f(x) = 2(x+2)^2 + 5
$$

Expected minimum:

$$
x_{\min} = -2, \qquad f_{\min} = 5
$$

3. A trigonometric function with a known minimum over a selected unimodal interval.
4. A function with a minimum close to one of the interval boundaries.
5. An interval containing multiple local minima, demonstrating why the unimodality assumption matters.
6. Invalid bounds and non-finite objective evaluations.
7. Maximum iteration limit reached before convergence.

**Visualisation requirements:**

- Plot the objective function over the original search interval.
- Mark the current search interval at selected iterations.
- Show the final estimated minimiser.
- Plot interval width against iteration number.
- Plot objective function value against iteration number.

---

### 4.2 Gradient Descent

Function interface:

```matlab
[xmin, fmin, info] = gradient_descent(f, grad_f, x0, options)
```

**Objective:**

Find a local minimum of a differentiable objective function by repeatedly moving in the direction opposite to its gradient.

The initial implementation shall support both single-variable and multivariable objective functions.

**Mathematical formulation:**

For an objective function:

$$
f : \mathbb{R}^n \rightarrow \mathbb{R}
$$

The gradient is:

$$
\nabla f(\mathbf{x}) =
\begin{bmatrix}
\dfrac{\partial f}{\partial x_1} \\
\dfrac{\partial f}{\partial x_2} \\
\vdots \\
\dfrac{\partial f}{\partial x_n}
\end{bmatrix}
$$

The update rule is:

$$
\mathbf{x}_{k+1} = \mathbf{x}_k - \alpha_k \nabla f(\mathbf{x}_k)
$$

where:

- $\mathbf{x}_k$ is the current solution estimate.
- $\alpha_k$ is the learning rate or step size.
- $\nabla f(\mathbf{x}_k)$ is the gradient at the current estimate.

**Gradient Requirements:**

The initial implementation shall require an explicit gradient function handle.

For example:

```matlab
f = @(x) x(1)^2 + 2*x(2)^2;
grad_f = @(x) [
    2*x(1);
    4*x(2)
];
```

Automatic or numerical gradient calculation is outside the initial scope.

**Algorithm requirements:**

1. Accept the objective function, gradient function, initial guess, and options structure.
2. Validate the inputs.
3. Evaluate the objective function and gradient at the initial guess.
4. Calculate the next solution using the gradient descent update rule.
5. Evaluate the objective function and gradient at the new solution.
6. Continue iterating until the configured convergence condition is satisfied or the maximum iteration count is reached.
7. Return the estimated minimiser, objective value, and execution information.

**Options structure:**

| Option | Default | Description |
| --- | --- | --- |
| `alpha` | 0.01 | Fixed learning rate. |
| `grad_tol` | $10^{-8}$ | Gradient norm tolerance. |
| `max_iter` | 1000 | Maximum number of iterations. |
| `step_tol` | $10^{-12}$ | Solution-change tolerance. |

**Convergence requirements:**

The primary convergence criterion shall be based on the gradient norm:

$$
\lVert \nabla f(\mathbf{x}_k) \rVert_2 \leq \text{grad\_tol}
$$

The solution change shall also be monitored:

$$
\Delta x_k = \lVert \mathbf{x}_{k+1} - \mathbf{x}_k \rVert_2
$$

A small solution change alone must not establish convergence because an unsuitable learning rate or numerical stagnation may produce very small updates without reaching a stationary point.

The implementation should distinguish between:

- Convergence based on gradient norm.
- Stagnation based on small solution change.
- Divergence or non-finite values.
- Maximum iteration limit reached.

**Learning Rate Requirements:**

The initial implementation shall use a fixed learning rate.

The implementation must document that:

- A learning rate that is too large may cause oscillation or divergence.
- A learning rate that is too small may cause very slow convergence.
- A suitable learning rate depends on the objective function and its scaling.

Automatic learning-rate selection and line search are outside the initial scope.

**Numerical requirements:**

- The initial guess must be a finite real vector.
- The gradient must have the same number of components as the optimisation variable.
- The objective function must return a finite real scalar.
- The gradient must return finite real numerical values.
- The algorithm must detect non-finite intermediate values.
- The implementation must support one-dimensional and multidimensional problems.

**History requirements:**

Record at each iteration:

- Iteration number.
- Current solution vector.
- Objective function value.
- Gradient vector.
- Gradient norm.
- Learning rate.
- Change in solution vector.

**Test cases:**

1. One-dimensional quadratic:

$$
f(x) = (x-4)^2
$$

$$
f'(x) = 2(x-4)
$$

Expected minimum:

$$
x_{\min} = 4, \qquad f_{\min} = 0
$$

2. Two-dimensional quadratic:

$$
f(x,y) = x^2 + 2y^2
$$

Expected minimum:

$$
(x_{\min}, y_{\min}) = (0,0)
$$

3. Shifted two-dimensional quadratic:

$$
f(x,y) = (x-2)^2 + 3(y+1)^2
$$

Expected minimum:

$$
(x_{\min}, y_{\min}) = (2,-1)
$$

4. A multivariable quadratic with correlated variables.
5. A function with a poorly conditioned objective landscape.
6. Different initial guesses.
7. Different learning rates.
8. A learning rate that causes divergence or oscillation.
9. Invalid gradient dimensions.
10. Maximum iteration limit reached before convergence.

**Visualisation requirements:**

For one-dimensional functions:

- Plot the objective function.
- Mark successive solution estimates.
- Plot objective function value against iteration number.
- Plot gradient norm against iteration number.

For two-dimensional functions:

- Generate contour plots of the objective function.
- Overlay the optimisation trajectory.
- Mark the initial guess and final estimate.
- Plot objective function value against iteration number.
- Plot gradient norm against iteration number.

---

## 5. Comparative Analysis

### 5.1 Algorithm Comparison

Compare the methods using the following characteristics:

| Characteristic | Golden-Section Search | Gradient Descent |
| --- | --- | --- |
| Problem dimension | One variable | One or more variables |
| Derivative required | No | Yes |
| Search type | Bounded interval | Unconstrained |
| Initial information | Search interval | Initial guess |
| Main convergence indicator | Interval width | Gradient norm |
| Typical limitation | Requires unimodality | Sensitive to learning rate and conditioning |

### 5.2 Test Functions

Use common one-dimensional functions where possible to compare the methods.

Include:

- Quadratic functions.
- Shifted quadratic functions.
- Smooth nonlinear functions.
- Functions with multiple local minima over a wider interval.

For gradient descent, additionally include multivariable quadratic functions.

### 5.3 Performance Metrics

Compare:

- Estimated minimiser.
- Final objective function value.
- Absolute error from the known minimiser.
- Number of iterations.
- Number of objective function evaluations.
- Gradient evaluations, where applicable.
- Execution time.
- Convergence status.

### 5.4 Visualisation

Produce:

1. Golden-section search interval reduction.
2. Golden-section objective value against iteration.
3. Gradient descent trajectory on a two-dimensional contour plot.
4. Gradient descent objective value against iteration.
5. Gradient norm against iteration.
6. Comparison of gradient descent trajectories using different learning rates.

---

## 6. Project Structure

```text
optimisation/
├── golden_section.m
├── gradient_descent.m
│
├── examples/
│   ├── golden_section_demo.m
│   ├── gradient_descent_1d_demo.m
│   ├── gradient_descent_2d_demo.m
│   └── learning_rate_comparison.m
│
└── tests/
    ├── test_golden_section.m
    └── test_gradient_descent.m
```

---

## 7. Acceptance Criteria

This section is considered complete when:

1. Both algorithms are implemented independently.
2. Both implementations validate their inputs.
3. Golden-section search correctly reduces its search interval.
4. Gradient descent correctly calculates and applies gradient updates.
5. Both methods return the estimated minimiser and objective value.
6. Convergence and failure conditions are reported accurately.
7. All required test cases pass.
8. The effects of initial conditions and learning rates are demonstrated.
9. Required visualisations are generated.
10. Functions and their limitations are documented.

---

## 8. Limitations

The initial implementation will not include:

- Newton's Optimisation Method.
- Quasi-Newton methods such as BFGS.
- Conjugate Gradient Optimisation.
- Nelder-Mead Simplex.
- Adaptive gradient methods such as Adam.
- Momentum-based gradient descent.
- Stochastic Gradient Descent.
- Line-search algorithms.
- Constrained optimisation.
- Linear or quadratic programming.
- Genetic algorithms.
- Multi-objective optimisation.

These may be considered for future extensions.

## 9. Reference Implementations

GNU Octave provides optimisation functions through its core functions and packages.

After validating the custom implementations, use suitable built-in functions such as `fminbnd` for bounded one-dimensional minimisation and `fminunc` where available for unconstrained optimisation.

The built-in functions must not replace the algorithms being implemented. Their purpose is to verify numerical results and provide additional comparisons.

---

*End of Technical Requirements Document*
