;;;; Lecture XII check, in Lisp: self-models ("Matter, Mind and Models", 1965/1968).
;;;; A. A program that prints its own source exactly and also computes something.
;;;; B. A machine that predicts its own answers by interpreting its own description.
;;;; C. A 'contrary' program that asks a predictor what it will do and does the opposite.
;;;; D. The cost of running through an interpreter that can inspect every step.
(load (merge-pathnames "check-tools.lisp" *load-truename*))

;;; ---------- A: a Lisp program that prints itself ----------
;;; The template S holds the whole program with a ~S hole where the template itself goes.
;;; (format t s s) fills the hole with a printed copy of S, quotes and escapes included.
(defparameter *quine-template*
  "(let ((s ~s))~%  (format t s s)~%  (format t \"~~&;; fib(30) = ~~d~~%\" (labels ((fib (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))) (fib 30))))~%")
(defparameter *quine-source* (format nil *quine-template* *quine-template*))

(let ((path "/tmp/l12_quine.lisp"))
  (with-open-file (o path :direction :output :if-exists :supersede) (write-string *quine-source* o))
  (let* ((printed (with-output-to-string (s)
                    (sb-ext:run-program "/usr/bin/sbcl" (list "--script" path) :output s)))
         (n (length *quine-source*))
         (same (and (>= (length printed) n) (string= printed *quine-source* :end1 n))))
    (out "A. program of ~d characters prints its own source exactly: ~a; and also computes: ~a"
         n (py-bool same) (string-trim '(#\Newline #\Space) (subseq printed (min n (length printed)))))))

;;; ---------- B: a register machine that can read its own program ----------
;;; Each instruction is a list: (set r k) (add r1 r2) (swap r1 r2) (dec r) (jz r target) (jmp target).
(defparameter *prog*
  '((set a 0) (set b 1) (jz n 7) (add a b) (swap a b) (dec n) (jmp 2)))

(defun run-machine (prog regs &optional trace)
  "Interpret PROG on the register alist REGS. Returns the final registers, the step count and,
if TRACE is true, the list of (pc opcode) pairs in order."
  (let ((pc 0) (steps 0) (r (copy-alist regs)) (log '()))
    (flet ((reg (x) (or (cdr (assoc x r)) 0))
           (put (x v) (let ((cell (assoc x r))) (if cell (setf (cdr cell) v) (push (cons x v) r)))))
      (loop while (< pc (length prog))
            do (let ((op (nth pc prog)))
                 (incf steps)
                 (when trace (push (list pc (first op)) log))
                 (ecase (first op)
                   (set  (put (second op) (third op)) (incf pc))
                   (add  (put (second op) (+ (reg (second op)) (reg (third op)))) (incf pc))
                   (swap (let ((x (reg (second op))) (y (reg (third op))))
                           (put (second op) y) (put (third op) x)) (incf pc))
                   (dec  (put (second op) (1- (reg (second op)))) (incf pc))
                   (jz   (setf pc (if (zerop (reg (second op))) (third op) (1+ pc))))
                   (jmp  (setf pc (second op))))))
      (values r steps (reverse log)))))

(defun machine (n &optional (hypothetical nil hyp-p))
  "Answers n -> fib(n). Asked about a hypothetical input, it consults a model of itself: its own program."
  (if hyp-p
      (cdr (assoc 'a (run-machine *prog* (list (cons 'n hypothetical)))))
      (cdr (assoc 'a (run-machine *prog* (list (cons 'n n)))))))

(let ((ok (loop for h below 25 always (= (machine 0 h) (machine h)))))
  (out "B. machine predicts its own answer on 25 hypothetical inputs by interpreting its own description; prediction == actual run: ~a" (py-bool ok)))
(multiple-value-bind (regs steps log) (run-machine *prog* '((n . 5)) t)
  (declare (ignore regs steps))
  (out "B. it can also examine a recorded run step by step: n=5 took ~d steps; first steps [~a]"
       (length log)
       (join (loop for (pc op) in (subseq log 0 5) collect (format nil "(~d, '~(~a~)')" pc op)) ", ")))

;;; ---------- C: the contrary program ----------
(defun contrary (predictor)
  "A program (a closure of no arguments) that asks PREDICTOR what it will output and outputs the other."
  (let (prog)
    (setf prog (lambda () (- 1 (funcall predictor prog))))
    prog))

(defun simulating-predictor (depth-limit)
  "Predicts by running the program; runs out of budget at DEPTH-LIMIT nested runs and guesses 0."
  (let ((depth 0))
    (lambda (prog)
      (if (>= depth depth-limit) 0
          (progn (incf depth)
                 (unwind-protect (funcall prog) (decf depth)))))))

(dolist (entry (list (cons "always 0" (lambda (prog) (declare (ignore prog)) 0))
                     (cons "always 1" (lambda (prog) (declare (ignore prog)) 1))
                     (cons "simulate, depth 1" (simulating-predictor 1))
                     (cons "simulate, depth 5" (simulating-predictor 5))
                     (cons "simulate, depth 50" (simulating-predictor 50))))
  (destructuring-bind (name . p) entry
    (let* ((c (contrary p)) (actual (funcall c)) (predicted (funcall p c)))
      (out "C. predictor '~a': predicts its contrary outputs ~d; the contrary actually outputs ~d; right: ~a"
           name predicted actual (py-bool (= predicted actual))))))
(out "C. for every predictor P, contrary(P) does 1 - P(contrary(P)); no P is right about it (diagonal argument)")

;;; ---------- D: interpreting costs ----------
(defun fib-direct (n)
  (let ((a 0) (b 1)) (dotimes (i n) (psetf a b b (+ a b))) a))
(defun seconds (thunk reps)
  "Best of five timings of REPS calls, after a full garbage collection, in seconds per call."
  (loop repeat 5
        minimize (progn (sb-ext:gc :full t)
                        (let ((t0 (get-internal-real-time)))
                          (dotimes (i reps) (funcall thunk))
                          (/ (- (get-internal-real-time) t0) (float internal-time-units-per-second 1d0) reps)))))
(let* ((n 3000)
       (x (fib-direct n))
       (y (cdr (assoc 'a (run-machine *prog* (list (cons 'n n))))))
       (direct (seconds (lambda () (fib-direct n)) 300))
       (interp (seconds (lambda () (run-machine *prog* (list (cons 'n n)))) 30))
       (traced (seconds (lambda () (run-machine *prog* (list (cons 'n n)) t)) 10))
       (steps (length (nth-value 2 (run-machine *prog* (list (cons 'n n)) t)))))
  (out "D. fib(~d) same answer: ~a; interpreted / executed time: ~ax; interpreted with a full step trace: ~ax; steps traced ~d"
       n (py-bool (= x y)) (fmt-fixed (/ interp direct) 1) (fmt-fixed (/ traced direct) 1) steps))
(save-output (merge-pathnames "l12_self_model_lisp_output.txt" *load-truename*))
