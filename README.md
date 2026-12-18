# Numerical Methods Workbench

A collection of 20 numerical algorithms implemented in **GNU Octave**, organised into eight functional sections. Each algorithm is an independent, reusable function with input validation, failure handling, iteration history, spec-driven tests, and demonstration examples with visualisations.

## Table of Contents

- [Overview](#overview)
- [Functional Sections & Algorithms](#functional-sections--algorithms)
- [Project Structure](#project-structure)
- [Requirements](#requirements)
- [Installation & Execution](#installation--execution)
- [Running the Tests](#running-the-tests)
- [Running the Examples](#running-the-examples)
- [Documentation](#documentation)
- [Design Principles](#design-principles)
- [License](#license)

## Overview

The Numerical Methods Workbench provides practical exposure to numerical computing by implementing common mathematical and engineering algorithms from scratch in GNU Octave. Implementations avoid relying on Octave's corresponding built-in algorithms for the primary computation (built-ins are used only as references in tests/examples).

Each function:
- Accepts explicitly defined inputs and returns clearly defined outputs.
- Validates inputs (type, dimension, finiteness, value ranges).
- Detects and reports failure conditions instead of silently returning invalid results.
- Returns an info structure with convergence status, residuals, and iteration history.
- Is supported by spec-driven test cases and a demonstration script with plots.

## Functional Sections & Algorithms

| Section | Algorithms | Count |
|---------|------------|-------|
| Root Finding | Bisection, Newton-Raphson, Secant | 3 |
| Linear Algebra | Gaussian Elimination (partial pivoting), Jacobi, Gauss-Seidel | 3 |
| Numerical Calculus | Central Difference, Composite Trapezoidal, Composite Simpson's 1/3 | 3 |
| Ordinary Differential Equations | Euler, Heun, RK4 | 3 |
| Interpolation & Approximation | Lagrange Interpolation, Cubic Spline | 2 |
| Numerical Optimisation | Golden-Section Search, Gradient Descent | 2 |
| Signal Processing | Discrete Fourier Transform, Moving Average | 2 |
| Frequency-Domain Analysis & Filtering | Radix-2 FFT, Low-Pass Filter | 2 |
| **Total** | | **20** |

## Project Structure

```
numerical-workbench/
├── src/
│   ├── root_finding/          bisection.m, newton_raphson.m, secant.m
│   ├── linear_algebra/        gaussian_elimination.m, jacobi.m, gauss_seidel.m
│   ├── calculus/              central_difference.m, composite_trapezoidal.m, composite_simpson.m
│   ├── ode/                   euler.m, heun.m, rk4.m
│   ├── interpolation/         lagrange_interpolation.m, cubic_spline.m
│   ├── optimisation/          golden_section.m, gradient_descent.m
│   ├── signal_processing/     discrete_fourier_transform.m, moving_average.m
│   └── frequency_analysis/    fast_fourier_transform.m, low_pass_filter.m
├── tests/
│   ├── root_finding/          test_bisection.m, test_newton_raphson.m, test_secant.m
│   ├── linear_algebra/        test_gaussian_elimination.m, test_jacobi.m, test_gauss_seidel.m
│   ├── calculus/              test_central_difference.m, test_composite_trapezoidal.m, test_composite_simpson.m
│   ├── ode/                   test_euler.m, test_heun.m, test_rk4.m
│   ├── interpolation/         test_lagrange.m, test_cubic_spline.m
│   ├── optimisation/          test_golden_section.m, test_gradient_descent.m
│   ├── signal_processing/     test_dft.m, test_moving_average.m
│   ├── frequency_analysis/    test_fft.m, test_low_pass_filter.m
│   ├── run_tests.m            Aggregate test runner for all suites
│   └── helpers/               tf_* assertion helpers
├── examples/
│   ├── root_finding/          bisection_demo.m, newton_raphson_demo.m, secant_demo.m, comparison_demo.m
│   ├── linear_algebra/        gaussian_elimination_demo.m, jacobi_demo.m, gauss_seidel_demo.m, method_comparison.m
│   ├── calculus/              central_difference_demo.m, trapezoidal_demo.m, simpson_demo.m, integration_comparison.m
│   ├── ode/                   euler_demo.m, heun_demo.m, rk4_demo.m, method_comparison.m
│   ├── interpolation/         lagrange_demo.m, clamped_spline_demo.m, natural_spline_demo.m, interpolation_comparison.m
│   ├── optimisation/          golden_section_demo.m, gradient_descent_1d_demo.m, gradient_descent_2d_demo.m, learning_rate_comparison.m
│   ├── signal_processing/     dft_demo.m, moving_average_demo.m
│   └── frequency_analysis/    fft_demo.m, low_pass_filter_demo.m, filter_frequency_response.m
├── docs/
│   ├── PRD.md                 General project requirements
│   └── 1 - Root Finding.md … 8 - Frequency-Domain Analysis and Filtering.md   Section technical requirements
├── results/                   Generated example outputs (gitignored)
├── README.md
└── .gitignore
```

## Requirements

- **GNU Octave** (tested with Octave 10.x). MATLAB is not required.
- No external Octave packages are required.

## Installation & Execution

Clone the repository and add the `src` directory to your Octave path:

```bash
git clone https://github.com/FranklinEkemezie/numerical-workbench.git
cd numerical-workbench
```

Inside Octave:

```octave
addpath(genpath('src'));
```

Then call any function, e.g.:

```octave
[root, info] = bisection(@(x) x.^3 - x - 2, 1, 2);
```

See the function help (`help bisection`) for each algorithm's exact interface.

## Running the Tests

Test suites use the `tf_*` assertion helpers in `tests/helpers/`. Run every suite in one pass from the repository root:

```bash
octave --eval "addpath('tests'); run_tests"
```

`run_tests` (in `tests/run_tests.m`) discovers all `tests/<section>/test_*.m` suites, prints per-case PASS/FAIL results, prints an aggregate summary, and exits non-zero when any suite fails or errors, including syntax errors. It raises an error in that case when called without an output argument, so command-line and CI invocations fail loudly.

Run a single suite directly while developing:

```bash
octave --eval "addpath('tests/root_finding','tests/helpers'); test_bisection"
```

Each suite prints per-case PASS/FAIL results and a final summary with actionable hints for any failures.

## Running the Examples

Each demonstration script adds its section's `src` folder to the path, runs the algorithm, prints results, and saves plots to `results/<section>/`:

```bash
octave examples/root_finding/bisection_demo.m
octave examples/signal_processing/dft_demo.m
octave examples/frequency_analysis/fft_demo.m
```

Generated plots are written under `results/` (gitignored).

## Documentation

- `docs/PRD.md` — general project requirements document.
- `docs/<N> - <Section>.md` — per-section technical requirements (algorithms, math, interfaces, validation, test cases, acceptance criteria).
- Inline help in each `src/*.m` function (`help <function_name>` in Octave).

## Design Principles

- **Modular**: each algorithm is an independent, reusable function.
- **No built-in reliance**: primary computation is implemented from scratch; Octave built-ins are reference-only in tests/examples.
- **Input validation**: invalid types, dimensions, and parameter values raise clear errors.
- **Transparent failures**: non-convergence and numerical failure conditions are reported via `info.converged = false` and a descriptive `info.status`.
- **Observable**: every function returns an iteration history for convergence and error analysis.
- **Tested**: every algorithm has a spec-driven test suite.
- **Visualised**: every section includes demonstration scripts that produce labelled plots.

## License

This project is provided for educational purposes. See the repository for any licensing information.
