---
name: speedup
description: Makes a program, a command, or a code path much faster, with a goal of 100 times. It measures first, finds the real bottleneck, and changes the algorithm, the data layout, or the I/O. Use it when speed is the problem. For smaller code, use the distill skill.
---

# Speedup

The argument is the target and the workload, such as `the build` or `api /search with 10k rows`. Set the goal to 100 times faster. Report the real result.

## Steps

1. Write a benchmark of the real workload. Run it 5 times. Record the median and the spread.
2. Save the output of the target for the benchmark input. This is the check of correct behavior.
3. Profile the target. Find where the time goes: CPU, memory allocation, I/O, the network, locks, or wait time.
4. Select changes from the largest possible gain to the smallest:
   - Do not do the work: cache it, skip it, or compute it once.
   - Use a better algorithm or data structure. Remove each loop inside a loop on large data.
   - Batch the I/O and the network calls. Run independent work in parallel.
   - Change the data layout. Remove copies and conversions.
   - Only after these: a faster library, a compiled language, or tuning.
5. Make one change at a time. Run the benchmark and the output check after each change. Keep the change only if the output is the same and the median is faster.
6. Repeat steps 3 to 5 until you reach the goal or the profile shows no large cost.

## Hard stops

- Do not report a speed that the benchmark did not measure.
- Do not run the benchmark against a shared resource, such as a production database or a paid API.
- Do not change the output to get speed, unless the user approves.
- If a gain is less than the spread of the benchmark, it is not a gain.

## Output

A table with the median time before and after each kept change, the profile result, the changes that did not help, and the next bottleneck.
