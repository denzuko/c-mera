# Rego backend fixtures

Not yet wired into an automated harness (same status as tests/wasm/ --
see that README for the reasoning). Validated by hand against the real
OPA CLI (v1.18.2, default settings, no --v0-compatible flag):

- `authz.cm` -- `opa check` passes; `data.example.authz.allow` evaluates
  to `true` for `{"method":"GET","path":"/health"}` and `false` for
  `{"method":"POST","path":"/health"}`.

Known gaps, not covered by this backend yet:
- Partial set/object rules (`deny[msg] { ... }`) -- Rego's incremental/
  multi-clause rule definition (the same rule name defined more than
  once, implicitly OR'd) has no representation in the node model at
  all. This was flagged as the hardest open design problem before any
  code was written, and it's still open.
- `import` statements.
- `some`/`every` quantifiers, comprehensions.
- Rego v1 requires the `if` keyword before rule bodies (this backend
  emits it); the corresponding `contains` keyword for partial set
  rules doesn't apply here since partial rules aren't implemented.
