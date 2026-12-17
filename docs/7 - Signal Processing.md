# Technical Requirements Document (TRD)

## Section 7: Signal Processing

## 1. Overview

This section implements two fundamental signal-processing algorithms:

1. Discrete Fourier Transform (DFT)
2. Moving Average Filter

The objective is to implement these algorithms from their mathematical foundations, validate their outputs, and demonstrate their applications in analysing and processing discrete-time signals.

The implementations must be independent of Octave's corresponding built-in algorithms. Built-in functions may be used for validation and performance comparisons.

---

## 2. Functional Requirements

### 2.1 Discrete Fourier Transform (DFT)

**Objective:** Transform a finite discrete-time signal from the time domain into its frequency-domain representation.

#### Mathematical specification

For a discrete signal containing $N$ samples, the DFT is defined as:

$$
X[k] = \sum_{n=0}^{N-1} x[n]\, e^{-j 2\pi k n / N}
$$

where:

- $x[n]$ is the input signal.
- $X[k]$ is the complex frequency-domain representation.
- $N$ is the number of samples.
- $j = \sqrt{-1}$.
- $k = 0, 1, \ldots, N-1$.

The implementation must calculate the transform directly from this definition.

#### Requirements

- Accept a finite, non-empty real-valued signal vector.
- Calculate all $N$ frequency-domain coefficients.
- Return complex-valued frequency-domain results.
- Support both row and column input vectors.
- Preserve the input vector's orientation where practical.
- Provide an optional sampling frequency for frequency-axis generation and visualisation.
- Handle signals with arbitrary sample counts; the DFT must not require a power-of-two input length.

#### Interface

```matlab
[X, info] = discrete_fourier_transform(x, fs)
```

Where:

- `x`: Input signal.
- `fs`: Sampling frequency in Hz.
- `X`: Complex DFT coefficients.
- `info`: Metadata, including sample count, frequency bins, and execution details.

#### Frequency-axis calculation

For a sampling frequency $f_s$:

$$
f_k = \frac{k f_s}{N}
$$

The full frequency axis contains $N$ bins.

For real-valued input signals, the implementation should also support generating a single-sided amplitude spectrum for visualisation.

The amplitude spectrum must be correctly normalised:

$$
A[k] = \frac{|X[k]|}{N}
$$

For a single-sided spectrum, double the amplitudes of the positive-frequency bins, excluding the DC component and the Nyquist component when $N$ is even.

#### Complexity

- Time complexity: $O(N^2)$.
- Space complexity: $O(N)$ for the output, excluding temporary storage.

#### Testing requirements

Test using:

1. Impulse signal.
2. Constant signal.
3. Single-frequency sinusoidal signal.
4. Sum of two sinusoidal signals with different frequencies.
5. Signals with odd and even sample counts.

Verify that:

- The output contains $N$ frequency coefficients.
- Expected frequency components appear at the correct bins.
- The magnitude spectrum is consistent with the input signal.
- Results agree with Octave's built-in `fft()` within numerical tolerance.

---

### 2.2 Moving Average Filter

**Objective:** Implement a digital smoothing filter that reduces short-term fluctuations and high-frequency noise in a sampled signal.

#### Mathematical specification

For a causal moving average filter with a window length $M$:

$$
y[n] = \frac{1}{M} \sum_{k=0}^{M-1} x[n-k]
$$

where:

- $x[n]$ is the input signal.
- $y[n]$ is the filtered output.
- $M$ is the number of samples in the averaging window.

The filter calculates the average of the current sample and the preceding $M-1$ samples.

#### Requirements

- Accept a finite, non-empty real-valued signal vector.
- Accept a positive integer window length $M$.
- Return an output vector with the same number of samples as the input.
- Preserve the input vector's orientation where practical.
- Support window lengths greater than the input signal length.
- Implement the filtering operation directly rather than relying on Octave's built-in filtering functions.

#### Startup behaviour

For samples where fewer than $M$ previous/current samples are available, use the average of the available samples.

For example, with $M = 3$:

$$
y[0] = x[0]
$$

$$
y[1] = \frac{x[0] + x[1]}{2}
$$

$$
y[2] = \frac{x[0] + x[1] + x[2]}{3}
$$

Subsequent outputs use the complete $M$-sample window.

This avoids introducing an artificial zero-padding transient at the beginning of the filtered signal.

#### Interface

```matlab
[y, info] = moving_average(x, M)
```

Where:

- `x`: Input signal.
- `M`: Moving average window length.
- `y`: Filtered signal.
- `info`: Metadata, including window length, filter coefficients, and effective delay.

#### Additional considerations

The moving average filter has a linear-phase response when operating with a complete fixed-length window.

Its group delay is:

$$
\tau_g = \frac{M-1}{2}
$$

samples.

Increasing $M$ generally produces stronger smoothing but also increases signal delay and can suppress useful signal variations.

#### Complexity

- Time complexity: $O(NM)$ for a straightforward direct implementation.
- Space complexity: $O(N)$ for the output.

An optimised running-sum implementation may be explored later, but the initial implementation should prioritise clarity and correctness.

#### Testing requirements

Test using:

1. Constant signal.
2. Impulse signal.
3. Step signal.
4. Sinusoidal signal with added noise.
5. Window length of 1.
6. Window length greater than the input signal length.

Verify that:

- A constant input remains constant.
- A window length of 1 returns the original signal.
- The output length matches the input length.
- Increasing the window length generally produces stronger smoothing.
- Results agree with an independently constructed moving-average reference, accounting for the specified startup behaviour.

#### Visualisation requirements

Plot:

- Original signal.
- Filtered signal.
- Original noisy signal alongside the filtered output.

Use these plots to demonstrate noise reduction and the effect of different window lengths.

---

## 3. Validation and Error Handling

All implementations must validate their inputs before performing calculations.

Reject:

- Empty input signals.
- Non-vector inputs.
- Non-finite signal values.
- Invalid sampling frequencies where a sampling frequency is supplied.
- Invalid moving average window lengths.

Error messages must identify the invalid input and explain the expected condition.

The DFT must accept arbitrary positive signal lengths.

---

## 4. Built-in Function Comparisons

The following Octave functions may be used as reference implementations:

| Custom implementation | Octave reference |
| --- | --- |
| Discrete Fourier Transform | `fft()` |
| Moving Average Filter | `filter()` or an independently constructed reference |

Built-in functions must not replace the custom implementations.

For the moving average filter, ensure the reference calculation reproduces the project's partial-window startup convention before comparing outputs.

---

## 5. Visualisation Requirements

The section should include the following plots:

1. Time-domain representation of a sampled signal.
2. Single-sided amplitude spectrum of a sinusoidal signal.
3. Frequency spectrum of a signal containing multiple frequencies.
4. Original and moving-average-filtered signals.
5. Noisy and smoothed signal comparison.

Plots must include appropriate titles, axis labels, legends, and units where applicable.

---

## 6. Completion Criteria

This section is considered complete when:

- Both algorithms are implemented independently.
- All input-validation requirements are satisfied.
- The DFT agrees with Octave's `fft()` within numerical tolerance.
- The moving average filter produces the expected output and startup behaviour.
- Test cases pass.
- Visualisations demonstrate the algorithms' behaviour.
- Function interfaces and mathematical implementations are documented.
