(in-package :cm-rego)

;; WITH-PP's expansion refers to C-MERA::PP literally (see the same
;; note in src/wasm/pretty.lisp). The EVAL-WHEN makes the
;; shadowing-import take effect before the reader processes the
;; defmethod forms below it in this same file.
(eval-when (:compile-toplevel :load-toplevel :execute)
  (shadowing-import 'c-mera::pp))

(defun print-child (pp child level)
  "Traverse CHILD if present; a no-op for an absent (nil) subnode."
  (when child (traverser pp child level)))

(with-pp

  (defmethod traverser ((pp pretty-printer) (item package-declaration) level)
    (with-slots (path) item
      (format stream "package ")
      (print-child pp path level)
      (format stream "~%~%")))

  (defmethod traverser ((pp pretty-printer) (item rule-definition) level)
    (with-slots (default-p name value body) item
      (when default-p (format stream "default "))
      (print-child pp name level)
      (when value
        (format stream " = ")
        (print-child pp value level))
      (if body
          (progn
            (format stream " if {~%")
            ++indent
            (dolist (expr (slot-value body 'nodes))
              (format stream "~a" indent)
              (traverser pp expr level)
              (format stream "~%"))
            --indent
            (format stream "}~%~%"))
          (format stream "~%~%"))))

  (defmethod traverser ((pp pretty-printer) (item comparison-expression) level)
    (with-slots (operator left right) item
      (print-child pp left level)
      (format stream " ~a " operator)
      (print-child pp right level))))
