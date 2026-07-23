(in-package :cm-rego)

;; package <path>
(defnode package-declaration () (path))

;; [default] <name> [= <value>] [{ <body> }]
;; Covers default rules (value, no body) and complete/boolean rules
;; (name { body... }, sugar for name = true { body... }). Partial set
;; and object rules (deny[msg] { ... }) are a real gap, not covered --
;; see tests/rego/README.md.
(defnode rule-definition (default-p) (name value body))

;; left <operator> right, e.g. input.method == "GET"
(defexpression comparison-expression (operator) (left right))
