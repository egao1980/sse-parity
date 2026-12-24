(defsystem "sse-parity"
  :version "0.1.3"
  :description "Interop canary: sse-protocol vs Node/Python SSE servers and clients"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ("sse-protocol"
               "sse-backend-http"
               "sse-backend-clack"
               "http-protocol"
               "http-backend-dexador"
               "http-server-protocol"
               "http-server-backend-hunchentoot"
               "alexandria"
               "uiop"
               (:version "parity-harness" "0.1.0")
               "json-protocol"
               "json-backend-jzon"
               (:version "rove" "0.15.1"))
  :properties (:cl-repo (:ci (:with ("dissect"))))
  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "peers")
               (:file "lisp-server")
               (:file "harness")
               (:file "report"))
  :in-order-to ((test-op (test-op "sse-parity/tests"))))

(defsystem "sse-parity/tests"
  :depends-on ("sse-parity" (:version "rove" "0.15.1")
               (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "lisp-client")
               (:file "foreign-client"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "sse-parity tests failed"))))
