;;;; Lecture V check, in Lisp: tag systems and two-counter machines.
;;;; A. Wikipedia's 2-tag example (a->ccbaH, b->cca, c->cc from 'baa').
;;;; B. De Mol's 2-tag Collatz system (a->bc, b->a, c->aaa) for n = 1..40.
;;;; C. Post's (00, 1101) 3-tag system on every start word of length 1..14, up to 10^5 steps each.
;;;; D. A two-counter machine computing c := a+b on the packed number 2^a 3^b 5^c.
;;;; F. Break it on purpose: skip one restoring INC and watch the verification catch it.
(load (merge-pathnames "check-tools.lisp" *load-truename*))

;;; A tag system: read the first letter, delete M letters from the front, append the rule for that letter.
;;; A word is kept as a string; the 'queue' is just (subseq word m) followed by the appended rule.
(defun tag (word rules m &key halt-sym (maxsteps 100000))
  (let ((seen (make-hash-table :test #'equal)) (trace (list word)))
    (dotimes (step maxsteps (values :undecided maxsteps word (reverse trace)))
      (when (or (< (length word) m) (and halt-sym (char= (char word 0) halt-sym)))
        (return (values :halt step word (reverse trace))))
      (let ((x (char word 0)))
        (setf word (concatenate 'string (subseq word m) (cdr (assoc x rules)))))
      (when (< (length trace) 60) (push word trace))
      (when (gethash word seen) (return (values :cycle step word (reverse trace))))
      (setf (gethash word seen) t))))

(multiple-value-bind (status steps final trace)
    (tag "baa" '((#\a . "ccbaH") (#\b . "cca") (#\c . "cc")) 2 :halt-sym #\H)
  (out "A. 2-tag example from 'baa': ~(~a~) after ~d steps, final word ~a; trace ~a" status steps final (join trace)))

(defun collatz-mod (n)
  (let ((seq (list n)))
    (loop until (= n 1)
          do (setf n (if (evenp n) (floor n 2) (floor (1+ (* 3 n)) 2))) (push n seq))
    (reverse seq)))

(defun all-a-p (w) (and (plusp (length w)) (every (lambda (c) (char= c #\a)) w)))

(let ((ok t))
  (loop for n from 1 to 40
        do (let ((w (make-string n :initial-element #\a)) (vals (list n)) (steps 0))
             (loop while (and (>= (length w) 2) (< steps 1000000))
                   do (let ((x (char w 0)))
                        (setf w (concatenate 'string (subseq w 2)
                                             (ecase x (#\a "bc") (#\b "a") (#\c "aaa"))))
                        (incf steps)
                        (when (all-a-p w) (push (length w) vals))))
             (setf vals (reverse vals))
             (when (and (= (length w) 1) (all-a-p w) (/= (car (last vals)) 1))
               (setf vals (append vals (list 1))))
             (unless (equal vals (collatz-mod n)) (setf ok nil))))
  (out "B. De Mol 2-tag system reproduces the modified Collatz sequence for n = 1..40: ~a" (py-bool ok)))

(let ((halt 0) (cycle 0) (undecided 0) (slow nil))
  (loop for len from 1 to 14
        do (dolist (bits (cartesian '(#\0 #\1) len))
             (let ((word (coerce bits 'string)))
               (multiple-value-bind (status steps) (tag word '((#\0 . "00") (#\1 . "1101")) 3)
                 (ecase status (:halt (incf halt)) (:cycle (incf cycle)) (:undecided (incf undecided)))
                 (when (or (null slow) (> steps (second slow))) (setf slow (list word steps status)))))))
  (out "C. Post (00,1101), all ~d words of length 1..14, cap 10^5 steps: {'halt': ~d, 'cycle': ~d, 'undecided': ~d}; longest run: start ~a -> ~(~a~) after ~d steps"
       (+ halt cycle undecided) halt cycle undecided (first slow) (third slow) (second slow)))

;;; ---------- D: a two-counter machine ----------
;;; Instructions: (INC reg next) and (DEC reg next-if-nonzero next-if-zero) and (HALT).
(defun run2 (prog x &key (y 0) (maxsteps 100000000))
  (let ((pc 0) (steps 0) (prog (coerce prog 'vector)))
    (loop while (and (< pc (length prog)) (< steps maxsteps))
          do (let ((op (aref prog pc)))
               (incf steps)
               (case (first op)
                 (inc (if (eq (second op) 'x) (incf x) (incf y)) (setf pc (third op)))
                 (dec (let ((v (if (eq (second op) 'x) x y)))
                        (if (zerop v) (setf pc (fourth op))
                            (progn (if (eq (second op) 'x) (decf x) (decf y)) (setf pc (third op))))))
                 (halt (return)))))
    (values x y steps)))

(defun lab (fmt &rest args) (apply #'format nil fmt args))

(defun compile-transfer (p q)
  "A fragment that, with X = N and Y = 0, ends with X = N*q/p and jumps to SUCC if p divides N;
otherwise restores X = N and jumps to FAIL. Entries are (label op reg target1 target2)."
  (let ((l '()))
    (dotimes (i p)
      (push (list (lab "take~d" i) 'dec 'x (if (< (1+ i) p) (lab "take~d" (1+ i)) "give0")
                  (if (zerop i) "zero0" (lab "rem~d" i)))
            l))
    (dotimes (j q)
      (push (list (lab "give~d" j) 'inc 'y (if (< (1+ j) q) (lab "give~d" (1+ j)) "take0") nil) l))
    (push (list "zero0" 'dec 'y "back_inc" "SUCC") l)
    (push (list "back_inc" 'inc 'x "zero0" nil) l)
    (setf l (reverse l))
    ;; remainder i: put back the i units taken (i INCs), then undo the transfer
    (loop for i from 1 below p
          do (dotimes (k i)
               (setf l (append l (list (list (lab "rem~d_~d" i k) 'inc 'x
                                             (if (< (1+ k) i) (lab "rem~d_~d" i (1+ k)) "undo0") nil)))))
             (setf l (mapcar (lambda (x)
                               (if (string= (first x) (lab "rem~d_0" i))
                                   (list (lab "rem~d" i) 'inc 'x (if (> i 1) (lab "rem~d_1" i) "undo0") nil)
                                   x))
                             l)))
    ;; undo: while Y >= q: Y -= q, X += p
    (dotimes (j q)
      (setf l (append l (list (list (lab "undo~d" j) 'dec 'y (if (< (1+ j) q) (lab "undo~d" (1+ j)) "uput0")
                                    (if (zerop j) "FAIL" "ERR"))))))
    (dotimes (k p)
      (setf l (append l (list (list (lab "uput~d" k) 'inc 'x (if (< (1+ k) p) (lab "uput~d" (1+ k)) "undo0") nil)))))
    l))

(defun link (fragments)
  "Lay the fragments end to end and turn their symbolic labels into instruction numbers."
  (let ((labels (make-hash-table :test #'equal)) (flat '()) (n 0))
    (dolist (f fragments)
      (destructuring-bind (name frag succ fail) f
        (dolist (ins frag)
          (setf (gethash (lab "~a.~a" name (first ins)) labels) n)
          (push (list name ins succ fail) flat) (incf n))))
    (setf (gethash "HALT" labels) n)
    (flet ((res (name tgt succ fail)
             (cond ((null tgt) nil)
                   ((string= tgt "SUCC") (gethash succ labels))
                   ((string= tgt "FAIL") (gethash fail labels))
                   ((string= tgt "ERR") (gethash "HALT" labels))
                   (t (gethash (lab "~a.~a" name tgt) labels)))))
      (append
       (loop for (name (nil op reg t1 t2) succ fail) in (reverse flat)
             collect (if (eq op 'inc)
                         (list 'inc reg (res name t1 succ fail))
                         (list 'dec reg (res name t1 succ fail) (res name t2 succ fail))))
       (list (list 'halt))))))

(defparameter *prog*
  (link (list (list "ta" (compile-transfer 2 5) "ta.take0" "tb.take0")
              (list "tb" (compile-transfer 3 5) "tb.take0" "HALT"))))

(let ((allok t) (rows '()))
  (dotimes (a 5)
    (dotimes (b 5)
      (multiple-value-bind (x y steps) (run2 *prog* (* (expt 2 a) (expt 3 b)))
        (unless (and (= x (expt 5 (+ a b))) (= y 0)) (setf allok nil))
        (push (list a b steps) rows))))
  (out "D. two-counter program (~d instructions, INC/DEC on X,Y only) computes c := a+b on 2^a 3^b 5^c for a,b in 0..4: ~a"
       (length *prog*) (py-bool allok))
  (out "   steps for (a,b) = (0,0), (1,1), (2,2), (3,3), (4,4): ~a"
       (join (loop for (a b s) in (reverse rows) when (= a b) collect s) ", ")))

;;; ---------- F: break it on purpose ----------
(let* ((decx (loop for ins in *prog* for i from 0
                   when (and (eq (first ins) 'dec) (eq (second ins) 'x)) collect i))
       (take1 (second decx))
       (target (fourth (nth take1 *prog*)))
       (bad (copy-tree *prog*))
       (fails 0))
  (setf (nth take1 bad) (list 'dec 'x (third (nth take1 *prog*)) (third (nth target *prog*))))
  (dotimes (a 5)
    (dotimes (b 5)
      (multiple-value-bind (x y) (run2 bad (* (expt 2 a) (expt 3 b)) :maxsteps 10000000)
        (unless (and (= x (expt 5 (+ a b))) (= y 0)) (incf fails)))))
  (out "F. deliberately broken program (remainder-restore INC skipped at instruction ~d): ~d/25 cases now wrong -- the verification catches it"
       take1 fails))
(save-output (merge-pathnames "l05_machines_lisp_output.txt" *load-truename*))
