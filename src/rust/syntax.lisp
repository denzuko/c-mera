(in-package :cm-rust)

(defmacro rust-syntax (tags lambda-list &body body)
  "Define a c-mera Rust syntax macro, interned into :CMU-RUST."
  `(defsyntax ,tags (:cmu-rust) ,lambda-list ,@body))

(rust-syntax fn (name params return-type &body body)
  "fn name(params...) -> return-type { body... }
PARAMS is a list of (param-name param-type) pairs, e.g. ((a i32) (b
i32)); pass NIL for a parameterless function. RETURN-TYPE may be NIL
for a unit-returning function."
  `(fn-definition
    (identifier ',name)
    ,(when params
       `(make-nodelist
	 ,(mapcar (lambda (p) `(fn-param (identifier ',(first p))
					  (identifier ',(second p))))
		   params)))
    ,(when return-type `(identifier ',return-type))
    (make-nodelist ,body)))

(rust-syntax let (name value)
  "let name = value;"
  `(let-binding (identifier ',name) (make-node ,value)))

(defmacro define-binary-operators (&rest ops)
  "Define one syntax macro per two-operand Rust operator in OPS,
covering both arithmetic and comparison -- they share the identical
left/operator/right shape, the same reasoning as
DEFINE-BINARY-INSTRUCTIONS in the wasm backend and
DEFINE-COMPARISON-OPERATORS in Rego."
  `(progn
     ,@(loop for op in ops collect
	 `(rust-syntax ,op (left right)
	    "A two-operand arithmetic or comparison operator; see
DEFINE-BINARY-OPERATORS."
	    `(binary-expression ,(symbol-name tag)
				 (make-node ,left)
				 (make-node ,right))))))

(define-binary-operators + - * / == != < > <= >=)
