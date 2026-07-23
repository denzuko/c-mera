(in-package :cm-hcl)

;; type "label1" "label2" { body... }
;; LABELS may be nil (an unlabeled block, e.g. `terraform { ... }`).
;; BODY holds a mix of ATTRIBUTE and nested BLOCK-DEFINITION nodes.
(defnode block-definition () (type labels body))
