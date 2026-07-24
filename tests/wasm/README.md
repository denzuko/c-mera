# WASM backend fixtures

These three `.cm` files exercise the cm-wasm backend: module/func/param/
result/local declarations, the binary-instruction family (add/sub/mul),
const, local.get/local.set, and call (including nested calls across
functions).

Not yet wired into `tests/Makefile` the way the C/C++ corpus is (that
harness assumes a C/C++ compiler and `;;## <line>` stdout-diffing, which
doesn't fit WAT). Each fixture was instead validated by hand against the
real WABT toolchain (`wat2wasm`/`wasm2wat`) and executed under Node's
built-in WebAssembly runtime:

- `add.cm` -- exports `add(a, b)`; `add(3, 4)` => `7`
- `mixed.cm` -- exports `calc(a)` = `a*2 - 1`; `calc(5)` => `9`
- `call.cm` -- exports `quadruple(x)` = `double(double(x))`;
  `quadruple(5)` => `20`

Follow-up: a FiveAM-based harness (see the hygiene branch) that shells
out to `wat2wasm` and a WASM runtime to check these automatically,
mirroring what this file currently only documents by hand.

- `multiarg.cm` -- exports `sum(x)` = `add3(x, 10, 100)`, a
  multi-argument call. Regression test for a confirmed formatting bug
  found during audit (missing separators between call arguments,
  e.g. `(call $f (a)(b)(c))`); `sum(5)` => `115`.
