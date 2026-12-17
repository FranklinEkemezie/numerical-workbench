# Technical Requirements Document

## Section 4: Ordinary Differential Equations (ODEs)

**Project:** Numerical Methods Workbench  
**Section:** Ordinary Differential Equations  
**Target Environment:** GNU Octave  
**Algorithms:** Euler's Method, Heun's Method, Classical Fourth-Order Runge-Kutta (RK4)

---

## 1. Purpose

This section implements numerical methods for solving ordinary differential equations with specified initial conditions.

The implementation should demonstrate how numerical integration advances a solution over time, how different numerical methods approximate the solution, and how step size influences accuracy and stability.

The section shall support both individual first-order ODEs and systems of coupled first-order ODEs.

## 2. Scope

### 2.1 Algorithms

| Algorithm | Order of Accuracy | Description |
| --- | --- | --- |
| Euler's Method | First order | Uses the derivative at the beginning of each step to estimate the next solution. |
| Heun's Method | Second order | Uses an initial prediction and an averaged derivative to correct the prediction. |
| Classical RK4 | Fourth order | Uses four derivative evaluations per step to produce a higher-accuracy estimate. |

The accuracy orders refer to global truncation error for sufficiently smooth problems.

### 2.2 Problem Formulation

The solvers shall support initial-value problems of the form:

$$
\frac{dy}{dt} = f(t, y)
$$

subject to:

$$
y(t_0) = y_0
$$

For a system of equations:

$$
\begin{aligned}
\frac{dy_1}{dt} &= f_1(t, y_1, y_2, \ldots, y_m) \\
\frac{dy_2}{dt} &= f_2(t, y_1, y_2, \ldots, y_m) \\
&\;\;\vdots \\
\frac{dy_m}{dt} &= f_m(t, y_1, y_2, \ldots, y_m)
\end{aligned}
$$

The state vector is:

$$
\mathbf{y} =
\begin{bmatrix}
y_1 \\
y_2 \\
\vdots \\
y_m
\end{bmatrix}
$$

The function handle must return the derivatives corresponding to every state variable.

### 2.3 General Requirements

All three algorithms shall:

- Accept a function handle representing the differential equation.
- Accept an integration interval and initial condition.
- Support scalar and vector-valued state variables.
- Use a fixed number of equally spaced integration steps.
- Return the time points and corresponding numerical solutions.
- Validate inputs and function evaluations.
- Record useful intermediate information for analysis.
- Include test cases with known analytical solutions.

Adaptive step-size control is outside the scope of this section.

---

## 3. Common Input and Output Requirements

### 3.1 Function Interface

All three methods shall use a consistent interface:

```matlab
[t, Y, info] = euler(f, tspan, y0, n)
[t, Y, info] = heun(f, tspan, y0, n)
[t, Y, info] = rk4(f, tspan, y0, n)
```

Where:

| Argument | Description |
| --- | --- |
| `f` | Function handle defining the differential equation. |
| `tspan` | Two-element vector containing the initial and final times: `[t0, tf]`. |
| `y0` | Initial condition; scalar or vector. |
| `n` | Number of integration steps. |
| `t` | Column vector containing the computed time points. |
| `Y` | Matrix containing the numerical solution at each time point. |
| `info` | Structure containing execution information and numerical history. |

### 3.2 Step Size

The integration interval shall be divided into $n$ equally spaced steps.

$$
h = \frac{t_f - t_0}{n}
$$

The time points are:

$$
t_i = t_0 + ih, \qquad i = 0, 1, \ldots, n
$$

The method shall support forward and backward integration.

The number of time points must be exactly $n + 1$.

### 3.3 Input Validation

The following conditions shall be checked:

1. `f` must be a valid function handle.
2. `tspan` must contain exactly two finite real values.
3. The initial and final times must be different.
4. `y0` must contain finite real numerical values.
5. `n` must be a positive integer.
6. The derivative function must return the same number of state components as `y0`.
7. Derivative evaluations must produce finite numerical values.

The implementation shall consistently represent the state internally as a column vector.

If the user supplies a row vector for `y0`, it may be converted to a column vector.

The derivative function's output shall also be normalised to a column vector after checking its dimensions.

### 3.4 Output Requirements

The output matrix `Y` shall have the following structure:

- Each row represents one time point.
- Each column represents one state variable.

For a scalar ODE, `Y` will contain one column.

For a system with three state variables, `Y` will contain three columns.

The `info` structure should contain:

| Field | Description |
| --- | --- |
| `method` | Name of the numerical method. |
| `step_size` | Integration step size. |
| `steps` | Number of integration steps. |
| `evaluations` | Total number of derivative evaluations. |
| `status` | Execution status. |
| `history` | Intermediate numerical information. |

---

## 4. Algorithm Requirements

### 4.1 Euler's Method

Function interface:

```matlab
[t, Y, info] = euler(f, tspan, y0, n)
```

**Objective:**

Approximate the solution of an initial-value problem by advancing the current solution using the derivative evaluated at the beginning of each integration step.

