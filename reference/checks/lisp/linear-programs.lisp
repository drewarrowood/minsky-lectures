;;;; linear-programs.lisp -- one question, asked many times in the Perceptrons checks:
;;;; is there a weight vector x with  row . x >= 1  for every row?  (x free; the 1 is the margin.)
;;;; A perceptron with masks phi_1..phi_k computes a predicate exactly when such weights exist,
;;;; with each row = sign * (phi_1(X), ..., phi_k(X), -1) for one figure X.
;;;;
;;;; Method: Farkas's lemma. The system has no solution exactly when some non-negative mixture y of the
;;;; rows adds up to the zero vector with sum(y) = 1: then 0 = y.Ax >= y.1 = 1, which is absurd.
;;;; So we look for that mixture with the simplex method, phase one: artificial variables on every
;;;; equation, minimise their sum. Optimum 0: the mixture exists, the perceptron does not.
;;;; Optimum > 0: no mixture, and the weights exist. Dense tableau, double floats, Dantzig's rule
;;;; with Bland's rule as a guard against cycling. (Python used scipy's HiGHS; the answers agree.)
;;;;
;;;; A lesson learned the hard way, and kept here: this problem is wildly degenerate (all but one
;;;; right-hand side is zero), and the plain method crawled through ten thousand pivots that went
;;;; nowhere. The old cure works: nudge every zero right-hand side by a tiny, different amount, solve
;;;; that, then put the zeros back. The artificial columns hold the basis inverse, so the true values
;;;; of the basic variables can be read off directly; if they are still non-negative the basis is
;;;; still optimal (costs don't depend on the right-hand side), and its objective is the answer.
;;;; If the nudge ever leaves a negative value, we fall back to solving without it.

(defvar *lp-trace* nil)

(defun eliminate (tab leave enter nrows ncols)
  "The pivot's inner loop: subtract multiples of the pivot row from every other row.
Declared and compiled for speed, because it is where all the time goes."
  (declare (type (simple-array double-float (* *)) tab) (type fixnum leave enter nrows ncols)
           (optimize (speed 3) (safety 0)))
  (dotimes (e nrows)
    (unless (= e leave)
      (let ((f (aref tab e enter)))
        (unless (zerop f)
          (dotimes (j ncols)
            (decf (aref tab e j) (* f (aref tab leave j)))))))))

;; Phase one on the tableau; returns the tableau's objective value read with the TRUE right-hand
;; side (0,...,0,1), or NIL if the final basis is not feasible for it.
(defun phase-one (rows perturb tol ptol)
  (let* ((rows (coerce rows 'vector))
         (m (length rows))                                 ; one mixture variable per row (figure)
         (d (length (aref rows 0)))                        ; one equation per coordinate, plus sum(y) = 1
         (neq (1+ d))
         (ncol (+ m neq))                                  ; y's, then artificials
         (tab (make-array (list (1+ neq) (1+ ncol)) :element-type 'double-float :initial-element 0d0))
         (basis (make-array neq)))
    ;; equations: for each coordinate c, sum_i y_i * rows[i][c] = 0 ; and sum_i y_i = 1
    (dotimes (i m)
      (let ((r (aref rows i)))
        (dotimes (c d) (setf (aref tab c i) (float (elt r c) 1d0)))
        (setf (aref tab d i) 1d0)))
    (dotimes (c d)
      (when perturb (setf (aref tab c ncol) (* 1d-7 (+ 1 (/ (mod (* (1+ c) 7919) 1000) 1000d0))))))
    (setf (aref tab d ncol) 1d0)
    (dotimes (e neq)
      (setf (aref tab e (+ m e)) 1d0 (aref basis e) (+ m e)))
    ;; objective row (last): minimise the sum of artificials, priced out against the starting basis
    (dotimes (j (1+ ncol))
      (setf (aref tab neq j) (if (or (< j m) (= j ncol)) (loop for e below neq sum (- (aref tab e j))) 0d0)))
    (let ((degenerate-run 0) (pivots 0))
      (loop
        (when (and *lp-trace* (zerop (mod (incf pivots) 200)))
          (format *error-output* "~&pivot ~d obj ~,6e degen ~d~%" pivots (aref tab neq ncol) degenerate-run))
        ;; entering column: most negative reduced cost (Dantzig); after a long degenerate run, the first (Bland)
        (let ((enter nil) (best (- tol)))
          (if (> degenerate-run 50)
              (setf enter (loop for j below ncol when (< (aref tab neq j) (- tol)) return j))
              (dotimes (j ncol) (when (< (aref tab neq j) best) (setf best (aref tab neq j) enter j))))
          (unless enter (return))
          ;; ratio test, two passes (after Harris): the smallest ratio with a little slack, then the
          ;; largest pivot element within it -- small pivots breed rounding error
          (let ((leave nil) (ratio 0d0) (bound nil))
            (dotimes (e neq)
              (let ((a (aref tab e enter)))
                (when (> a ptol)
                  (let ((q (/ (+ (max 0d0 (aref tab e ncol)) 1d-12) a)))
                    (when (or (null bound) (< q bound)) (setf bound q))))))
            (when bound
              (let ((best-a 0d0))
                (dotimes (e neq)
                  (let ((a (aref tab e enter)))
                    (when (and (> a ptol) (<= (/ (max 0d0 (aref tab e ncol)) a) bound) (> a best-a))
                      (setf best-a a leave e ratio (/ (max 0d0 (aref tab e ncol)) a)))))))
            (unless leave (return))             ; unbounded cannot happen in phase one; stop safely
            (if (< ratio 1d-14) (incf degenerate-run) (setf degenerate-run 0))
            (let ((pv (aref tab leave enter)))
              (dotimes (j (1+ ncol)) (setf (aref tab leave j) (/ (aref tab leave j) pv))))
            (eliminate tab leave enter (1+ neq) (1+ ncol))
            (dotimes (e neq) (when (< (aref tab e ncol) 0d0) (setf (aref tab e ncol) 0d0)))
            (setf (aref basis leave) enter)))))
    ;; true basic values = basis inverse times (0,...,0,1) = the artificial column of the last equation
    (let ((vals (loop for e below neq collect (aref tab e (+ m d)))))
      (when (every (lambda (v) (> v -1d-9)) vals)
        (loop for e below neq for v in vals when (>= (aref basis e) m) sum v)))))

(defun perceptron-weights-exist-p (rows &key (tol 1d-9) (ptol 1d-7))
  "ROWS: a list of equal-length sequences of numbers. True if some x has row . x >= 1 for all rows."
  (let ((obj (or (phase-one rows t tol ptol) (phase-one rows nil tol ptol))))
    ;; a positive optimum means no mixture of rows cancels out, so the weights exist
    (> obj 1d-7)))
