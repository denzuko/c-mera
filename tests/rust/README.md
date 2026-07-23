# Rust backend fixtures

Not yet wired into an automated harness (same status as tests/wasm/,
tests/rego/, tests/hcl/ -- see those READMEs for the reasoning).
Validated by hand against the real Rust compiler (rustc 1.75.0):
generated output compiles with `rustc` (zero errors, zero warnings)
and, with a small hand-written `main()` appended, runs correctly:

- `add(3, 4)` => `7`
- `compute(5)` => `9`  (`let doubled = x * 2; doubled - 1`, x=5)

Architecture note: unlike the original backend-planning discussion's
recommendation to build cm-rust on cm-c (reusing INFIX-EXPRESSION for
arithmetic), this backend is self-contained on core c-mera instead.
Reusing cm-c's infix-expression pulls in its proxy-node/info-stack
parenthesization machinery, built for C's fuller grammar (casts,
oref, prefix/postfix, ...) -- more coupling than benefit for this
MVP's much smaller surface. A BINARY-EXPRESSION family (table-driven,
same pattern as wasm's BINARY-INSTR and Rego's comparison operators)
covers the arithmetic and comparison operators this backend needs
without any of that.

Known gaps, not covered by this backend yet:
- struct/enum/trait/impl -- no type-definition surface at all yet.
- match expressions and pattern matching.
- references and lifetimes (&, &mut, 'a).
- generics and trait bounds.
- modules (mod/use).
