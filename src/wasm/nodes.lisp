(in-package :cm-wasm)

;;; Module-level structural forms.
;;; Identifiers and types are represented as C-MERA:IDENTIFIER subnodes
;;; throughout -- there's no separate "wasm-type" leaf, since WAT type
;;; tokens (i32, i64, f32, f64) are syntactically just bare names.

;; (module ...)
(defnode module-definition () (body))

;; (func $name (param ...) (result ...) (local ...) instr...)
(defnode func-definition () (identifier params result locals body))

;; a single (param $name type) form
(defnode param-definition () (identifier type))

;; (result type)
(defnode result-definition () (type))

;; a single (local $name type) form
(defnode local-definition () (identifier type))

;; (export "name" (func $target))
(defnode export-definition () (name target))

;;;
;;; Instructions
;;;

;; <type>.const <value>, e.g. i32.const 5
(defexpression const-instr (type value) ())

;; the shared two-operand shape for the whole family of binary numeric
;; instructions (i32.add, i32.sub, f64.mul, ...); OPCODE carries the
;; full dotted mnemonic as a single value rather than one class per
;; instruction -- see syntax.lisp's DEFINE-BINARY-INSTRUCTIONS.
(defexpression binary-instr (opcode) (left right))

;; local.get $name
(defexpression local-get () (identifier))

;; local.set $name <value>
(defstatement local-set () (identifier value))

;; call $name <args...>
(defexpression call-instr () (identifier arguments))
