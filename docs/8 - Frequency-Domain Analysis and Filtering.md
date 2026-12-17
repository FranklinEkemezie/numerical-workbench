# Technical Requirements Document (TRD)

## Section 8: Frequency-Domain Analysis and Filtering

## 1. Overview

This section implements two algorithms:

1. Fast Fourier Transform (FFT).
2. First-Order Digital Low-Pass Filter.

The objective is to implement an efficient frequency-domain transformation algorithm and a digital low-pass filter, investigate their mathematical properties, and demonstrate their applications in signal analysis and filtering.

The implementations must be developed independently of Octave's corresponding built-in algorithms. Built-in functions may be used for validation and performance comparisons.

---

## 2. Functional Requirements

### 2.1 Fast Fourier Transform (FFT)

**Objective:** Implement an efficient algorithm for computing the Discrete Fourier Transform (DFT).

The FFT must produce the same mathematical result as the DFT while reducing computational complexity.

#### Algorithm specification

Implement the radix-2 Cooley-Tukey FFT algorithm.

The implementation must use the decomposition of a signal into even-indexed and odd-indexed samples.

For an $N$-point signal, where $N$ is a power of two:

$$
X[k] = E[k] + W_N^k O[k]
$$

$$
X[k + N/2] = E[k] - W_N^k O[k]
$$

where:

$$
W_N^k = e^{-j 2\pi k / N}
$$

and:

- $E[k]$ is the DFT of the even-indexed samples.
- $O[k]$ is the DFT of the odd-indexed samples.
- $W_N^k$ is the twiddle factor.

The implementation may use a recursive or iterative radix-2 structure, provided the mathematical decomposition is implemented explicitly.

#### Requirements

- Accept finite, non-empty real-valued signal vectors.
- Require the number of samples to be a power of two.
- Reject unsupported input lengths with a clear error.
- Return $N$ complex frequency-domain coefficients.
- Support both row and column input vectors.
- Preserve the input vector's orientation where practical.
- Provide an optional sampling frequency for frequency-axis generation and visualisation.
- Implement the FFT independently of Octave's built-in `fft()` function.

#### Interface

```matlab
[X, info] = fast_fourier_transform(x, fs)
```

Where:

- `x`: Input signal.
- `fs`: Sampling frequency in Hz.
- `X`: Complex FFT coefficients.
- `info`: Metadata, including sample count, frequency bins, algorithm details, and execution information.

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

- Time complexity: $O(N \log_2 N)$.
- Space complexity: $O(N)$ for the output and algorithm-specific temporary storage.

#### Testing requirements

Test using:

1. Impulse signal.
2. Constant signal.
3. Single-frequency sinusoidal signal.
4. Sum of multiple sinusoidal signals.
5. Signals with different supported power-of-two lengths.

Verify that:

- The output contains $N$ coefficients.
- Frequency components appear at the expected bins.
- Results agree with the direct DFT implementation from Section 7 within numerical tolerance.
- Results agree with Octave's built-in `fft()` within numerical tolerance.
- Unsupported input lengths are rejected.

---

### 2.2 First-Order Digital Low-Pass Filter

**Objective:** Implement a first-order digital low-pass filter that attenuates high-frequency components while allowing low-frequency components to pass.

#### Mathematical specification

The filter is based on the continuous-time first-order low-pass transfer function:

$$
H(s) = \frac{1}{\tau s + 1}
$$

where:

- $H(s)$ is the transfer function.
- $\tau$ is the filter time constant.
- $s$ is the Laplace variable.

The cutoff frequency is:

$$
f_c = \frac{1}{2\pi\tau}
$$

To implement the filter digitally, use the backward Euler approximation:

$$
s \approx \frac{1 - z^{-1}}{T_s}
$$

where $T_s$ is the sampling period.

Substituting into the continuous-time transfer function gives:

$$
H(z) = \frac{\alpha}{1 - (1 - \alpha) z^{-1}}
$$

where:

$$
\alpha = \frac{T_s}{\tau + T_s}
$$

The corresponding difference equation is:

$$
y[n] = \alpha x[n] + (1 - \alpha) y[n-1]
$$

where:

- $x[n]$ is the input signal.
- $y[n]$ is the filtered output.
- $\alpha$ is the filter coefficient.
- $T_s = 1/f_s$ is the sampling period.
- $f_s$ is the sampling frequency.

#### Requirements

- Accept a finite, non-empty real-valued input signal.
- Accept a positive sampling frequency $f_s$.
- Accept a positive cutoff frequency $f_c$.
- Require the cutoff frequency to be below the Nyquist frequency:

$$
0 < f_c < \frac{f_s}{2}
$$

