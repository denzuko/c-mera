(in-package :cmu-wasm)

;; Nothing WASM-specific belongs here yet -- unlike cmu-c.lisp, which
;; carries C-preprocessor helpers (cpp, pragma) and CL-shadowing glue
;; (when, cond) that WAT's grammar has no equivalent of. Kept as its
;; own file/system rather than folded into cm-wasm to match the
;; cm-<lang>/cmu-<lang> split every other backend uses.
