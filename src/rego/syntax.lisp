(in-package :cm-rego)

(defmacro rego-syntax (tags lambda-list &body body)
  "Define a c-mera Rego syntax macro, interned into :CMU-REGO."
  `(defsyntax ,tags (:cmu-rego) ,lambda-list ,@body))

(rego-syntax package (&rest segments)
  "package <dotted-path>; accepts (package foo.bar) or (package foo bar)."
  (if (rest segments)
      `(package-declaration
	(reference-path
	 (make-nodelist ,(mapcar (lambda (s) `(identifier ',s)) segments))))
      `(package-declaration ,(reference-or-identifier (first segments)))))

(rego-syntax default (name value)
  "default <name> = <value>; a default rule never has a body."
  `(rule-definition t (identifier ',name) ,(reference-or-identifier value) nil))

(rego-syntax rule (name &body body)
  "A boolean rule: NAME { body... }, sugar for NAME = true { body... }.
Partial set/object rules (deny[msg] { ... }) aren't covered -- see
tests/rego/README.md."
  `(rule-definition nil (identifier ',name) (identifier 'true) (make-nodelist ,body)))

(defmacro define-comparison-operators (&rest ops)
  "Define one syntax macro per two-operand Rego comparison operator in
OPS, sharing one shape; TAG (bound by the same closure technique
DEFINE-BINARY-INSTRUCTIONS in the wasm backend uses) supplies the
printed operator text."
  `(progn
     ,@(loop for op in ops collect
	 `(rego-syntax ,op (left right)
	    "A two-operand comparison; see DEFINE-COMPARISON-OPERATORS."
	    `(comparison-expression ,(symbol-name tag)
				     ,(reference-or-identifier left)
				     ,(reference-or-identifier right))))))

(define-comparison-operators == != < > <= >=)
