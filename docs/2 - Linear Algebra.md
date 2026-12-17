# Technical Requirements Document

## Section 2: Linear Algebra

**Project:** Numerical Methods Workbench  
**Section:** Linear Algebra  
**Target Environment:** GNU Octave  
**Algorithms:** Gaussian Elimination with Partial Pivoting, Jacobi Iterative Method, Gauss-Seidel Iterative Method

---

## 1. Purpose

This section implements three numerical methods for solving systems of linear equations:

$$
A\mathbf{x} = \mathbf{b}
$$

The implementation should demonstrate the differences between direct and iterative solution techniques, including their numerical behaviour, convergence characteristics, accuracy, and computational performance.

## 2. Scope

### 2.1 Algorithms

| Algorithm | Type | Description |
| --- | --- | --- |
| Gaussian Elimination with Partial Pivoting | Direct | Uses row operations to transform the system into upper triangular form, followed by back substitution. |
| Jacobi Iterative Method | Iterative | Computes each new solution component using values from the previous iteration. |
| Gauss-Seidel Iterative Method | Iterative | Uses newly computed components immediately within the current iteration. |

### 2.2 General Requirements

All three algorithms shall:

- Accept a coefficient matrix `A` and right-hand-side vector `b`.
- Validate input dimensions and numerical values.
- Return the computed solution and an information structure.
- Detect invalid or unsuitable inputs.
- Report whether the method successfully obtained a solution.
- Support numerical tolerances where applicable.
- Include test cases and demonstration examples.

The implementation shall support real-valued systems. Complex-valued systems are outside the initial scope.

---

## 3. Common Input and Output Requirements

### 3.1 Input Validation

The following conditions shall be checked:

1. `A` must be a non-empty square matrix.
2. `b` must be a column vector with the same number of rows as `A`.
3. All matrix and vector elements must be finite numerical values.
4. The matrix must not be singular for methods requiring a unique solution.
5. Iterative methods must receive valid initial guesses and iteration settings.

The implementation should handle row-vector input for `b` by either converting it to a column vector or rejecting it consistently. The chosen behaviour must be documented.

### 3.2 Output Structure

Each algorithm shall return:

- `x`: computed solution vector.
- `info`: structure containing relevant execution information.

The information structure should include:

| Field | Description |
| --- | --- |
| `converged` | Whether the algorithm successfully obtained a solution. |
| `iterations` | Number of iterations or elimination steps performed, as applicable. |
| `residual` | Final residual norm, $\lVert A\mathbf{x} - \mathbf{b} \rVert_2$. |
| `status` | Human-readable termination status. |
| `history` | Numerical history useful for analysis and visualisation. |

Fields that do not apply to a particular algorithm may be omitted or assigned documented values.

---

## 4. Algorithm Requirements

### 4.1 Gaussian Elimination with Partial Pivoting

Function interface:

```matlab
[x, info] = gaussian_elimination(A, b)
```

**Objective:**

Solve a system of linear equations using forward elimination and back substitution, incorporating partial pivoting to reduce numerical instability caused by small pivot elements.

**Algorithm requirements:**

1. Accept the coefficient matrix `A` and vector `b`.
2. Create working copies of the inputs so that the original arguments remain unchanged.
3. For each elimination column:
   - Identify the row with the largest absolute entry in the current pivot column, from the current row downward.
   - Swap the selected row with the current pivot row when necessary.
   - Check whether the pivot is sufficiently large to be used.
   - Eliminate the entries below the pivot.
4. Perform back substitution to obtain the solution vector.
5. Calculate the final residual norm.

**Numerical requirements:**

- Use partial pivoting rather than assuming the diagonal elements are suitable pivots.
- Detect singular or numerically singular systems.
- Avoid division by zero or numerically insignificant pivot elements.
- Use a documented numerical threshold for pivot detection.

A scale-aware threshold should be used rather than an arbitrary fixed threshold. For example, the pivot threshold may be based on machine precision and a matrix scale:

$$
\tau = c \, \epsilon_{\text{machine}} \lVert A \rVert_{\infty}
$$

where $c$ is a documented scaling factor.

