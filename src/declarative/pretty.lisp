(in-package :cm-declarative)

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
