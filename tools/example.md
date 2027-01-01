## From indices to addresses

Consider $A \in \mathbb{R}^{m \times n}$ and a second matrix with $n$ rows. Each output element is a dot product.[^dot]

$$
C_{ij} = \sum_{k=1}^{n} A_{ik}B_{kj}
$$

The equation specifies which terms to add. It leaves open the order in which we visit different output elements.

### A concrete example

In a row-major array with four columns, the element at zero-based position (1, 2) sits six elements from the start. Advancing one column adds one to the offset. Advancing one row adds four.

<figure>
<svg viewBox="0 0 320 120" width="100%" role="img" aria-label="Two rows of four elements, with offset six highlighted">
<path d="M1 1H319V119H1Z M80 0V120M160 0V120M240 0V120M0 60H320" fill="none" stroke="currentColor"/>
<rect x="161" y="61" width="78" height="58" fill="#285a88"/>
<g text-anchor="middle" fill="currentColor"><text x="40 120 200 280" y="36">0123</text><text x="40 120 200 280" y="96">4567</text><text x="200" y="96" fill="white">6</text></g></svg>
<figcaption>Figure 1. Linear offsets in a two-by-four array.</figcaption>
</figure>

## Changing the inner loop

Assume that C starts at zero and the arrays do not overlap. For each row of A, take one coefficient and scale a full row of B.

~~~c
for (int i = 0; i < m; ++i)
    for (int k = 0; k < n; ++k)
        for (int j = 0; j < p; ++j)
            C[i*p+j] += A[i*n+k] * B[k*p+j];
~~~

| Inner index | Access to A | Access to B | Access to C | Distance between consecutive B reads |
| --- | --- | --- | --- | --- |
| k | Row | Column | Fixed | p elements |
| j | Fixed | Row | Row | 1 element |

> A smaller stride alone does not establish a speedup.

## What to measure

Use the same input for both loops. Check the output against a reference before timing either version. Report matrix dimensions, compiler flags and hardware alongside the distribution of run times.

### A limitation

A matrix that fits in cache may hide much of the cost of column traversal. Repeat with rectangular inputs and sizes beyond the last-level cache. See [the related note](/explorations/example-5/).

[^dot]: The column of B must have the same length as the row of A.