The implementation should distinguish between a clearly singular system and one that is numerically ill-conditioned. Partial pivoting improves stability but does not guarantee an accurate solution for every ill-conditioned system.

**History requirements:**

Record useful information about the elimination process, including:

- Pivot values.
- Row swaps.
- Elimination factors.
- Intermediate matrix states, where practical.

**Test cases:**

- A system with an exact integer solution.
- A system requiring row swapping.
- A system with a zero diagonal element but a non-zero pivot elsewhere in the column.
- A singular system.
- A nearly singular or ill-conditioned system.
- A system with a single equation and a single unknown.

---

### 4.2 Jacobi Iterative Method

Function interface:

```matlab
[x, info] = jacobi(A, b, x0, options)
```

**Objective:**

Solve a linear system through successive approximations, with every component of the next solution vector calculated using only values from the previous iteration.

**Mathematical formulation:**

Starting with:

$$
A = D + L + U
$$

where $D$ is the diagonal matrix, $L$ the strictly lower triangular component, and $U$ the strictly upper triangular component:

$$
\mathbf{x}^{(k+1)} = D^{-1}\left[\mathbf{b} - (L + U)\mathbf{x}^{(k)}\right]
$$

Component-wise:

$$
x_i^{(k+1)} = \frac{1}{a_{ii}} \left[ b_i - \sum_{j \ne i} a_{ij} x_j^{(k)} \right]
$$

**Algorithm requirements:**

1. Accept `A`, `b`, initial guess `x0`, and an options structure.
2. Verify that no diagonal element is zero or numerically insignificant.
3. Calculate all components of the next solution vector using the previous solution vector.
4. Update the solution only after all new components have been calculated.
5. Calculate the residual and solution change after each iteration.
6. Terminate when the configured convergence condition is satisfied or the maximum iteration count is reached.

**Options structure:**

| Option | Default | Description |
| --- | --- | --- |
| `tol` | $10^{-8}$ | Convergence tolerance. |
| `max_iter` | 100 | Maximum number of iterations. |

**Convergence requirements:**

Use both the residual norm and the change in successive approximations:

$$
r_k = \lVert A\mathbf{x}^{(k)} - \mathbf{b} \rVert_2
$$

$$
\Delta x_k = \lVert \mathbf{x}^{(k)} - \mathbf{x}^{(k-1)} \rVert_2
$$

A successful convergence decision should require the residual to satisfy the tolerance. The solution change should also be recorded as an indicator of stagnation or numerical progress, but a small change alone must not be treated as proof that the system has been solved accurately.

A relative residual may also be reported:

$$
r_{\text{rel}} = \frac{\lVert A\mathbf{x} - \mathbf{b} \rVert_2}{\lVert A \rVert_2 \lVert \mathbf{x} \rVert_2 + \lVert \mathbf{b} \rVert_2}
$$

Handle a zero denominator separately.

**Convergence considerations:**

- Strict diagonal dominance is a sufficient condition for convergence.
- Symmetric positive-definite matrices also provide a useful class of systems for studying convergence.
- Convergence is not guaranteed for every matrix.
- The algorithm should report non-convergence when the maximum iteration count is reached.

**History requirements:**

Record at each iteration:

- Iteration number.
- Current solution vector.
- Residual norm.
- Change in solution vector.

**Test cases:**

- A strictly diagonally dominant system.
- A symmetric positive-definite system.
- A system with a known exact solution.
- A system with a different initial guess.
- A system that does not converge within the configured iteration limit.
- A system containing a zero diagonal element.

---

### 4.3 Gauss-Seidel Iterative Method

Function interface:

```matlab
[x, info] = gauss_seidel(A, b, x0, options)
```

**Objective:**

Solve a linear system iteratively, using newly calculated solution components immediately within the same iteration.

**Mathematical formulation:**

Using the same matrix decomposition:

$$
A = D + L + U
$$

The Gauss-Seidel iteration is:

$$
\mathbf{x}^{(k+1)} = (D + L)^{-1}\left[\mathbf{b} - U\mathbf{x}^{(k)}\right]
$$

Component-wise:

$$
x_i^{(k+1)} = \frac{1}{a_{ii}} \left[ b_i - \sum_{j=1}^{i-1} a_{ij} x_j^{(k+1)} - \sum_{j=i+1}^{n} a_{ij} x_j^{(k)} \right]
$$

