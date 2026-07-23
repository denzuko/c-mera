(in-package :cm-wasm)

(defmacro wasm-syntax (tags lambda-list &body body)
  "Define a c-mera WASM syntax macro, interned into :CMU-WASM."
  `(defsyntax ,tags (:cmu-wasm) ,lambda-list ,@body))

(defun form-head-named-p (form name)
  "True if FORM is a list whose head is a symbol named NAME.
Compares by name, not by EQL: FORM's head was read into :CMU-WASM
from user source, while NAME here is typed in :CM-WASM -- same
string, different package, so EQL would never match."
  (and (consp form)
       (symbolp (first form))
       (string-equal (symbol-name (first form)) name)))

(defun param-form-p (form) (form-head-named-p form "param"))
(defun result-form-p (form) (form-head-named-p form "result"))
(defun local-form-p (form) (form-head-named-p form "local"))

(wasm-syntax module (&body body)
  "Top-level (module ...) form."
  `(module-definition (make-nodelist ,body)))

(wasm-syntax func (name &body forms)
  "A function definition: NAME followed by any number of (param ...),
at most one (result ...), any number of (local ...), then the body
instructions -- WAT's own grammar, one level up in s-expr form."
  (let* ((params (remove-if-not #'param-form-p forms))
         (result (find-if #'result-form-p forms))
         (locals (remove-if-not #'local-form-p forms))
         (body   (remove-if (lambda (f) (or (param-form-p f)
                                             (result-form-p f)
                                             (local-form-p f)))
                             forms)))
    `(func-definition
      (identifier ',name)
      ,(when params
         `(make-nodelist
           ,(loop for p in params collect
              `(param-definition (identifier ',(second p))
                                  (identifier ',(third p))))))
      ,(when result `(result-definition (identifier ',(second result))))
      ,(when locals
         `(make-nodelist
           ,(loop for l in locals collect
              `(local-definition (identifier ',(second l))
                                  (identifier ',(third l))))))
      (make-nodelist ,body))))

(wasm-syntax export (name target)
  "(export \"name\" (func $target))"
  `(export-definition (string-literal ,name) (identifier ',target)))

(wasm-syntax call (name &rest args)
  "call $name <args...>"
  `(call-instr (identifier ',name) ,(when args `(make-nodelist ,args))))

(defmacro define-binary-instructions (&rest opcodes)
  "Define one syntax macro per two-operand WASM instruction in OPCODES
(symbols named exactly like their WAT mnemonic, e.g. |i32.add|). All
share the same shape, so this table replaces what would otherwise be
one hand-written macro per instruction -- WASM has on the order of 200
of these across its numeric families; extending coverage is a matter
of adding names here, not new code."
  `(progn
     ,@(loop for op in opcodes collect
         `(wasm-syntax ,op (left right)
            "A two-operand numeric instruction; see DEFINE-BINARY-INSTRUCTIONS."
            `(binary-instr ,(string-downcase (symbol-name tag)) ,left ,right)))))

(define-binary-instructions
    i32.add i32.sub i32.mul
    i64.add i64.sub i64.mul
    f32.add f32.sub f32.mul
    f64.add f64.sub f64.mul)

(wasm-syntax (i32.const i64.const f32.const f64.const) (value)
  "<type>.const <value>; TYPE is taken from which of the four names
was used to invoke this (i32/i64/f32/f64)."
  (let* ((name (symbol-name tag))
         (type (subseq name 0 (position #\. name))))
    `(const-instr ',(intern (string-upcase type)) ,value)))

(wasm-syntax local.get (name)
  "local.get $name"
  `(local-get (identifier ',name)))

(wasm-syntax local.set (name value)
  "local.set $name <value>"
  `(local-set (identifier ',name) ,value))
