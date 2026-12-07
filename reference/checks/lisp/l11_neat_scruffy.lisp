;;;; Lecture XI check, in Lisp: 'Logical vs. Analogical or Symbolic vs. Connectionist or Neat vs. Scruffy'.
;;;; A. The three disjunctive forms AvBvCvD, all pairs, all triples: distance by shared terms, by truth
;;;;    table, and as S(n).
;;;; B. The 'parallel paradox': k items held at once, superposed in one shared N-unit code or given N/k units each.
;;;; C. Recursion: nesting depth with a capped counter of b bits vs a stack; Dyck strings.
;;;; D. Opacity: train a small net on 'at least 2 of 8 inputs on'; can a linear probe read the count off
;;;;    its hidden layer?
;;;; Same seeds and random streams as the Python: default_rng(11) and Random(11).
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))
(load (merge-pathnames "networks.lisp" *load-truename*))
(defparameter *rng* (make-np-rng 11))
(defparameter *prng* (make-py-random 11))

;;; A. A form is a set of terms; a term is a set of letters. S(n) = "at least n of A, B, C, D".
(defun form (n) (combinations '(a b c d) n))
(defun truth (n) (mapcar (lambda (bits) (>= (reduce #'+ bits) n)) (cartesian '(0 1) 4)))
(defun jaccard (x y)
  (/ (length (intersection x y :test #'equal)) (float (length (union x y :test #'equal)) 1d0)))
(loop for (a b) in '((1 2) (2 3) (1 3))
      do (out "A. S(~d) vs S(~d): shared terms (Jaccard) ~a; terms ~d vs ~d; truth tables differ on ~d/16 inputs; as S(n) the index differs by ~d"
              a b (fmt-fixed (jaccard (form a) (form b)) 2) (length (form a)) (length (form b))
              (count nil (mapcar #'eq (truth a) (truth b))) (abs (- a b))))
(out "A. note: each form is 'at least n true' (n=1,2,3); 'exactly n true' would be a different function, e.g. exactly-1 differs from S(1) on ~d inputs"
     (loop for v in (truth 1) for bits in (cartesian '(0 1) 4) count (not (eq v (= 1 (reduce #'+ bits))))))

;;; B.
(defparameter *units* 512)
(defparameter *items* 1000)
(defparameter *trials* 300)
(defparameter *dict* (let ((d (make-array (list *items* *units*) :element-type 'fixnum)))
                       (dotimes (i *items* d) (dotimes (j *units*) (setf (aref d i j) (if (zerop (np-integers *rng* 0 2)) -1 1))))))
(defun noise () (if (< (np-random *rng*) 0.2d0) -1 1))
(defun dot-row (i v start len)
  (loop for j from 0 below len sum (* (aref *dict* i (+ start j)) (aref v j))))
(defvar *boundary-ties* 0)
(out "B. N=~d units, dictionary of ~d random items; k items must be held and read out at once (~d trials each)" *units* *items* *trials*)
(dolist (k '(1 2 4 8 16 32 64))
  (let ((ok-shared 0) (ok-part 0))
    (dotimes (trial *trials*)
      (let* ((items (np-choice-noreplace *rng* *items* k))
             (sum (make-array *units* :initial-element 0)))
        ;; shared: superpose all k noisy codes in the same units; read out the k best-matching items
        (dolist (it items)
          (dotimes (j *units*) (incf (aref sum j) (* (aref *dict* it j) (noise)))))
        (let* ((scores (loop for i below *items* collect (cons (dot-row i sum 0 *units*) i)))
               (sorted (sort scores #'> :key #'car))
               (kth (car (nth (1- k) sorted))))
          (when (and (< k *items*) (= kth (car (nth k sorted)))) (incf *boundary-ties*))
          (when (null (set-exclusive-or (mapcar #'cdr (subseq sorted 0 k)) items)) (incf ok-shared)))
        ;; partitioned: N/k units each; item j written into its own slice and read out alone
        (let ((w (floor *units* k)) (all-ok t))
          (loop for it in items for j from 0
                do (let ((noisy (make-array w)))
                     (dotimes (c w) (setf (aref noisy c) (* (aref *dict* it (+ (* j w) c)) (noise))))
                     (let ((best nil) (best-score nil))
                       (dotimes (i *items*)
                         (let ((sc (dot-row i noisy (* j w) w)))
                           (when (or (null best-score) (> sc best-score)) (setf best i best-score sc))))
                       (unless (= best it) (setf all-ok nil)))))
          (when all-ok (incf ok-part)))))
    (out "B. k=~2d: shared code (20% noise) all-k correct ~a; partitioned (~d units each, 20% noise) all-k correct ~a"
         k (fmt-fixed (/ ok-shared *trials*) 2) (floor *units* k) (fmt-fixed (/ ok-part *trials*) 2))))

;;; C. Brackets.
(defun dyck (depth-max len)
  (let ((s '()) (d 0))
    (loop while (< (length s) len)
          do (if (or (= d 0) (and (< d depth-max) (< (py-random *prng*) 0.5d0)))
                 (progn (push #\( s) (incf d))
                 (progn (push #\) s) (decf d))))
    (concatenate 'string (coerce (reverse s) 'string) (make-string d :initial-element #\)))))
(defun corrupt (s)
  (let ((i (py-randrange *prng* (length s))) (c (copy-seq s)))
    (setf (char c i) (if (char= (char s i) #\() #\) #\()) c))
(defun valid-stack (s)
  (let ((stack '()))
    (loop for ch across s
          do (cond ((char= ch #\() (push ch stack))
                   ((null stack) (return-from valid-stack nil))
                   (t (pop stack))))
    (null stack)))
(defun valid-capped (s bits)
  "A counter that saturates: a unit with BITS bits of precision."
  (let ((cap (1- (expt 2 bits))) (d 0))
    (loop for ch across s
          do (if (char= ch #\() (setf d (min (1+ d) cap))
                 (if (= d 0) (return-from valid-capped nil) (decf d))))
    (= d 0)))
(defun agreement (strings test truthv)
  (np-mean (loop for x in strings for v in truthv collect (if (eq (funcall test x) v) 1d0 0d0))))
(dolist (depth '(4 8 16 64))
  (let* ((strings (loop repeat 400 collect (dyck depth (* 4 depth))))
         (strings (append strings (mapcar #'corrupt strings)))
         (truthv (mapcar #'valid-stack strings)))
    (out "C. max depth ~3d: ~a; stack ~a" depth
         (join (loop for bits in '(2 4 8)
                     collect (format nil "~d-bit counter ~a" bits
                                     (fmt-fixed (agreement strings (lambda (x) (valid-capped x bits)) truthv) 3)))
               "; ")
         (fmt-fixed (agreement strings #'valid-stack truthv) 3))))
;; two bracket types: a counter (any precision) can't check that ']' closes '['; a stack can
(defun closer (opener) (if (char= opener #\() #\) #\]))
(defun dyck2 (depth-max len)
  (let ((s '()) (stack '()))
    (loop while (< (length s) len)
          do (if (or (null stack) (and (< (length stack) depth-max) (< (py-random *prng*) 0.5d0)))
                 (let ((c (py-choice *prng* "(["))) (push c s) (push c stack))
                 (push (closer (pop stack)) s)))
    (loop while stack do (push (closer (pop stack)) s))
    (coerce (reverse s) 'string)))
(defun swap-type (s)
  (let* ((idx (loop for ch across s for i from 0 when (find ch ")]") collect i))
         (i (py-choice *prng* idx)) (c (copy-seq s)))
    (setf (char c i) (if (char= (char s i) #\)) #\] #\))) c))
(defun valid2-stack (s)
  (let ((stack '()))
    (loop for ch across s
          do (if (find ch "([") (push ch stack)
                 (when (or (null stack) (char/= (pop stack) (if (char= ch #\)) #\( #\[)))
                   (return-from valid2-stack nil))))
    (null stack)))
(defun valid2-counter (s)
  (let ((d 0))
    (loop for ch across s do (incf d (if (find ch "([") 1 -1)) (when (< d 0) (return-from valid2-counter nil)))
    (= d 0)))
(let* ((strings (loop repeat 400 collect (dyck2 16 64)))
       (strings (append strings (mapcar #'swap-type strings)))
       (tv (mapcar #'valid2-stack strings)))
  (out "C. two bracket types, depth 16, half the strings with one closer's type swapped: unbounded counter ~a; stack ~a"
       (fmt-fixed (agreement strings #'valid2-counter tv) 3) (fmt-fixed (agreement strings #'valid2-stack tv) 3)))

;;; D. A net with 8 inputs, 16 tanh units, sigmoid output, plain gradient descent.
(let* ((n 8) (h 16) (figs (cartesian '(0 1) n)) (nf (length figs))
       (x (to-dvec (apply #'append figs)))
       (cnt (to-dvec (mapcar (lambda (f) (reduce #'+ f)) figs)))
       (y (to-dvec (mapcar (lambda (f) (if (>= (reduce #'+ f) 2) 1 0)) figs)))
       (w1 (np-normal-dvec *rng* (* n h) 0d0 0.5d0)) (b1 (dvec h))
       (w2 (np-normal-dvec *rng* h 0d0 0.5d0)) (b2 0d0) (lr 0.5d0)
       (hid (dvec (* nf h))) (z (dvec nf)) (dz (dvec nf)) (g1 (dvec (* n h))) (gb1 (dvec h)) (g2 (dvec h)))
  (dotimes (ep 4000)
    (hidden-layer x nf n w1 b1 h hid)
    (output-layer hid nf h w2 b2 z)
    (dotimes (i nf) (setf (aref dz i) (/ (- (sigmoid (aref z i)) (aref y i)) nf)))
    (backward x nf n hid h w2 dz g1 gb1 g2)
    (dotimes (i (* n h)) (decf (aref w1 i) (* lr (aref g1 i))))
    (dotimes (k h) (decf (aref b1 k) (* lr (aref gb1 k))) (decf (aref w2 k) (* lr (aref g2 k))))
    (decf b2 (* lr (reduce #'+ dz))))
  (hidden-layer x nf n w1 b1 h hid)
  (output-layer hid nf h w2 b2 z)
  (out "D. 8-input net, 16 hidden units, trained on 'at least 2 on': accuracy ~a on all 256 inputs"
       (fmt-fixed (np-mean (loop for i below nf collect (if (eq (> (sigmoid (aref z i)) 0.5d0) (> (aref y i) 0.5d0)) 1d0 0d0))) 3))
  ;; the probe: least squares from (hidden layer, 1) to the count of inputs that are on
  (let* ((a (let ((v (dvec (* nf (1+ h)))))
              (dotimes (i nf v) (dotimes (k h) (setf (aref v (+ (* i (1+ h)) k)) (aref hid (+ (* i h) k))))
                (setf (aref v (+ (* i (1+ h)) h)) 1d0))))
         (coef (least-squares a nf (1+ h) cnt))
         (pred (loop for i below nf collect (loop for k to h sum (* (aref a (+ (* i (1+ h)) k)) (aref coef k)))))
         (mu (np-mean (coerce cnt 'list)))
         (r2 (- 1 (/ (loop for p in pred for c across cnt sum (expt (- c p) 2)) (loop for c across cnt sum (expt (- c mu) 2)))))
         (cv (np-mean (loop for k below h
                            collect (let* ((col (loop for j below n collect (aref w1 (+ (* j h) k))))
                                           (m (np-mean col))
                                           (sd (sqrt (np-mean (mapcar (lambda (v) (expt (- v m) 2)) col)))))
                                      (/ sd (+ (abs m) 1d-9)))))))
    (out "D. linear probe on the hidden layer recovers the count: R^2 = ~a; rounded probe exact on ~a of inputs"
         (fmt-fixed r2 3) (fmt-fixed (np-mean (loop for p in pred for c across cnt collect (if (= (np-round p 0) c) 1d0 0d0))) 3))
    (out "D. first-layer weights per hidden unit: mean |std/mean| = ~a (0 would mean every input weighted equally, i.e. S(n) visible on the surface)"
         (fmt-fixed cv 2))))
(format *error-output* "~&(B: top-k ties at the cut, where NumPy's argsort order would decide: ~d)~%" *boundary-ties*)
(save-output (merge-pathnames "l11_neat_scruffy_lisp_output.txt" *load-truename*))
