(in-package #:sse-parity)

;;; Peer plumbing lives in parity-harness; this file names sse's peers.

(defparameter *harness* (ph:make-harness "sse-parity")
  "SSE_PARITY_* overrides, peers in peers/.")

(defparameter *peer-root* (ph:harness-root *harness*)
  "Directory containing node/ and python/ peer programs.")

(defun peers-enabled-p ()
  (ph:peers-enabled-p *harness*))

(defun node-available-p ()
  (ph:node-available-p *harness* "node/server.mjs"))

(defun python-available-p ()
  (ph:python-available-p *harness* "python/server.py"))

(defun peer-available-p (kind)
  (ecase kind
    (:node (node-available-p))
    (:python (python-available-p))
    (:lisp t)))

(defun %free-port ()
  (ph:free-port))

(defun %python-server-command (port)
  "System interpreter for the stdlib server. The uv venv python on
   macos-latest CI stays alive but never bind()s when launched with
   captured pipes (alive=T, TCP wait times out)."
  (list (or (ph:system-python *harness*)
            (error 'ph:peer-runtime-missing :runtime "python"
                                            :message "no python3 for peer server"))
        "-u" (uiop:native-namestring (ph:peer-file *harness* "python/server.py"))
        (princ-to-string port)))

(defun peer-command (kind port)
  (ecase kind
    (:node (ph:node-command *harness* "server.mjs" (princ-to-string port)))
    (:python (%python-server-command port))))

(defun client-command (kind url)
  (ecase kind
    (:node (ph:node-command *harness* "client.mjs" url))
    (:python (ph:python-command *harness* "client.py" url))))

(defun start-peer-server (kind &key (port (%free-port)) (timeout 30))
  "→ (values peer port url)."
  (let ((peer (ph:start-peer (peer-command kind port) :port port :timeout timeout)))
    (values peer port (format nil "http://127.0.0.1:~a" port))))

(defun stop-peer-server (peer)
  (ph:stop-peer peer))

(defmacro with-peer-server ((url-var kind) &body body)
  (let ((peer (gensym "PEER"))
        (port (gensym "PORT")))
    `(if (eq ,kind :lisp)
         (call-with-lisp-server (lambda (,url-var) ,@body))
         (multiple-value-bind (,peer ,port ,url-var)
             (start-peer-server ,kind)
           (declare (ignore ,port))
           (unwind-protect (progn ,@body)
             (stop-peer-server ,peer))))))
