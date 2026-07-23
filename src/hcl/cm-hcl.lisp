(in-package :cm-hcl)

;; Like wasm and rego, HCL needs no extra reader macro-characters.
(define-reader
  :file-reader   read-in-file
  :string-reader read-in-string
  :macro-character ())

(define-processor
  :name hcl-processor
  :file-reader   read-in-file
  :string-reader read-in-string
  :extra-traverser ())

(save-generator
 :name save
 :start-function hcl-processor
 :in-package :cmu-hcl)

(defun simple-print (tree)
  "Pretty-print a c-mera HCL ast; useful at the REPL."
  (let ((pp (make-instance 'pretty-printer)))
    (traverser pp tree 0)))
