;;;; Definitions of the most general node types
(in-package :c-mera)

;;; Node utils
(defmacro defclass# (name superclass-list slot-list &key export)
  "Class definition with slot initialisation :initarg :<name>"
  (let ((slots (loop for slot in slot-list collect
		 `(,slot :initarg ,(intern (symbol-name slot) :keyword)))))
    `(progn
       ,(when export `(export '(,name ,@slot-list)))
       (defclass ,name ,superclass-list ,slots))))

(defmacro make-instance# (name values subnodes)
  "Prepare make-<name> macro for class instantiation"
  `(defmacro ,(intern (format nil "~:@(~a~)" name)) (,@values ,@subnodes)
     (list 'make-instance '',name
	    ,@(loop for i in values   append `(,(intern (symbol-name i) :keyword) ,i))
	    ,@(loop for i in subnodes append `(,(intern (symbol-name i) :keyword) ,i))
	    :values '',values
	    :subnodes '',subnodes)))

(defmacro defnode (name values subnodes)
  "Define node derived form node"
  `(progn
     (defclass# ,name (node) ,(append values subnodes) :export t)
     (make-instance# ,name ,values ,subnodes)))

(defmacro defproxy (name)
  "Define node derived from proxy"
  `(progn
     (defclass# ,name (proxy) (values subnodes parent))
     (make-instance# ,name () ())))

(defmacro defleaf (name values)
  "Define node derived from leaf"
  `(progn
     (defclass# ,name (leaf) ,values :export t)
     (make-instance# ,name ,values ())))

(defmacro defstatement (name values subnodes)
  "Define node derived from statement"
  `(progn
     (defclass# ,name (statement) ,(append values subnodes) :export t)
     (make-instance# ,name ,values ,subnodes)))

(defmacro defexpression (name values subnodes)
  "Define node derived from expression"
  `(progn
     (defclass# ,name (expression) ,(append values subnodes) :export t)
     (make-instance# ,name ,values ,subnodes)))

;;; Symbols in 'subnodes' describe slots that contain nodes.
;;; Slots with only atoms are listed in 'values'.
;;; This distinction is used by the traverser.
(defclass# node () (values subnodes))
(defclass# expression (node) ())
(defclass# statement (node) ())
(defclass# leaf (node) ())

;;; Node with source location information.
(defnode source-position (line file) (subnode))

;;; Proxy nodes
;;; Temporary usage in traversers
(defnode proxy (info) (proxy-subnode))

;;; The one and only node type that contains a list of nodes.
(defnode nodelist () (nodes))

;; Defined in root c-mera for quoty
(defnode function-call () (function arguments))

;;; Leaf nodes
(defleaf identifier (identifier))

(defmethod initialize-instance :after ((node identifier) &key &allow-other-keys)
  "Guard against silently losing an identifier's name. Common Lisp's
reader turns the bare token `nil` into its own false/empty-list
special rather than an ordinary name-holding symbol, so an identifier
whose value happens to be NIL would otherwise have its name silently
dropped by the leaf printer's (WHEN val ...) truthiness check three
layers removed from here, with no error at all. Fail loudly instead,
at the point the mistake was actually made."
  (when (null (slot-value node 'identifier))
    (error "An identifier was constructed with a name of NIL. Common ~
Lisp's reader turns the bare token `nil` into its own false/empty-list ~
special rather than an ordinary symbol, so this name would silently ~
vanish when printed instead of appearing in the output. Use a ~
different name, or escape it (e.g. |nil|) if the target language ~
genuinely needs that literal token.")))

(defleaf number-literal (number))
(defleaf string-literal (string))
(defleaf character-literal (character))
(defleaf empty ())

