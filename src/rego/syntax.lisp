(in-package :cm-rego)

(defmacro rego-syntax (tags lambda-list &body body)
  "Define a c-mera Rego syntax macro, interned into :CMU-REGO."
  `(defsyntax ,tags (:cmu-rego) ,lambda-list ,@body))

(defun split-on-dot (string)
  "Split STRING on every '.' into a list of substrings."
  (loop with start = 0
	for pos = (position #\. string :start start)
	collect (subseq string start pos) into parts
	while pos
	do (setf start (1+ pos))
	finally (return parts)))

(defun reference-or-identifier (form)
  "Turn a bare dotted symbol like INPUT.METHOD into a REFERENCE-PATH
constructor call over its dot-separated segments (exercising
cm-declarative's shared primitive); a symbol with no dot becomes a
plain IDENTIFIER call. Anything else -- a string, a number, or an
already-built form such as a nested comparison -- is handed to
MAKE-NODE, which already knows how to wrap each of those correctly."
  (if (and (symbolp form) (not (keywordp form)) form)
      (let ((parts (split-on-dot (symbol-name form))))
	(if (rest parts)
	    `(reference-path
	      (make-nodelist ,(mapcar (lambda (p) `(identifier ',(intern p))) parts)))
	    `(identifier ',form)))
      `(make-node ,form)))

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