- Calculate the filter coefficient using the specified backward Euler approximation.
- Implement the difference equation directly.
- Return an output vector with the same number of samples as the input.
- Support both row and column input vectors.
- Preserve the input vector's orientation where practical.
- Support an optional initial output value.
- Return filter parameters and relevant execution information.

#### Initial condition

The initial output value must be explicitly defined.

By default, use:

$$
y[0] = x[0]
$$

This initialisation avoids an unnecessary startup transient when the signal begins at a non-zero value.

If an initial output value is supplied, use it as the previous output when calculating the first filtered sample, following the documented indexing convention.

#### Interface

```matlab
[y, info] = low_pass_filter(x, fs, fc, y0)
```

Where:

- `x`: Input signal.
- `fs`: Sampling frequency in Hz.
- `fc`: Desired cutoff frequency in Hz.
- `y0`: Optional initial output value.
- `y`: Filtered signal.
- `info`: Metadata containing the filter coefficient, sampling period, time constant, cutoff frequency, and filter configuration.

The optional `y0` argument should default to the first input sample.

#### Filter behaviour

The filter should demonstrate the following characteristics:

- Low-frequency components pass with relatively little attenuation.
- High-frequency components experience greater attenuation.
- Increasing the cutoff frequency allows more high-frequency content to pass.
- Decreasing the cutoff frequency produces stronger smoothing.
- The filter introduces phase shift and time-domain delay.

The filter is causal: each output depends only on the current input and previous output.

#### Complexity

- Time complexity: $O(N)$.
- Space complexity: $O(N)$ for the output.

An implementation that processes samples sequentially is sufficient.

---

## 3. Frequency Response Analysis

The low-pass filter's frequency response must be investigated analytically and through numerical evaluation.

Starting from:

$$
H(z) = \frac{\alpha}{1 - (1 - \alpha) z^{-1}}
$$

Substitute:

$$
z = e^{j\omega}
$$

Therefore:

$$
H(e^{j\omega}) = \frac{\alpha}{1 - (1 - \alpha) e^{-j\omega}}
$$

The magnitude response is:

$$
|H(e^{j\omega})| = \frac{\alpha}{\sqrt{1 + (1-\alpha)^2 - 2(1-\alpha)\cos(\omega)}}
$$

The phase response is:

$$
\angle H(e^{j\omega}) = -\tan^{-1}\left( \frac{(1-\alpha)\sin(\omega)}{1 - (1-\alpha)\cos(\omega)} \right)
$$

where $\omega$ is the digital angular frequency in radians per sample.

The implementation should calculate and visualise the magnitude response over the digital frequency range.

The corresponding frequency axis is:

$$
f = \frac{\omega f_s}{2\pi}
$$

#### Requirements

- Calculate the theoretical magnitude response.
- Calculate the theoretical phase response.
- Generate a frequency vector for plotting.
- Express the magnitude response in decibels:

$$
G_{\mathrm{dB}} = 20 \log_{10} |H(e^{j\omega})|
$$

- Plot magnitude against frequency.
- Plot phase against frequency.
- Identify the approximate -3 dB frequency.

**Important:** The cutoff frequency supplied to the filter is the cutoff frequency of the underlying continuous-time model. Because the digital implementation uses backward Euler discretisation, its actual -3 dB frequency will not generally be exactly equal to that specified value. This difference should be investigated rather than ignored.

---

## 4. Testing Requirements

### 4.1 FFT Testing

Test the FFT using:

1. Impulse signal.
2. Constant signal.
3. Single-frequency sinusoidal signal.
4. Sum of multiple sinusoidal signals.
5. Signals with different supported power-of-two lengths.

Verify that:

- The output contains $N$ coefficients.
- Frequency components appear at the expected bins.
- Results agree with the direct DFT implementation within numerical tolerance.
- Results agree with Octave's built-in `fft()` within numerical tolerance.
- Unsupported input lengths are rejected.

### 4.2 Low-Pass Filter Testing

Test the filter using the following signals:

1. Constant input signal.
2. Low-frequency sinusoidal signal.
3. High-frequency sinusoidal signal.
4. Sum of low-frequency and high-frequency sinusoids.
5. Noisy sinusoidal signal.
6. Step input signal.

Verify that:

- A constant input approaches and maintains its constant value.
- Low-frequency signals experience relatively little attenuation.
- High-frequency signals experience greater attenuation.
- A signal containing multiple frequencies retains its low-frequency components more strongly.
- Reducing the cutoff frequency increases attenuation of high-frequency components.
- Increasing the cutoff frequency reduces the amount of attenuation.
- The output contains the same number of samples as the input.
- The output remains finite for valid finite input signals and parameters.

