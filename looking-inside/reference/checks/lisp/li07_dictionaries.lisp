;;;; Lecture VII check: a sparse autoencoder trained twice in Lisp, with a random-dictionary baseline.
;;;; Ground truth: G = 8 true feature directions in d = 4 dimensions (random unit vectors); each sample turns
;;;; on each feature with probability 0.08 at magnitude uniform [0.5,1.5]; x = sum of active features.
;;;; SAE: f = ReLU(E x + c), xhat = D f (columns of D kept at unit norm), loss |x - xhat|^2 + lam * sum f.
;;;; Width 8 and width 16. Two seeds each. We report:
;;;;   recovery: for each true feature, best |cos| with any decoder column (mean over features, and count > 0.9);
;;;;   agreement: for each column of seed A, best |cos| with any column of seed B (mean, count > 0.9);
;;;;   the same for a random dictionary of the same width (the baseline a lecture must beat);
;;;;   part B: the chance level of a random dictionary as the dimension grows (no training);
;;;;   reconstruction: fraction of variance unexplained on fresh samples, and mean active atoms per sample.
(load (merge-pathnames "li-tools.lisp" *load-truename*))
(defparameter *d* 4) (defparameter *g* 8)
(seed 77)
(defparameter *truth* (loop repeat *g* collect (unit (loop repeat *d* collect (gauss)))))
(defun sample ()
  (let ((x (make-list *d* :initial-element 0d0)))
    (dolist (f *truth* x)
      (when (< (rand01) 0.08) (setf x (v+ x (v* (+ 0.5 (rand01)) f)))))))
(defun col (m j) (loop for i below (array-dimension m 0) collect (aref m i j)))
(defun train-sae (width seed-n &key (steps 30000) (lr 0.02d0) (lam 0.05d0))
  (seed seed-n)
  (let ((e (make-array (list width *d*))) (c (make-array width :initial-element 0d0))
        (dd (make-array (list *d* width))))
    (dotimes (j width)
      (let ((u (unit (loop repeat *d* collect (gauss)))))
        (loop for i below *d* for ui in u do (setf (aref dd i j) ui (aref e j i) ui))))
    (dotimes (s steps)
      (let* ((x (sample))
             (pre (loop for j below width collect (+ (aref c j) (loop for i below *d* for xi in x sum (* (aref e j i) xi)))))
             (f (mapcar (lambda (p) (max 0d0 p)) pre))
             (xh (loop for i below *d* collect (loop for j below width for fj in f sum (* (aref dd i j) fj))))
             (r (v- xh x)))
        ;; gradient: dL/dxh = 2r ; dL/df_j = 2 D_j . r + lam ; through ReLU
        (let ((df (loop for j below width for fj in f
                        collect (if (> fj 0) (+ (* 2 (loop for i below *d* for ri in r sum (* (aref dd i j) ri))) lam) 0d0))))
          (loop for j below width for fj in f for dfj in df do
            (dotimes (i *d*) (decf (aref dd i j) (* lr 2 (nth i r) fj)))
            (decf (aref c j) (* lr dfj))
            (loop for i below *d* for xi in x do (decf (aref e j i) (* lr dfj xi))))
          ;; renormalise decoder columns
          (dotimes (j width)
            (let ((n (norm2 (col dd j))))
              (when (> n 0) (dotimes (i *d*) (setf (aref dd i j) (/ (aref dd i j) n)))))))))
    (list e c dd width)))
(defun cols-of (sae) (loop for j below (fourth sae) collect (col (third sae) j)))
(defun best-cos (v vs) (loop for w in vs maximize (abs (dot v w))))
(defun summarize (label from to)
  (let ((bs (mapcar (lambda (v) (best-cos v to)) from)))
    (format nil "~a mean best |cos| ~a, ~d of ~d above 0.9" label (f3 (/ (reduce #'+ bs) (length bs)))
            (count-if (lambda (b) (> b 0.9)) bs) (length bs))))
(defun fvu-and-l0 (sae)
  (seed 999)
  (destructuring-bind (e c dd width) sae
    (let ((err 0) (tot 0) (l0 0) (n 2000) (xs '()))
      (dotimes (s n) (push (sample) xs))
      (let ((mean (v* (/ 1 n) (reduce #'v+ xs))))
        (dolist (x xs)
          (let* ((f (loop for j below width collect (max 0d0 (+ (aref c j) (loop for i below *d* for xi in x sum (* (aref e j i) xi))))))
                 (xh (loop for i below *d* collect (loop for j below width for fj in f sum (* (aref dd i j) fj)))))
            (incf l0 (count-if #'plusp f))
            (incf err (dot (v- xh x) (v- xh x))) (incf tot (dot (v- x mean) (v- x mean))))))
      (list (/ err tot) (/ l0 (float n))))))

(out "Ground truth: ~d features in ~d dimensions; largest |cos| between true features ~a" *g* *d*
     (f3 (loop for (a . more) on *truth* maximize (loop for b in more maximize (abs (dot a b))))))
(dolist (width '(8 16))
  (let* ((a (train-sae width 1)) (b (train-sae width 2))
         (ca (cols-of a)) (cb (cols-of b))
         (rnd (progn (seed 5) (loop repeat width collect (unit (loop repeat *d* collect (gauss)))))))
    (out "width ~d:" width)
    (out "  seed 1: FVU ~a, mean active atoms ~a" (f3 (first (fvu-and-l0 a))) (f2 (second (fvu-and-l0 a))))
    (out "  seed 2: FVU ~a, mean active atoms ~a" (f3 (first (fvu-and-l0 b))) (f2 (second (fvu-and-l0 b))))
    (out "  recovery of true features, seed 1: ~a" (summarize "" *truth* ca))
    (out "  recovery of true features, seed 2: ~a" (summarize "" *truth* cb))
    (out "  recovery by a RANDOM dictionary:   ~a" (summarize "" *truth* rnd))
    (out "  agreement seed 1 -> seed 2:        ~a" (summarize "" ca cb))
    (out "  agreement random -> seed 2:        ~a" (summarize "" rnd cb))))
(out "B. how good is a random dictionary by chance? mean over 200 random unit 'true' vectors of the best |cos| with W random unit atoms")
(seed 31)
(dolist (case '((4 8) (4 16) (64 128) (64 1024) (512 1024) (512 8192)))
  (destructuring-bind (dd w) case
    (let* ((atoms (loop repeat w collect (unit (loop repeat dd collect (gauss)))))
           (bs (loop repeat 200 collect (best-cos (unit (loop repeat dd collect (gauss))) atoms))))
      (out "  d=~4d atoms=~5d: mean best |cos| ~a; fraction above 0.9: ~a" dd w
           (f3 (/ (reduce #'+ bs) 200)) (f3 (/ (count-if (lambda (b) (> b 0.9)) bs) 200.0))))))
(save-output (merge-pathnames "li07_dictionaries_output.txt" *load-truename*))
