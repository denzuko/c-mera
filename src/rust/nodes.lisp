(in-package :cm-rust)

;; fn name(params...) -> return-type { body... }
;; RETURN-TYPE may be nil for a unit-returning function.
(defnode fn-definition () (name params return-type body))

;; a single name: type parameter
(defnode fn-param () (name type))

;; left <operator> right -- the shared two-operand shape for both
;; arithmetic (+ - * /) and comparison (== != < > <= >=) operators,
;; the same table-driven family pattern as wasm's binary-instr.
(defexpression binary-expression (operator) (left right))

;; let name = value;
(defstatement let-binding () (name value))