**Algorithm requirements:**

1. Accept `A`, `b`, initial guess `x0`, and an options structure.
2. Validate the inputs and diagonal elements.
3. Calculate each new solution component sequentially.
4. Use already updated components immediately.
5. Calculate the residual and solution change after each complete iteration.
6. Terminate when the configured convergence condition is satisfied or the maximum iteration count is reached.

**Options structure:**

Use the same options and defaults as the Jacobi method.

**Convergence requirements:**

Use the same residual-based convergence criteria as the Jacobi method.

Strict diagonal dominance and symmetric positive definiteness are sufficient conditions for convergence. Convergence is not guaranteed for arbitrary matrices.

**History requirements:**

Record the same information as the Jacobi method:

- Iteration number.
- Current solution vector.
- Residual norm.
- Change in solution vector.

**Test cases:**

- Use the same test systems as the Jacobi method wherever applicable.
- Compare the number of iterations required by both methods.
- Compare their final residuals.
- Verify that the Gauss-Seidel implementation uses updated values within the current iteration.

---

## 5. Comparative Analysis

A major objective of this section is to demonstrate the practical differences between the three algorithms.

### 5.1 Common Test Systems

Use common systems with known solutions to compare the algorithms.

Include:

- A small system with an exact solution.
- A strictly diagonally dominant system.
- A symmetric positive-definite system.
- A system requiring row pivoting.
- A system that causes at least one iterative method to fail to converge within the selected iteration limit.

For each applicable system, compare:

| Metric | Gaussian Elimination | Jacobi | Gauss-Seidel |
| --- | --- | --- | --- |
| Computed solution | Yes | Yes | Yes |
| Residual norm | Yes | Yes | Yes |
| Iterations | Elimination steps | Yes | Yes |
| Execution time | Yes | Yes | Yes |
| Convergence behaviour | Not applicable in the iterative sense | Yes | Yes |

### 5.2 Visualisation

Produce the following plots where applicable:

1. Convergence plot: Residual norm against iteration number for Jacobi and Gauss-Seidel.
2. Solution error plot: Error against iteration number, using a known exact solution.
3. Comparative plot: Jacobi and Gauss-Seidel convergence on the same axes.
4. Performance comparison: Execution time and iteration count for selected test systems.

Use a logarithmic vertical axis for residual and error plots where appropriate.

---

## 6. Project Structure

```text
linear_algebra/
├── gaussian_elimination.m
├── jacobi.m
├── gauss_seidel.m
│
├── examples/
│   ├── gaussian_elimination_demo.m
│   ├── jacobi_demo.m
│   ├── gauss_seidel_demo.m
│   └── method_comparison.m
│
└── tests/
    ├── test_gaussian_elimination.m
    ├── test_jacobi.m
    └── test_gauss_seidel.m
```

---

## 7. Acceptance Criteria

This section is considered complete when:

1. All three algorithms are implemented independently.
2. Each implementation validates its inputs.
3. Gaussian elimination performs partial pivoting and back substitution correctly.
4. Jacobi and Gauss-Seidel implement their respective update rules correctly.
5. Iterative methods detect convergence and non-convergence.
6. Singular or unsuitable systems are handled without silently returning invalid results.
7. All required test cases pass.
8. The methods are compared using common test systems.
9. Convergence and performance plots are generated.
10. The functions and their limitations are documented.

---

## 8. Limitations

The initial implementation will not include:

- LU decomposition as a separate algorithm.
- Cholesky decomposition.
- QR decomposition.
- Matrix inversion.
- Eigenvalue and eigenvector algorithms.
- Sparse matrix optimisation.
- Preconditioning.
- Conjugate Gradient or other advanced iterative solvers.
- Complex-valued systems.

These may be considered for future extensions.

## 9. Reference Implementations

GNU Octave provides built-in linear algebra operations and solvers.

After validating the custom implementations, use appropriate built-in functions such as `A \ b` as independent reference solutions.

The built-in solver must not replace the algorithm being implemented. Its purpose is to help verify numerical results and provide a performance comparison.

---

*End of Technical Requirements Document*
