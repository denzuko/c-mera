(in-package :cm-rego)

;; Like wasm, Rego needs no extra reader macro-characters: nothing in
;; its grammar needs C-style whitespace/paren preprocessing.
(define-reader
  :file-reader   read-in-file
  :string-reader read-in-string
  :macro-character ())

(define-processor
  :name rego-processor
  :file-reader   read-in-file
  :string-reader read-in-string
  :extra-traverser ())

(save-generator
 :name save
 :start-function rego-processor
 :in-package :cmu-rego)

(defun simple-print (tree)
  "Pretty-print a c-mera Rego ast; useful at the REPL."
  (let ((pp (make-instance 'pretty-printer)))
    (traverser pp tree 0)))
