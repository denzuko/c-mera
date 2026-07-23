(in-package :cm-hcl)

(defmacro hcl-syntax (tags lambda-list &body body)
  "Define a c-mera HCL syntax macro, interned into :CMU-HCL."
  `(defsyntax ,tags (:cmu-hcl) ,lambda-list ,@body))

(hcl-syntax block (type labels &body body)
  "A labeled block: TYPE LABELS... { body... }. LABELS is a list of
strings (or NIL for an unlabeled block like (block terraform () ...))."
  `(block-definition
    (identifier ',type)
    ,(when labels
       `(make-nodelist ,(mapcar (lambda (l) `(string-literal ,l)) labels)))
    (make-nodelist ,body)))

(hcl-syntax attr (name value)
  "key = value"
  `(attribute (identifier ',name) ,(reference-or-identifier value)))
