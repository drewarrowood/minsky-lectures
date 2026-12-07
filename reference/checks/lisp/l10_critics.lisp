;;;; Lecture X check, in Lisp: B-brains and Critics (The Emotion Machine drafts, sec. 4-9 and 7-3).
;;;; A. A B-brain that only watches A's states: Brent's cycle detection on random finite-state A-brains.
;;;; B. A repetition Critic and a progress Critic on three traces, and a maze with a detour.
;;;; C. A B-brain on 2-counter machines: 'stuck if not halted within T'. How many of those halt later?
;;;; D. A Critic-Selector on root finding: Newton, bisection, and 'Newton until the residual stops shrinking'.
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))
(defparameter *rng* (make-py-random 10))

;;; ---------- A ----------
(defun brent (f x0)
  "Brent's algorithm: the B-brain keeps two states, a tortoise and a hare, and nothing else."
  (let ((power 1) (lam 1) (tort x0) (hare (funcall f x0)) (steps 1) (mu 0))
    (loop until (eql tort hare)
          do (when (= power lam) (setf tort hare power (* power 2) lam 0))
             (setf hare (funcall f hare)) (incf lam) (incf steps))
    (setf tort x0 hare x0)
    (dotimes (i lam) (setf hare (funcall f hare)))
    (loop until (eql tort hare) do (setf tort (funcall f tort) hare (funcall f hare)) (incf mu))
    (values mu lam steps)))

