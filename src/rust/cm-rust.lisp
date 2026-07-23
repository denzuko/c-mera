(in-package :cm-rust)

;; Like wasm/rego/hcl, Rust's own grammar (as covered by this MVP)
;; needs no extra reader macro-characters.
(define-reader
  :file-reader   read-in-file
  :string-reader read-in-string
  :macro-character ())

(define-processor
  :name rust-processor
  :file-reader   read-in-file
  :string-reader read-in-string
  :extra-traverser ())

(save-generator
 :name save
 :start-function rust-processor
 :in-package :cmu-rust)

(defun simple-print (tree)
  "Pretty-print a c-mera Rust ast; useful at the REPL."
  (let ((pp (make-instance 'pretty-printer)))
    (traverser pp tree 0)))
