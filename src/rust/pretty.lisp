(in-package :cm-rust)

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

  (defmethod traverser ((pp pretty-printer) (item fn-definition) level)
    (with-slots (name params return-type body) item
      (format stream "~afn " indent)
      (print-child pp name level)
      (format stream "(")
      (when params
        (loop for param in (slot-value params 'nodes)
	      for firstp = t then nil
	      do (unless firstp (format stream ", "))
		 (traverser pp param level)))
      (format stream ")")
      (when return-type
        (format stream " -> ")
        (print-child pp return-type level))
      (format stream " {~%")
      ++indent
      (when body
        (dolist (stmt (slot-value body 'nodes))
          (format stream "~a" indent)
          (traverser pp stmt level)
          (format stream "~%")))
      --indent
      (format stream "~a}~%~%" indent)))

  (defmethod traverser ((pp pretty-printer) (item fn-param) level)
    (with-slots (name type) item
      (print-child pp name level)
      (format stream ": ")
      (print-child pp type level)))

  (defmethod traverser ((pp pretty-printer) (item binary-expression) level)
    (with-slots (operator left right) item
      (print-child pp left level)
      (format stream " ~a " operator)
      (print-child pp right level)))

  (defmethod traverser ((pp pretty-printer) (item let-binding) level)
    (with-slots (name value) item
      (format stream "let ")
      (print-child pp name level)
      (format stream " = ")
      (print-child pp value level)
      (format stream ";"))))
