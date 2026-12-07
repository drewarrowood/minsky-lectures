;;;; Lecture I check, in Lisp: a toy in the spirit of the SNARC (NOT a reconstruction of its circuit).
;;;; Kept from the 2011 description (Web of Stories 137): each 'neuron' passes a signal with a probability
;;;; set by a 'volume control'; a capacitor remembers recent firing and drains; a reward moves every
;;;; recently-fired control 'a little bit', more if it fired more recently; reward only, no punishment.
;;;; Task: a corridor of L junctions; the right exit advances, the wrong one sends the rat back one.
;;;; Question: how does learning depend on the capacitor's drain time tau, against L?
;;;; Random numbers: NumPy's default_rng stream, rebuilt in random-streams.lisp, same seeds.
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))

(defun run (len tau &key (trials 80) (eta 0.25d0) (cap 400) (seed 0))
  (let* ((g (make-np-rng seed))
         (right (coerce (loop repeat len collect (np-integers g 0 2)) 'vector))
         (p (make-array (list len 2) :initial-element 0.5d0))     ; the 'potentiometers'
         (decay (exp (/ -1d0 tau)))
         (steps '()))
    (dotimes (tr trials)
      (let ((trace (make-array (list len 2) :initial-element 0d0)) (pos 0) (n 0))
        (loop while (and (< pos len) (< n cap))
              do (let* ((f0 (< (np-random g) (aref p pos 0)))      ; does each of the two units fire?
                        (f1 (< (np-random g) (aref p pos 1)))
                        (a (cond ((and f0 (not f1)) 0)
                                 ((and f1 (not f0)) 1)
                                 (t (np-integers g 0 2)))))        ; both or neither: a coin decides
                   (dotimes (i len) (dotimes (j 2) (setf (aref trace i j) (* (aref trace i j) decay))))
                   (incf (aref trace pos a) 1d0)                   ; the capacitor charges
                   (setf pos (if (= a (aref right pos)) (1+ pos) (max (1- pos) 0)))
                   (incf n)))
        (when (= pos len)                                          ; the reward: move every engaged clutch
          (dotimes (i len)
            (dotimes (j 2)
              (let ((v (+ (aref p i j) (* (* eta (min (aref trace i j) 1d0)) (- 1 (aref p i j))))))
                (setf (aref p i j) (max 0.02d0 (min 0.98d0 v)))))))
        (push n steps)))
    (reverse steps)))

(defun last-ten (xs) (last xs 10))
(out "Mean steps to goal over trials 71-80 (20 seeds; cap 400). Optimal = L.")
(out "  L  | tau=0.5 | tau=2 | tau=8 | tau=32 | no learning")
(dolist (len '(2 5 10 20))
  (let ((row (loop for tau in '(0.5d0 2d0 8d0 32d0)
                   collect (np-mean (loop for s below 20 collect (np-mean (last-ten (run len tau :seed s)))))))
        (base (np-mean (loop for s below 20 collect (np-mean (last-ten (run len 1d0 :eta 0d0 :seed s)))))))
    (out " ~3d | ~a | ~a" len (join (mapcar (lambda (v) (pad-left (fmt-fixed v 1) 6)) row) " | ") (pad-left (fmt-fixed base 1) 6))))
(save-output (merge-pathnames "l01_snarc_lisp_output.txt" *load-truename*))
