;;;; Lecture V check, part 2, in Lisp (numerical evidence, not proof).
;;;; Two theorems about functions on the sphere, tested on random smooth functions:
;;;;  E1. Borsuk-Ulam (n = 2): for f = (T, H): S^2 -> R^2 there is x with f(x) = f(-x).
;;;;  E2. Kakutani (1942): for one f: S^2 -> R there is an orthonormal triple u, v, w with f(u) = f(v) = f(w).
;;;;  E3. Contrast: TWO functions equal at an orthonormal triple. Not a theorem (4 conditions, and the
;;;;      rotations have only 3 dimensions), so we expect it to fail for most functions.
;;;; The search is Nelder and Mead's simplex method, written out below the way scipy does it, from
;;;; the same seeded random starts. Residuals near zero are rounding noise and differ in their
;;;; digits from the Python; what must agree is which are zero and which are not.
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))
(defparameter *rng* (make-np-rng 1950))

(defun random-function (&optional (deg 4))
  "A random polynomial of degree DEG in x, y, z: sum of C[i,j,k] x^i y^j z^k over i+j+k <= DEG."
  (let* ((s (1+ deg))
         (c (let ((v (make-array (* s s s)))) (dotimes (i (* s s s) v) (setf (aref v i) (np-standard-normal *rng*)))))
         (terms (loop for i from 0 to deg
                      nconc (loop for j from 0 to (- deg i)
                                  nconc (loop for k from 0 to (- deg i j) collect (list i j k))))))
    (lambda (p)
      (let ((sum 0))
        (loop for (i j k) in terms
              do (setf sum (+ sum (* (aref c (+ (* i s s) (* j s) k))
                                     (py-pow (first p) i) (py-pow (second p) j) (py-pow (third p) k)))))
        sum))))
