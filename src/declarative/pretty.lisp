(in-package :cm-declarative)

;; WITH-PP's expansion refers to C-MERA::PP literally (see the same
;; note in src/wasm/pretty.lisp -- it isn't exported, and cm-c only
;; ever reaches it indirectly through DEFPRETTYMETHOD, defined in the
;; same package so it shares the literal symbol for free). The
;; EVAL-WHEN makes the shadowing-import take effect before the reader
;; processes the defmethod forms below it in this same file.
(eval-when (:compile-toplevel :load-toplevel :execute)
  (shadowing-import 'c-mera::pp))

(defun print-child (pp child level)
  "Traverse CHILD if present; a no-op for an absent (nil) subnode."
  (when child (traverser pp child level)))

(with-pp

  (defmethod traverser ((pp pretty-printer) (item reference-path) level)
    (with-slots (segments) item
      (loop for segment in (slot-value segments 'nodes)
	    for firstp = t then nil
	    do (unless firstp (format stream "."))
	       (traverser pp segment level))))

  (defmethod traverser ((pp pretty-printer) (item attribute) level)
    (with-slots (name value) item
      (format stream "~a" indent)
      (print-child pp name level)
      (format stream " = ")
      (print-child pp value level)
      (format stream "~%"))))
