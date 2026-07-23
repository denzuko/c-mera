(in-package :cm-declarative)

(defun split-on-dot (string)
  "Split STRING on every '.' into a list of substrings."
  (loop with start = 0
	for pos = (position #\. string :start start)
	collect (subseq string start pos) into parts
	while pos
	do (setf start (1+ pos))
	finally (return parts)))

(defun reference-or-identifier (form)
  "Turn a bare dotted symbol like INPUT.METHOD or AWS_INSTANCE.FOO.ID
into a REFERENCE-PATH constructor call over its dot-separated
segments; a symbol with no dot becomes a plain IDENTIFIER call.
Anything else -- a string, a number, or an already-built form such as
a nested expression -- is handed to MAKE-NODE, which already knows
how to wrap each of those correctly. Shared by cm-rego and cm-hcl,
whose reference/literal handling is otherwise identical."
  (if (and (symbolp form) (not (keywordp form)) form)
      (let ((parts (split-on-dot (symbol-name form))))
	(if (rest parts)
	    `(reference-path
	      (make-nodelist ,(mapcar (lambda (p) `(identifier ',(intern p))) parts)))
	    `(identifier ',form)))
      `(make-node ,form)))