**Mathematical formulation:**

Given:

$$
\frac{dy}{dt} = f(t, y)
$$

The Euler update formula is:

$$
y_{k+1} = y_k + h\, f(t_k, y_k)
$$

For a system of equations:

$$
\mathbf{y}_{k+1} = \mathbf{y}_k + h\, f(t_k, \mathbf{y}_k)
$$

**Algorithm requirements:**

1. Accept and validate the inputs.
2. Calculate the integration step size.
3. Generate the time vector.
4. Initialise the solution using `y0`.
5. At each integration step:
   - Evaluate the derivative at the current time and state.
   - Calculate the next state using the Euler update formula.
   - Store the resulting state.
6. Return the time vector, solution matrix, and information structure.

**Numerical requirements:**

- The method must correctly handle scalar and vector-valued ODEs.
- Each iteration must use the derivative evaluated at the beginning of the current step.
- The solution must be stored at every integration point.
- Non-finite intermediate results must be detected and reported.

The global truncation error is:

$$
E = O(h)
$$

The local truncation error per step is:

$$
E_{\text{local}} = O(h^2)
$$

**History requirements:**

Record:

- Current time.
- Current state.
- Derivative at the current state.
- Next computed state.

**Test cases:**

1. Exponential growth:

$$
\frac{dy}{dt} = y, \qquad y(0) = 1
$$

Analytical solution:

$$
y(t) = e^t
$$

2. Exponential decay:

$$
\frac{dy}{dt} = -2y, \qquad y(0) = 1
$$

Analytical solution:

$$
y(t) = e^{-2t}
$$

3. Constant derivative:

$$
\frac{dy}{dt} = 3, \qquad y(0) = 2
$$

4. A system of coupled first-order equations.
5. Forward and backward integration.
6. Invalid inputs and non-finite derivative evaluations.

---

### 4.2 Heun's Method (Improved Euler)

Function interface:

```matlab
[t, Y, info] = heun(f, tspan, y0, n)
```

**Objective:**

Approximate the solution of an initial-value problem using a predictor-corrector approach.

The method first predicts the next state using Euler's method, then corrects that prediction using the average of the derivatives at the beginning and predicted end of the step.

**Mathematical formulation:**

First, calculate the initial derivative:

$$
k_1 = f(t_k, y_k)
$$

Predict the next state:

$$
y^* = y_k + h k_1
$$

Evaluate the derivative at the predicted state:

$$
k_2 = f(t_k + h, y^*)
$$

Correct the predicted state:

$$
y_{k+1} = y_k + \frac{h}{2}(k_1 + k_2)
$$

For a system of equations, the same operations are performed using state vectors.

**Algorithm requirements:**

1. Accept and validate the inputs.
2. Calculate the integration step size and time vector.
3. Initialise the solution using `y0`.
4. At each integration step:
   - Evaluate the derivative at the current state.
   - Use the Euler formula to predict the next state.
   - Evaluate the derivative at the predicted state.
   - Calculate the corrected state using the average derivative.
   - Store the corrected state.
5. Return the time vector, solution matrix, and information structure.

**Numerical requirements:**

- The predicted state must be calculated before the second derivative evaluation.
- The second derivative must be evaluated at the predicted time and state.
- The corrected state must use the average of both derivatives.
- The method must support scalar and vector-valued ODEs.
- Non-finite intermediate results must be detected and reported.

The global truncation error is:

$$
E = O(h^2)
$$

The local truncation error per step is:

$$
E_{\text{local}} = O(h^3)
$$

**History requirements:**

Record:

- Current time.
- Current state.
- First derivative, $k_1$.
- Predicted state.
- Second derivative, $k_2$.
- Corrected state.

**Test cases:**

Use the same analytical test problems as Euler's method.

Additionally:

- Verify that the predictor uses the Euler update.
- Verify that the corrector uses the average of the two derivatives.
- Compare the numerical errors against Euler's method using identical integration intervals and step counts.

---

### 4.3 Classical Fourth-Order Runge-Kutta (RK4)

Function interface:

```matlab
[t, Y, info] = rk4(f, tspan, y0, n)
```

**Objective:**

Approximate the solution of an initial-value problem using four derivative evaluations per integration step.

The method combines estimates of the derivative at the beginning, two intermediate points, and the end of each step.

**Mathematical formulation:**

Calculate the first stage:

$$
k_1 = f(t_k, y_k)
$$

Calculate the second stage:

$$
k_2 = f\left(t_k + \frac{h}{2}, y_k + \frac{h}{2}k_1\right)
$$

Calculate the third stage:

$$
k_3 = f\left(t_k + \frac{h}{2}, y_k + \frac{h}{2}k_2\right)
$$

Calculate the fourth stage:

$$
k_4 = f(t_k + h, y_k + h k_3)
$$

Update the solution:

$$
y_{k+1} = y_k + \frac{h}{6}(k_1 + 2k_2 + 2k_3 + k_4)
$$