(let ((worst 0) (caught 0) (trials 2000))
  (dotimes (tr trials)
    (let* ((n (py-randint *rng* 10 5000))
           (table (coerce (loop repeat n collect (py-randrange *rng* n)) 'vector)))
      (multiple-value-bind (mu lam steps) (brent (lambda (s) (aref table s)) (py-randrange *rng* n))
        (incf caught) (setf worst (max worst (/ steps (+ mu lam)))))))
  (out "A. ~d random finite-state A-brains (10..5000 states): loop caught in ~d/~d; detection step <= ~a x (loop start + loop length); B stores 2 states"
       trials caught trials (fmt-fixed (float worst 1d0) 2)))

;;; ---------- B ----------
(defun repetition-critic (actions &optional (k 12))
  "Fires when the same action has been repeated more than K times running."
  (let ((run 1))
    (loop for i from 1 below (length actions)
          do (setf run (if (equal (nth i actions) (nth (1- i) actions)) (1+ run) 1))
             (when (> run k) (return-from repetition-critic i)))
    nil))
(defun progress-critic (dist &optional (k 6))
  "Fires when the distance to the goal has not improved for K steps."
  (let ((best (first dist)) (since 0))
    (loop for d in (rest dist) for i from 1
          do (if (< d best) (setf best d since 0) (incf since))
             (when (>= since k) (return-from progress-critic i)))
    nil))
(defun repeat-list (list times) (loop repeat times append list))
(dolist (tr (list (list "crossing the road (30 steps)" (repeat-list '("step") 30) (loop for d from 30 downto 1 collect d))
                  (list "same shelf, glasses not there" (repeat-list '("look shelf 3") 30) (repeat-list '(5) 30))
                  (list "pacing back and forth" (repeat-list '("step" "turn") 15) (append (repeat-list '(5 4 4 5) 7) '(5 4)))))
  (destructuring-bind (name acts dist) tr
    (out "B. ~32a repetition critic fires at ~a; progress critic fires at ~a"
         name (or (repetition-critic acts) "None") (or (progress-critic dist) "None"))))

(let* ((w 21) (h 11) (start '(9 . 0)) (goal '(11 . 0))
       (wall (loop for y from 0 below 9 collect (cons 10 y))))
  (flet ((bfs ()
           (let ((prev (make-hash-table :test #'equal)) (queue (list start)))
             (setf (gethash start prev) :start)
             (loop while queue
                   do (let ((c (pop queue)))
                        (when (equal c goal) (return))
                        (dolist (d '((1 . 0) (-1 . 0) (0 . 1) (0 . -1)))
                          (let ((nb (cons (+ (car c) (car d)) (+ (cdr c) (cdr d)))))
                            (when (and (< -1 (car nb) w) (< -1 (cdr nb) h)
                                       (not (member nb wall :test #'equal)) (not (gethash nb prev)))
                              (setf (gethash nb prev) c)
                              (setf queue (append queue (list nb))))))))
             (let ((path (list goal)))
               (loop until (eq (gethash (first path) prev) :start) do (push (gethash (first path) prev) path))
               path))))
    (let* ((path (bfs))
           (dist (mapcar (lambda (p) (+ (abs (- (car p) (car goal))) (abs (- (cdr p) (cdr goal))))) path)))
      (out "B. maze detour: shortest path ~d moves, Manhattan distance to goal goes ~d -> max ~d -> 0; progress critic (k=6) fires at move ~a; with true path distance it fires at ~a"
           (1- (length path)) (first dist) (reduce #'max dist) (or (progress-critic dist) "None")
           (or (progress-critic (loop for d from (1- (length path)) downto 0 collect d)) "None")))))

;;; ---------- C ----------
(defun random-program (n)
  (loop repeat n
        collect (if (< (py-random *rng*) 0.5d0)
                    (list :inc (py-randrange *rng* 2) (py-randrange *rng* (1+ n)))
                    (list :jzdec (py-randrange *rng* 2) (py-randrange *rng* (1+ n)) (py-randrange *rng* (1+ n))))))
(defun run-counter (prog limit c0)
  "Run a 2-counter program; a B-brain watches for halting and for an exact repeat of (pc, c0, c1)."
  (let ((pc 0) (c (vector c0 0)) (seen (make-hash-table :test #'equal)) (prog (coerce prog 'vector)))
    (dotimes (tt limit (values :running limit))
      (when (>= pc (length prog)) (return (values :halt tt)))
      (let ((cfg (list pc (aref c 0) (aref c 1))))
        (when (gethash cfg seen) (return (values :loop tt)))
        (setf (gethash cfg seen) t))
      (let ((ins (aref prog pc)))
        (if (eq (first ins) :inc)
            (progn (incf (aref c (second ins))) (setf pc (third ins)))
            (if (zerop (aref c (second ins)))
                (setf pc (fourth ins))
                (progn (decf (aref c (second ins))) (setf pc (third ins)))))))))

(dolist (lab (list (cons "input r0 = 0" (lambda () 0))
                   (cons "input r0 random in 0..300" (lambda () (py-randint *rng* 0 300)))))
  (let ((counts (list :halt 0 :loop 0 :running 0)) (later (list :halt 0 :loop 0 :running 0)) (halt-times '()))
    (dotimes (i 3000)
      (let* ((prog (random-program 7)) (c0 (funcall (cdr lab))))
        (let ((r (run-counter prog 200 c0)))
          (incf (getf counts r))
          (when (eq r :running)
            (multiple-value-bind (r2 t2) (run-counter prog 20000 c0)
              (incf (getf later r2))
              (when (eq r2 :halt) (push t2 halt-times)))))))
    (out "C. 3000 random 7-instruction 2-counter programs, ~a, B-brain budget 200 steps: halted ~d, exact repeat caught ~d, flagged stuck ~d"
         (car lab) (getf counts :halt) (getf counts :loop) (getf counts :running))
    (out "C.   of those flagged stuck: halted by step 20000 ~d (latest at step ~a), repeat found later ~d, still running ~d"
         (getf later :halt) (if halt-times (reduce #'max halt-times) "-") (getf later :loop) (getf later :running))))
(out "C. no budget is right for every input: the halting theorem (Lecture V) says no B-brain decides 'will A ever finish' for all A")

;;; ---------- D ----------
(defun make-problem ()
  (let* ((kind (py-choice *rng* '("smooth" "flat" "kinked")))
         (r (py-uniform *rng* -2d0 2d0)))
    (values kind
            (cond ((string= kind "smooth") (lambda (x) (* (- x r) (+ 1 (* 0.3d0 (py-pow (- x r) 2))))))
                  ((string= kind "flat") (lambda (x) (+ (* (atan (* 8 (- x r))) 0.01d0) (* 0d0 x))))  ; Newton overshoots
                  (t (lambda (x) (float-sign (- x r) (py-pow (abs (- x r)) 0.3d0)))))                 ; Newton oscillates
            r)))

(defun newton (f x steps &optional (tol 1d-9))
  (let ((evals 0))
    (dotimes (i steps)
      (let* ((h 1d-7) (fx (funcall f x)) (d (/ (- (funcall f (+ x h)) fx) h)))
        (incf evals 2)
        (when (< (abs fx) tol) (return-from newton (values x evals t)))
        (when (or (= d 0) (not (finitep d))) (return-from newton (values x evals nil)))
        (setf x (- x (/ fx d)))
        (when (or (not (finitep x)) (> (abs x) 1d6)) (return-from newton (values x evals nil)))))
    (values x evals (< (abs (funcall f x)) tol))))

(defun bisect (f a b &optional (tol 1d-9) (maxit 200))
  (let ((fa (funcall f a)) (evals 1) (m 0d0))
    (dotimes (i maxit)
      (setf m (/ (+ a b) 2))
      (let ((fm (funcall f m)))
        (incf evals)
        (when (or (< (abs fm) tol) (< (- b a) 1d-12))
          (return-from bisect (values m evals (or (< (abs fm) 1d-6) (< (- b a) 1d-12)))))
        (if (eq (< fa 0) (< fm 0)) (setf a m fa fm) (setf b m))))
    (values m evals nil)))

(defun selector (f x0)
  "Newton, with a Critic: if the residual stops shrinking, switch to bisection."
  (let* ((evals 1) (x x0) (last (abs (funcall f x))))
    (dotimes (i 30)
      (multiple-value-bind (x2 e ok) (newton f x 1)
        (incf evals e)
        (when (and ok (< (abs (funcall f x2)) 1d-9)) (return-from selector (values x2 evals t)))
        (let ((r2 (if (finitep x2) (abs (funcall f x2)) +inf+)))
          (incf evals)
          (unless (< r2 (* 0.7d0 last))
            (multiple-value-bind (m e2 ok2) (bisect f -3d0 3d0)
              (return-from selector (values m (+ evals e2) ok2))))
          (setf x x2 last r2))))
    (multiple-value-bind (m e2 ok2) (bisect f -3d0 3d0) (values m (+ evals e2) ok2))))

(with-ieee-floats
  (let ((stats (make-hash-table :test #'equal)))
    (dotimes (i 1500)
      (multiple-value-bind (kind f r) (make-problem)
        (let ((x0 (py-uniform *rng* -3d0 3d0)))
          (dolist (m (list (cons "newton" (lambda () (newton f x0 60)))
                           (cons "bisection" (lambda () (bisect f -3d0 3d0)))
                           (cons "selector" (lambda () (selector f x0)))))
            (multiple-value-bind (x e ok) (funcall (cdr m))
              (let ((ok (and ok (< (abs (- x r)) 1d-4)))
                    (s (or (gethash (list (car m) kind) stats) (setf (gethash (list (car m) kind) stats) (list 0 0 0)))))
                (incf (first s)) (when ok (incf (second s))) (incf (third s) e)))))))
    (dolist (name '("newton" "bisection" "selector"))
      (let ((parts '()) (tn 0) (tok 0) (te 0))
        (dolist (kind '("smooth" "flat" "kinked"))
          (destructuring-bind (n ok e) (gethash (list name kind) stats)
            (push (format nil "~a ~d/~d (~a evals)" kind ok n (fmt-fixed (/ e n) 0)) parts)
            (incf tn n) (incf tok ok) (incf te e)))
        (out "D. ~9a: ~a; all ~d/~d, mean evals ~a" name (join (reverse parts) "; ") tok tn (fmt-fixed (/ te tn) 0))))))
(save-output (merge-pathnames "l10_critics_lisp_output.txt" *load-truename*))
