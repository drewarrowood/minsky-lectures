;;;; networks.lisp -- the small two-layer nets of Lectures VII and XI, and least squares.
;;;; Matrices are flat double-float vectors in row order: element (i, j) of an n x m matrix is at i*m + j.
;;;; The loops are declared for speed; this is arithmetic, and Lisp will do arithmetic fast if you tell
;;;; it what kind of numbers it has. (The Python used numpy and BLAS. Sums are added in a different
;;;; order here, so the last bits of the weights differ; counts and accuracies are what get compared.)

(deftype dvec () '(simple-array double-float (*)))
(defun dvec (n &optional (init 0d0)) (make-array n :element-type 'double-float :initial-element init))
(defun to-dvec (seq)
  "Convert a list or vector to a double-float array. Walking a list with ELT is quadratic,
so this steps through a list with CDR, in linear time."
  (let* ((n (length seq)) (v (dvec n)))
    (if (listp seq)
        (loop for x in seq for i from 0 do (setf (aref v i) (float x 1d0)))
        (dotimes (i n) (setf (aref v i) (float (aref seq i) 1d0))))
    v))

(defun np-normal-dvec (g n loc scale)
  "rng.normal(loc, scale, n), one draw after another, in the order NumPy fills an array."
  (let ((v (dvec n))) (dotimes (i n v) (setf (aref v i) (np-normal g loc scale)))))

(defun hidden-layer (x n d w1 b1 h out)
  "out[i, k] = tanh(sum_j x[i, j] w1[j, k] + b1[k])"
  (declare (type dvec x w1 b1 out) (type fixnum n d h) (optimize (speed 3) (safety 0)))
  (dotimes (i n out)
    (dotimes (k h)
      (let ((s 0d0))
        (declare (type double-float s))
        (dotimes (j d) (incf s (* (aref x (+ (* i d) j)) (aref w1 (+ (* j h) k)))))
        (setf (aref out (+ (* i h) k)) (tanh (+ s (aref b1 k))))))))

(defun output-layer (hid n h w2 b2 z)
  (declare (type dvec hid w2 z) (type fixnum n h) (type double-float b2) (optimize (speed 3) (safety 0)))
  (dotimes (i n z)
    (let ((s 0d0))
      (declare (type double-float s))
      (dotimes (k h) (incf s (* (aref hid (+ (* i h) k)) (aref w2 k))))
      (setf (aref z i) (+ s b2)))))

(defun sigmoid (z) (declare (type double-float z)) (/ 1d0 (+ 1d0 (exp (- z)))))

(defun backward (x n d hid h w2 dz g1 gb1 g2)
  "Given dLoss/dz per example, the gradients for w1, b1, w2 (the output bias is just the sum of dz)."
  (declare (type dvec x hid w2 dz g1 gb1 g2) (type fixnum n d h) (optimize (speed 3) (safety 0)))
  (fill g1 0d0) (fill gb1 0d0) (fill g2 0d0)
  (dotimes (i n)
    (let ((di (aref dz i)))
      (dotimes (k h)
        (let* ((hk (aref hid (+ (* i h) k)))
               (dh (* di (aref w2 k) (- 1d0 (* hk hk)))))
          (incf (aref g2 k) (* hk di))
          (incf (aref gb1 k) dh)
          (dotimes (j d) (incf (aref g1 (+ (* j h) k)) (* (aref x (+ (* i d) j)) dh))))))))

(defun adam-step (p m v g lr ep)
  (declare (type dvec p m v g) (type double-float lr) (optimize (speed 3) (safety 0)))
  (let ((c1 (- 1d0 (the double-float (py-pow 0.9d0 (float ep 1d0)))))
        (c2 (- 1d0 (the double-float (py-pow 0.999d0 (float ep 1d0))))))
    (declare (type double-float c1 c2))
    (dotimes (i (length p))
      (let ((gi (aref g i)))
        (setf (aref m i) (+ (* 0.9d0 (aref m i)) (* 0.1d0 gi))
              (aref v i) (+ (* 0.999d0 (aref v i)) (* 0.001d0 gi gi)))
        (decf (aref p i) (/ (* lr (/ (aref m i) c1)) (+ (sqrt (/ (aref v i) c2)) 1d-8)))))))

(defun train-mlp (x n d y h seed &key (epochs 3000) (lr 0.05d0))
  "Lecture VII's net: inputs mapped to -1/+1, H tanh units, a sigmoid output, cross-entropy, Adam,
full batch. Weights from default_rng(SEED), drawn in the Python's order. Returns a predictor."
  (let* ((g (make-np-rng seed))
         (w1 (np-normal-dvec g (* d h) 0d0 1d0))
         (b1 (np-normal-dvec g h 0d0 1d0))
         (w2 (np-normal-dvec g h 0d0 (/ 1d0 (sqrt (float h 1d0)))))
         (b2 (dvec 1))
         (params (list w1 b1 w2 b2))
         (ms (mapcar (lambda (p) (dvec (length p))) params))
         (vs (mapcar (lambda (p) (dvec (length p))) params))
         (xc (let ((v (dvec (* n d)))) (dotimes (i (* n d) v) (setf (aref v i) (- (* 2 (aref x i)) 1d0)))))
         (hid (dvec (* n h))) (z (dvec n)) (dz (dvec n))
         (g1 (dvec (* d h))) (gb1 (dvec h)) (g2 (dvec h)) (gb2 (dvec 1)))
    (loop for ep from 1 to epochs
          do (hidden-layer xc n d w1 b1 h hid)
             (output-layer hid n h w2 (aref b2 0) z)
             (let ((inv (float n 1d0)))
               (declare (type double-float inv) (type dvec z y dz) (type fixnum n))
               (dotimes (i n)
                 (setf (aref dz i) (/ (- (sigmoid (max -30d0 (min 30d0 (aref z i)))) (aref y i)) inv))))
             (backward xc n d hid h w2 dz g1 gb1 g2)
             (let ((s 0d0))
               (declare (type double-float s) (type dvec dz))
               (dotimes (i n) (incf s (aref dz i)))
               (setf (aref gb2 0) s))
             (mapc (lambda (p m v gr) (adam-step p m v gr lr ep)) params ms vs (list g1 gb1 g2 gb2)))
    (lambda (xq nq)
      (let* ((xqc (let ((v (dvec (* nq d)))) (dotimes (i (* nq d) v) (setf (aref v i) (- (* 2 (aref xq i)) 1d0)))))
             (hq (hidden-layer xqc nq d w1 b1 h (dvec (* nq h))))
             (zq (output-layer hq nq h w2 (aref b2 0) (dvec nq))))
        (map 'list (lambda (zi) (> zi 0d0)) zq)))))

(defun least-squares (f n m tv)
  "Minimise |F w - t|^2 for an n x m matrix F (flat) by the normal equations and Cholesky.
F'F is m x m and, for the full-rank feature sets used here, positive definite."
  (declare (type dvec f tv) (type fixnum n m) (optimize (speed 3) (safety 0)))
  (let ((a (dvec (* m m))) (b (dvec m)))
    (dotimes (i n)
      (let ((row (* i m)))
        (dotimes (p m)
          (let ((fp (aref f (+ row p))))
            (unless (zerop fp)
              (incf (aref b p) (* fp (aref tv i)))
              (loop for q from p below m do (incf (aref a (+ (* p m) q)) (* fp (aref f (+ row q))))))))))
    (dotimes (p m) (loop for q from 0 below p do (setf (aref a (+ (* p m) q)) (aref a (+ (* q m) p)))))
    ;; Cholesky: a = L L'
    (dotimes (j m)
      (let ((s (aref a (+ (* j m) j))))
        (declare (type double-float s))
        (dotimes (k j) (decf s (expt (aref a (+ (* j m) k)) 2)))
        (setf (aref a (+ (* j m) j)) (sqrt (max s 1d-300)))
        (loop for i from (1+ j) below m
              do (let ((s2 (aref a (+ (* i m) j))))
                   (declare (type double-float s2))
                   (dotimes (k j) (decf s2 (* (aref a (+ (* i m) k)) (aref a (+ (* j m) k)))))
                   (setf (aref a (+ (* i m) j)) (/ s2 (aref a (+ (* j m) j))))))))
    ;; forward and back substitution
    (let ((w (dvec m)))
      (dotimes (i m)
        (let ((s (aref b i))) (declare (type double-float s))
          (dotimes (k i) (decf s (* (aref a (+ (* i m) k)) (aref w k))))
          (setf (aref w i) (/ s (aref a (+ (* i m) i))))))
      (loop for i from (1- m) downto 0
            do (let ((s (aref w i))) (declare (type double-float s))
                 (loop for k from (1+ i) below m do (decf s (* (aref a (+ (* k m) i)) (aref w k))))
                 (setf (aref w i) (/ s (aref a (+ (* i m) i))))))
      w)))
