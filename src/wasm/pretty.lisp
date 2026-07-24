(in-package :cm-wasm)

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
        (loop for arg in (slot-value arguments 'nodes)
	      do (format stream " ")
		 (traverser pp arg level)))
      (format stream ")"))))
