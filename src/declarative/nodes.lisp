(in-package :cm-declarative)

;; a dotted/indexed reference chain, e.g. input.user.name or
;; aws_instance.foo.id -- SEGMENTS holds a nodelist of identifiers.
(defnode reference-path () (segments))

;; a key = value pair. This is the one construct that is textually
;; identical between HCL's block attributes and Rego's complete-rule
;; form (`allow = true`) -- not an abstraction forced onto either.
(defnode attribute () (name value))
