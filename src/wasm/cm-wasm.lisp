(in-package :cm-wasm)

;; WAT is already an s-expression grammar, so unlike cm-c this needs no
;; extra reader macro-characters (no C-style whitespace/paren
;; preprocessing): the plain c-mera reader is the whole reader.
(define-reader
  :file-reader   read-in-file
  :string-reader read-in-string
  :macro-character ())

(define-processor
  :name wasm-processor
  :file-reader   read-in-file
  :string-reader read-in-string
  :extra-traverser ())

(save-generator
 :name save
 :start-function wasm-processor
 :in-package :cmu-wasm)

(defun simple-print (tree)
  "Pretty-print a c-mera WASM ast; useful at the REPL."
  (let ((pp (make-instance 'pretty-printer)))
    (traverser pp tree 0)))