---

## 5. Cross-Configuration Comparison

### 5.1 FFT and DFT Comparison

The FFT must be tested against the direct DFT implementation from Section 7 using identical input signals.

For each test:

- Compare their complex-valued outputs.
- Calculate the maximum absolute difference.
- Confirm numerical agreement within a defined tolerance.

Use the following error measure:

$$
E_{\max} = \max_k \left| X_{\text{DFT}}[k] - X_{\text{FFT}}[k] \right|
$$

The expected result is numerical agreement, subject to floating-point precision.

Compare execution times for increasing power-of-two signal lengths.

For example:

$$
N = 16,\ 32,\ 64,\ 128,\ 256,\ 512,\ 1024
$$

Repeat measurements and use average execution times to reduce timing variability.

The purpose is to demonstrate the practical computational advantage of the FFT over the direct DFT.

### 5.2 Low-Pass Filter Comparison

Investigate how changing the cutoff frequency affects the filter's response.

Use a fixed input signal and sampling frequency, then test multiple cutoff frequencies.

For example:

$$
f_c = 5,\ 10,\ 20,\ 40\ \text{Hz}
$$

The selected values must remain below the Nyquist frequency.

Compare:

- Filtered time-domain signals.
- Magnitude responses.
- Phase responses.
- High-frequency attenuation.

The purpose is to demonstrate the relationship between cutoff frequency, smoothing strength, and signal preservation.

---

## 6. Built-in Function Comparisons

The following Octave functions may be used as reference implementations:

| Custom implementation | Octave reference |
| --- | --- |
| Fast Fourier Transform | `fft()` |
| First-Order Digital Low-Pass Filter | `filter()` |

The FFT must also be compared against the custom DFT implementation from Section 7.

Built-in functions must not replace the custom implementations.

### 6.1 FFT Reference

Use Octave's `fft()` function to validate the custom FFT output.

Compare the complex-valued coefficients using an appropriate numerical tolerance.

### 6.2 Low-Pass Filter Reference

Use Octave's `filter()` function as a reference implementation.

The digital filter has the form:

$$
H(z) = \frac{b_0}{1 + a_1 z^{-1}}
$$

Therefore, the corresponding coefficients are:

$$
b = [\alpha]
$$

$$
a = [1,\; -(1-\alpha)]
$$

The custom implementation should produce results consistent with:

```matlab
filter(b, a, x)
```

Ensure that both implementations use equivalent initial conditions before comparing their outputs.

The built-in function must only serve as a reference; it must not replace the custom difference-equation implementation.

---

## 7. Visualisation Requirements

The section should include the following plots:

**FFT**

1. Frequency spectrum of a single-frequency sinusoidal signal.
2. Frequency spectrum of a signal containing multiple frequencies.
3. DFT versus FFT execution-time comparison.

**Low-Pass Filter**

4. Input signal versus filtered output.
5. Low-frequency sinusoid before and after filtering.
6. High-frequency sinusoid before and after filtering.
7. Combined-frequency signal before and after filtering.
8. Magnitude frequency response in decibels.
9. Phase frequency response.
10. Comparison of magnitude responses for different cutoff frequencies.

All plots must include appropriate titles, axis labels, legends, and units.

---

## 8. Validation and Error Handling

All implementations must validate their inputs before performing calculations.

**FFT**

Reject:

- Empty input signals.
- Non-vector inputs.
- Non-finite signal values.
- Non-power-of-two FFT input lengths.

**Low-Pass Filter**

Reject:

- Empty input signals.
- Non-vector inputs.
- Non-finite input samples.
- Non-positive or non-finite sampling frequencies.
- Non-positive or non-finite cutoff frequencies.
- Cutoff frequencies equal to or greater than the Nyquist frequency.
- Non-finite initial output values.

Error messages must identify the invalid parameter and explain the expected condition.

---

## 9. Completion Criteria

This section is considered complete when:

- Both algorithms are implemented independently.
- All input-validation requirements are satisfied.
- The FFT produces results numerically equivalent to the direct DFT implementation from Section 7.
- The FFT agrees with Octave's `fft()` within numerical tolerance.
- The computational advantage of FFT over direct DFT is demonstrated.
- The low-pass filter is implemented independently using the specified difference equation.
- The filter coefficient is calculated correctly.
- Initial conditions are handled consistently.
- The low-pass filter agrees with Octave's `filter()` within numerical tolerance.
- The theoretical magnitude and phase responses are calculated correctly.
- The effect of changing cutoff frequency is demonstrated.
- All test cases pass.
- Required visualisations are produced.
- The mathematical formulations and implementations are documented.