For systems of equations, all stage calculations shall operate on state vectors.

**Algorithm requirements:**

1. Accept and validate the inputs.
2. Calculate the integration step size and time vector.
3. Initialise the solution using `y0`.
4. At each integration step:
   - Calculate $k_1$.
   - Calculate $k_2$ using the first stage.
   - Calculate $k_3$ using the second stage.
   - Calculate $k_4$ using the third stage.
   - Combine the four stages using the RK4 weighted average.
   - Store the resulting state.
5. Return the time vector, solution matrix, and information structure.

**Numerical requirements:**

- The four derivative stages must be calculated in the correct sequence.
- Intermediate state estimates must use the appropriate preceding stage.
- The final update must use weights $(1, 2, 2, 1)$.
- The method must support scalar and vector-valued ODEs.
- Non-finite intermediate results must be detected and reported.

The global truncation error is:

$$
E = O(h^4)
$$

The local truncation error per step is:

$$
E_{\text{local}} = O(h^5)
$$

**History requirements:**

Record:

- Current time.
- Current state.
- All four derivative stages.
- Next computed state.

**Test cases:**

Use the same analytical test problems as Euler's and Heun's methods.

Additionally:

- Verify the four stage calculations independently.
- Compare the numerical errors of all three methods.
- Investigate the effect of reducing the step size.

---

## 5. Comparative Analysis

A major objective of this section is to investigate the accuracy and computational behaviour of the three methods.

### 5.1 Common Test Problems

Use the same test problems for all three methods.

At minimum, include:

1. Exponential growth.
2. Exponential decay.
3. A constant derivative.
4. A system of coupled first-order ODEs.

For problems with known analytical solutions, calculate the numerical error at each time point.

### 5.2 Accuracy Comparison

Compare the methods using:

| Metric | Euler | Heun | RK4 |
| --- | --- | --- | --- |
| Numerical solution | Yes | Yes | Yes |
| Absolute error | Yes | Yes | Yes |
| Relative error | Yes | Yes | Yes |
| Function evaluations | Yes | Yes | Yes |
| Execution time | Yes | Yes | Yes |
| Global error order | 1 | 2 | 4 |

For a sufficiently smooth problem, investigate the expected global error behaviour:

$$
E_{\text{Euler}} = O(h)
$$

$$
E_{\text{Heun}} = O(h^2)
$$

$$
E_{\text{RK4}} = O(h^4)
$$

### 5.3 Visualisation

Produce the following plots:

1. Numerical solution against the analytical solution.
2. Comparison of all three numerical solutions on the same axes.
3. Absolute error against time.
4. Final absolute error against step size.
5. Error convergence plot using logarithmic axes.

The convergence plot should help demonstrate the different orders of accuracy.

### 5.4 Performance Analysis

Compare the computational cost of the methods using:

- Number of integration steps.
- Number of derivative evaluations.
- Execution time.
- Final numerical error.

The expected derivative evaluation counts for $n$ integration steps are:

| Method | Evaluations per step | Total evaluations |
| --- | --- | --- |
| Euler | 1 | $n$ |
| Heun | 2 | $2n$ |
| RK4 | 4 | $4n$ |

Execution time should be measured over sufficiently large or repeated workloads to reduce the influence of timing noise.

---

## 6. Project Structure

```text
ode/
├── euler.m
├── heun.m
├── rk4.m
│
├── examples/
│   ├── euler_demo.m
│   ├── heun_demo.m
│   ├── rk4_demo.m
│   └── method_comparison.m
│
└── tests/
    ├── test_euler.m
    ├── test_heun.m
    └── test_rk4.m
```

---

## 7. Acceptance Criteria

This section is considered complete when:

1. All three algorithms are implemented independently.
2. Each implementation validates its inputs.
3. All methods support scalar and vector-valued initial-value problems.
4. The time vector and solution matrix have the required dimensions.
5. Euler, Heun, and RK4 follow their respective mathematical update formulas.
6. Invalid and non-finite function evaluations are handled appropriately.
7. All required test cases pass.
8. The methods are compared using common test problems.
9. Accuracy and convergence plots are generated.
10. Function evaluation counts and execution times are compared.
11. Functions and their limitations are documented.

---

## 8. Limitations

The initial implementation will not include:

- Adaptive step-size control.
- Embedded Runge-Kutta methods.
- Implicit Euler methods.
- Backward differentiation formulas.
- Stiff ODE solvers.
- Multistep methods such as Adams-Bashforth and Adams-Moulton.
- Boundary-value problem solvers.
- Differential-algebraic equation solvers.
- Partial differential equation solvers.
- Event detection and event handling.

These may be considered for future extensions.

## 9. Reference Implementations

GNU Octave provides built-in ODE solvers.

After validating the custom implementations, use `ode45` as an independent reference solver for suitable non-stiff problems.

The built-in solver must not replace the algorithms being implemented. Its purpose is to help verify numerical results and demonstrate the difference between fixed-step methods and adaptive numerical solvers.

---

*End of Technical Requirements Document*
