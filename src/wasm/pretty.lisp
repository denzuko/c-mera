(in-package :cm-wasm)

;; WITH-PP's expansion refers to C-MERA::PP literally (it isn't
;; exported; cm-c only ever reaches it indirectly through
;; DEFPRETTYMETHOD, itself defined in :c-mera so it shares the same
;; literal symbol). Writing raw DEFMETHOD here instead means every pp
;; parameter below must be this exact symbol, not a fresh CM-WASM::PP.
(eval-when (:compile-toplevel :load-toplevel :execute)
  (shadowing-import 'c-mera::pp))

(defun print-child (pp child level)
  "Traverse CHILD if present; a no-op for absent (nil) optional subnodes
such as an empty params or locals list."
  (when child (traverser pp child level)))

(with-pp

  (defmethod traverser ((pp pretty-printer) (item module-definition) level)
    (with-slots (body) item
      (format stream "(module~%")
      ++indent
      (print-child pp body (1+ level))
      --indent
      (format stream "~a)" indent)))

  (defmethod traverser ((pp pretty-printer) (item func-definition) level)
    (with-slots (identifier params result locals body) item
      (format stream "~a(func " indent)
      (print-child pp identifier level)
      (print-child pp params level)
      (print-child pp result level)
      (print-child pp locals level)
      (format stream "~%")
      ++indent
      (when body
        (dolist (instr (slot-value body 'nodes))
          (format stream "~a" indent)
          (traverser pp instr level)
          (format stream "~%")))
      --indent
      (format stream "~a)~%" indent)))

  (defmethod traverser ((pp pretty-printer) (item param-definition) level)
    (with-slots (identifier type) item
      (format stream " (param ")
      (print-child pp identifier level)
      (format stream " ")
      (print-child pp type level)
      (format stream ")")))

  (defmethod traverser ((pp pretty-printer) (item result-definition) level)
    (with-slots (type) item
      (format stream " (result ")
      (print-child pp type level)
      (format stream ")")))

  (defmethod traverser ((pp pretty-printer) (item local-definition) level)
    (with-slots (identifier type) item
      (format stream " (local ")
      (print-child pp identifier level)
      (format stream " ")
      (print-child pp type level)
      (format stream ")")))

  (defmethod traverser ((pp pretty-printer) (item export-definition) level)
    (with-slots (name target) item
      (format stream "~a(export " indent)
      (print-child pp name level)
      (format stream " (func ")
      (print-child pp target level)
      (format stream "))~%")))

  (defmethod traverser ((pp pretty-printer) (item const-instr) level)
    (declare (ignore level))
    (with-slots (type value) item
      (format stream "(~(~a~).const ~a)" type value)))

  (defmethod traverser ((pp pretty-printer) (item binary-instr) level)
    (with-slots (opcode left right) item
      (format stream "(~(~a~) " opcode)
      (print-child pp left level)
      (format stream " ")
      (print-child pp right level)
      (format stream ")")))

  (defmethod traverser ((pp pretty-printer) (item local-get) level)
    (with-slots (identifier) item
      (format stream "(local.get ")
      (print-child pp identifier level)
      (format stream ")")))

  (defmethod traverser ((pp pretty-printer) (item local-set) level)
    (with-slots (identifier value) item
      (format stream "(local.set ")
      (print-child pp identifier level)
      (format stream " ")
      (print-child pp value level)
      (format stream ")")))

  (defmethod traverser ((pp pretty-printer) (item call-instr) level)
    (with-slots (identifier arguments) item
      (format stream "(call ")
      (print-child pp identifier level)
      (when arguments
        (format stream " ")
        (traverser pp arguments level))
      (format stream ")"))))
