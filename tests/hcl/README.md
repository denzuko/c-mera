# HCL backend fixtures

Not yet wired into an automated harness (same status as tests/wasm/ and
tests/rego/ -- see those READMEs for the reasoning). Validated by hand
against the real Terraform CLI (v1.9.8):

- `resource.cm` -- a resource block with a nested unlabeled block,
  matching the shape of a real Terraform resource. `terraform validate`
  gets past parsing and fails only on a missing AWS provider plugin
  (no network/registry access in this environment) -- confirms the
  syntax itself is valid. `terraform fmt -check -diff` confirms this
  further: a genuine parse error would refuse to format at all: the
  diff shown is purely cosmetic (tabs vs. terraform's canonical
  2-space/aligned-`=` style), not a correctness issue.

Known gaps:
- Attribute alignment doesn't match `terraform fmt`'s canonical style
  (it pads `=` signs to align within a block); cosmetic only, not
  wired up yet.
- String interpolation (`"${expr}"`), for-expressions, conditional
  expressions, and heredocs aren't implemented -- flagged as real
  reader-macro work in the original backend-planning discussion,
  still open.
- No `variable`/`output`/`locals` special-casing beyond what `block`
  already covers generically -- they're just blocks with a
  conventional type name, no dedicated node needed.