(defun sphere-point (a) (destructuring-bind (th ph) a (list (* (sin th) (cos ph)) (* (sin th) (sin ph)) (cos th))))
(defun antipode (p) (mapcar #'- p))
(defun rotation (v)
  "Rodrigues: the rotation by |v| about the axis v, as three columns."
  (let ((th (sqrt (reduce #'+ (mapcar #'* v v)))))
    (if (< th 1d-12) '((1d0 0d0 0d0) (0d0 1d0 0d0) (0d0 0d0 1d0))
        (let* ((k (mapcar (lambda (x) (/ x th)) v))
               (kk (vector (vector 0d0 (- (third k)) (second k))
                           (vector (third k) 0d0 (- (first k)))
                           (vector (- (second k)) (first k) 0d0)))
               (r (make-array '(3 3))))
          (dotimes (i 3)
            (dotimes (j 3)
              (let ((k2 (loop for m below 3 sum (* (aref (aref kk i) m) (aref (aref kk m) j)))))
                (setf (aref r i j) (+ (+ (if (= i j) 1d0 0d0) (* (sin th) (aref (aref kk i) j))) (* (- 1 (cos th)) k2))))))
          (loop for j below 3 collect (loop for i below 3 collect (aref r i j)))))))

;;; Nelder-Mead, as scipy.optimize writes it (rho 1, chi 2, psi 1/2, sigma 1/2).
(defun nelder-mead (f x0 &key (xatol 1d-10) (fatol 1d-14) (maxiter 6000))
  (let* ((n (length x0))
         (sim (cons x0 (loop for k below n
                             collect (loop for xi in x0 for j from 0
                                           collect (if (= j k) (if (/= xi 0) (* 1.05d0 xi) 0.00025d0) xi)))))
         (fsim (mapcar f sim)))
    (labels ((order ()
               (let ((pairs (stable-sort (mapcar #'cons fsim sim) #'< :key #'car)))
                 (setf fsim (mapcar #'car pairs) sim (mapcar #'cdr pairs))))
             (lin (a xa b xb) (mapcar (lambda (u w) (- (* a u) (* b w))) xa xb))
             (replace-worst (x fx) (setf (car (last sim)) x (car (last fsim)) fx)))
      (order)
      (loop with iterations = 1
            while (< iterations maxiter)
            do (when (and (<= (loop for p in (rest sim) maximize (loop for u in p for w in (first sim) maximize (abs (- u w)))) xatol)
                          (<= (loop for fv in (rest fsim) maximize (abs (- (first fsim) fv))) fatol))
                 (return))
               (let* ((worst (car (last sim)))
                      (xbar (mapcar (lambda (s) (/ s n)) (reduce (lambda (a b) (mapcar #'+ a b)) (butlast sim))))
                      (xr (lin 2 xbar 1 worst)) (fxr (funcall f xr)))
                 (if (< fxr (first fsim))
                     (let* ((xe (lin 3 xbar 2 worst)) (fxe (funcall f xe)))
                       (if (< fxe fxr) (replace-worst xe fxe) (replace-worst xr fxr)))
                     (if (< fxr (nth (1- n) fsim))
                         (replace-worst xr fxr)
                         (let ((shrink nil))
                           (if (< fxr (car (last fsim)))
                               (let* ((xc (lin 1.5d0 xbar 0.5d0 worst)) (fxc (funcall f xc)))
                                 (if (<= fxc fxr) (replace-worst xc fxc) (setf shrink t)))
                               (let* ((xcc (mapcar (lambda (u w) (+ (* 0.5d0 u) (* 0.5d0 w))) xbar worst)) (fxcc (funcall f xcc)))
                                 (if (< fxcc (car (last fsim))) (replace-worst xcc fxcc) (setf shrink t))))
                           (when shrink
                             (let ((best (first sim)))
                               (setf sim (cons best (loop for p in (rest sim)
                                                          collect (mapcar (lambda (b u) (+ b (* 0.5d0 (- u b)))) best p)))
                                     fsim (cons (first fsim) (mapcar f (rest sim))))))))))
               (incf iterations)
               (order))
      (reduce #'min fsim))))

(defun best-of (objective dim &optional (starts 25))
  (loop repeat starts
        minimize (nelder-mead objective (loop repeat dim collect (np-uniform *rng* -3d0 3d0)))))

(defun np-std (xs) (let ((m (np-mean xs))) (sqrt (np-mean (mapcar (lambda (x) (py-pow (- x m) 2)) xs)))))

(let ((e1 '()) (e2 '()) (e3 '()))
  (dotimes (trial 8)
    (let* ((tf (random-function)) (hf (random-function))
           (scale (np-std (loop repeat 200 collect (funcall tf (sphere-point (list (np-uniform *rng* 0d0 6.3d0) (np-uniform *rng* 0d0 6.3d0)))))))
           (s2 (py-pow scale 2)))
      (flet ((triple (v fs)
               (destructuring-bind (u w z) (rotation v)
                 (/ (let ((sum 0)) (dolist (g fs sum)
                                     (setf sum (+ sum (+ (py-pow (- (funcall g u) (funcall g w)) 2)
                                                         (py-pow (- (funcall g w) (funcall g z)) 2))))))
                    s2))))
        (push (best-of (lambda (a) (let ((p (sphere-point a)))
                                     (/ (+ (py-pow (- (funcall tf p) (funcall tf (antipode p))) 2)
                                           (py-pow (- (funcall hf p) (funcall hf (antipode p))) 2))
                                        s2)))
                       2) e1)
        (push (best-of (lambda (v) (triple v (list tf))) 3) e2)
        (push (best-of (lambda (v) (triple v (list tf hf))) 3) e3))))
  (loop for (key name v) in (list (list "E1" "Borsuk-Ulam, 2 functions, antipodal pair" (reverse e1))
                                  (list "E2" "Kakutani, 1 function, orthonormal triple" (reverse e2))
                                  (list "E3" "NOT a theorem: 2 functions, orthonormal triple" (reverse e3)))
        do (out "~a ~a: best normalized residual, 8 random degree-4 functions: median ~a, max ~a, count below 1e-8: ~d/8"
                key name (fmt-exp (median v) 2) (fmt-exp (reduce #'max v) 2) (count-if (lambda (x) (< x 1d-8)) v))))
(save-output (merge-pathnames "l05_spheres_lisp_output.txt" *load-truename*))
