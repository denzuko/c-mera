(in-package :cm-hcl)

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
