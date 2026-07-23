(in-package :cm-hcl)

;; WITH-PP's expansion refers to C-MERA::PP literally (see the same
;; note in src/wasm/pretty.lisp). The EVAL-WHEN makes the
;; shadowing-import take effect before the reader processes the
;; defmethod form below it in this same file.
(eval-when (:compile-toplevel :load-toplevel :execute)
  (shadowing-import 'c-mera::pp))

(with-pp
  (defmethod traverser ((pp pretty-printer) (item block-definition) level)
    (with-slots (type labels body) item
      (format stream "~a" indent)
      (traverser pp type level)
      (when labels
	(dolist (label (slot-value labels 'nodes))
	  (format stream " ")
	  (traverser pp label level)))
      (format stream " {~%")
      ++indent
      (when body
	(dolist (member (slot-value body 'nodes))
	  (traverser pp member level)))
      --indent
      (format stream "~a}~%~%" indent))))
