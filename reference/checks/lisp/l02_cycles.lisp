;;;; Lecture II check, in Lisp. Minsky 1954, dissertation section 5/4.2.3 (PDF pp. 188-190).
;;;; Delay law: t[a,j+1] - t[a,j] = K - rho*(t[a,j] - t[a+1,j+1]), 0 < rho < 1, for s pulses on a cycle of
;;;; n cells. In deviations: d[a,j+1] = (1-rho) d[a,j] + rho d[a+1,j+1], with d[s+1, j+1] = d[1, j+1-n].
;;;; A. Iterate from random deviations; report the spread every two laps.
;;;; B. The lap map's eigenvalues: one of modulus 1 (the phase), the rest inside the unit circle.
;;;; C. Break it on purpose: rho = 0 and rho = 1.5.
;;;; D. The p. 5-18 arithmetic: every N >= s^2-1 is p*s + q*(s+1); the sharp threshold.
;;;; E. The p. 5-17 example: gap cycles for N = 10, F = {2, 3}.
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))

(defun unit-vector (dim i) (let ((v (make-array dim :initial-element 0d0))) (setf (aref v i) 1d0) v))
(defun combine (c1 v1 c2 v2) (map 'vector (lambda (a b) (+ (* c1 a) (* c2 b))) v1 v2))

(defun lap-matrix (s n rho)
  "Each new deviation, one lap ahead, as a linear combination of the old window of s*n deviations."
  (let* ((dim (* s n)) (new (make-hash-table :test #'equal))
         (m (make-array (list dim dim) :initial-element 0d0)))
    (flet ((idx (a j) (+ (* a n) j)))
      (loop for j from n below (* 2 n)
            do (loop for a from (1- s) downto 0
                     do (let ((prev (if (>= (1- j) n) (gethash (list a (1- j)) new) (unit-vector dim (idx a (1- j)))))
                              (ahead (if (< (1+ a) s)
                                         (gethash (list (1+ a) j) new)
                                         (let ((jj (- j n)))
                                           (if (>= jj n) (gethash (list 0 jj) new) (unit-vector dim (idx 0 jj)))))))
                          (setf (gethash (list a j) new) (combine (- 1 rho) prev rho ahead)))))
      (dotimes (a s)
        (dotimes (j n)
          (let ((row (gethash (list a (+ j n)) new)))
            (dotimes (k dim) (setf (aref m (idx a j) k) (aref row k)))))))
    m))

(defun mat-vec (m v)
  (let ((n (array-dimension m 0)))
    (coerce (loop for i below n collect (loop for k below n sum (* (aref m i k) (aref v k)))) 'vector)))

(defun spread (v s n)
  "max - min of the last column's deviations from their mean (numpy's ptp)."
  (if (<= s 1) 0d0
      (let* ((col (loop for a below s collect (aref v (+ (* a n) (1- n)))))
             (mu (/ (reduce #'+ col) s))
             (dev (mapcar (lambda (x) (- x mu)) col)))
        (- (reduce #'max dev) (reduce #'min dev)))))

;;; Eigenvalues of a real matrix: reduce to Hessenberg form by elimination, then Francis double-shift QR.
;;; (The algorithms of elmhes and hqr in Numerical Recipes, Press et al., written out with 1-based arrays.)
(defun eigenvalues (m)
  (let* ((n (array-dimension m 0)) (a (make-array (list (1+ n) (1+ n)) :initial-element 0d0))
         (wr (make-array (1+ n) :initial-element 0d0)) (wi (make-array (1+ n) :initial-element 0d0)))
    (dotimes (i n) (dotimes (j n) (setf (aref a (1+ i) (1+ j)) (aref m i j))))
    ;; elmhes
    (loop for mm from 2 below n
          do (let ((x 0d0) (i mm))
               (loop for j from mm to n
                     do (when (> (abs (aref a j (1- mm))) (abs x)) (setf x (aref a j (1- mm)) i j)))
               (when (/= i mm)
                 (loop for j from (1- mm) to n do (rotatef (aref a i j) (aref a mm j)))
                 (loop for j from 1 to n do (rotatef (aref a j i) (aref a j mm))))
               (unless (zerop x)
                 (loop for i2 from (1+ mm) to n
                       do (let ((y (aref a i2 (1- mm))))
                            (unless (zerop y)
                              (setf y (/ y x) (aref a i2 (1- mm)) y)
                              (loop for j from mm to n do (decf (aref a i2 j) (* y (aref a mm j))))
                              (loop for j from 1 to n do (incf (aref a j mm) (* y (aref a j i2))))))))))
    ;; hqr
    (let ((anorm 0d0) (nn n) (tt 0d0) (x 0d0) (y 0d0) (z 0d0) (w 0d0) (p 0d0) (q 0d0) (r 0d0) (s 0d0) (l 0) (mm 0))
      (loop for i from 1 to n do (loop for j from (max (1- i) 1) to n do (incf anorm (abs (aref a i j)))))
      (loop while (>= nn 1)
            do (let ((its 0))
                 (loop
                   (setf l (loop for ll from nn downto 2
                                 do (setf s (+ (abs (aref a (1- ll) (1- ll))) (abs (aref a ll ll))))
                                    (when (zerop s) (setf s anorm))
                                    (when (= (+ (abs (aref a ll (1- ll))) s) s)
                                      (setf (aref a ll (1- ll)) 0d0) (return ll))
                                 finally (return 1)))
                   (setf x (aref a nn nn))
                   (cond
                     ((= l nn) (setf (aref wr nn) (+ x tt) (aref wi nn) 0d0) (decf nn))
                     (t
                      (setf y (aref a (1- nn) (1- nn)) w (* (aref a nn (1- nn)) (aref a (1- nn) nn)))
                      (cond
                        ((= l (1- nn))
                         (setf p (* 0.5d0 (- y x)) q (+ (* p p) w) z (sqrt (abs q)) x (+ x tt))
                         (if (>= q 0d0)
                             (progn (setf z (+ p (float-sign p z)))
                                    (setf (aref wr (1- nn)) (+ x z) (aref wr nn) (+ x z))
                                    (unless (zerop z) (setf (aref wr nn) (- x (/ w z))))
                                    (setf (aref wi (1- nn)) 0d0 (aref wi nn) 0d0))
                             (setf (aref wr (1- nn)) (+ x p) (aref wr nn) (+ x p)
                                   (aref wi nn) z (aref wi (1- nn)) (- z)))
                         (decf nn 2))
                        (t
                         (when (>= its 200) (error "too many iterations in hqr"))
                         (when (and (plusp its) (zerop (mod its 10)))      ; exceptional shift
                           (incf tt x)
                           (loop for i from 1 to nn do (decf (aref a i i) x))
                           (setf s (+ (abs (aref a nn (1- nn))) (abs (aref a (1- nn) (- nn 2))))
                                 x (* 0.75d0 s) y x w (* -0.4375d0 s s)))
                         (incf its)
                         (setf mm (loop for m from (- nn 2) downto l
                                        do (setf z (aref a m m) r (- x z) s (- y z)
                                                 p (+ (/ (- (* r s) w) (aref a (1+ m) m)) (aref a m (1+ m)))
                                                 q (- (aref a (1+ m) (1+ m)) z r s)
                                                 r (aref a (+ m 2) (1+ m))
                                                 s (+ (abs p) (abs q) (abs r))
                                                 p (/ p s) q (/ q s) r (/ r s))
                                           (when (= m l) (return m))
                                           (let ((u (* (abs (aref a m (1- m))) (+ (abs q) (abs r))))
                                                 (v (* (abs p) (+ (abs (aref a (1- m) (1- m))) (abs z) (abs (aref a (1+ m) (1+ m)))))))
                                             (when (= (+ u v) v) (return m)))))
                         (loop for i from (+ mm 2) to nn
                               do (setf (aref a i (- i 2)) 0d0)
                                  (when (/= i (+ mm 2)) (setf (aref a i (- i 3)) 0d0)))
                         (loop for k from mm to (1- nn)
                               do (when (/= k mm)
                                    (setf p (aref a k (1- k)) q (aref a (1+ k) (1- k)) r 0d0)
                                    (when (/= k (1- nn)) (setf r (aref a (+ k 2) (1- k))))
                                    (setf x (+ (abs p) (abs q) (abs r)))
                                    (unless (zerop x) (setf p (/ p x) q (/ q x) r (/ r x))))
                                  (setf s (float-sign p (sqrt (+ (* p p) (* q q) (* r r)))))
                                  (unless (zerop s)
                                    (if (= k mm)
                                        (when (/= l mm) (setf (aref a k (1- k)) (- (aref a k (1- k)))))
                                        (setf (aref a k (1- k)) (- (* s x))))
                                    (setf p (+ p s) x (/ p s) y (/ q s) z (/ r s) q (/ q p) r (/ r p))
                                    (loop for j from k to nn
                                          do (setf p (+ (aref a k j) (* q (aref a (1+ k) j))))
                                             (when (/= k (1- nn))
                                               (incf p (* r (aref a (+ k 2) j)))
                                               (decf (aref a (+ k 2) j) (* p z)))
                                             (decf (aref a (1+ k) j) (* p y))
                                             (decf (aref a k j) (* p x)))
                                    (loop for i from l to (min nn (+ k 3))
                                          do (setf p (+ (* x (aref a i k)) (* y (aref a i (1+ k)))))
                                             (when (/= k (1- nn))
                                               (incf p (* z (aref a i (+ k 2))))
                                               (decf (aref a i (+ k 2)) (* p r)))
                                             (decf (aref a i (1+ k)) (* p q))
                                             (decf (aref a i k) p))))))))
                   (when (or (< nn 1) (>= l (1- nn))) (return))))))
    (loop for i from 1 to n collect (sqrt (+ (expt (aref wr i) 2) (expt (aref wi i) 2))))))

(defun top-three (m) (subseq (sort (eigenvalues m) #'>) 0 3))

(defparameter *g* (make-np-rng 1954))
(defun random-deviations (dim) (coerce (loop repeat dim collect (np-normal *g* 0d0 1d0)) 'vector))

(defun laps (m v s n)
  (let ((sp (list (spread v s n))))
    (dotimes (lap 12) (setf v (mat-vec m v)) (push (spread v s n) sp))
    (loop for x in (reverse sp) for i from 0 when (evenp i) collect (fmt-exp x 2))))

(dolist (sn '((2 10) (3 12) (5 17)))
  (destructuring-bind (s n) sn
    (dolist (rho '(0.3d0 0.7d0))
      (let* ((m (lap-matrix s n rho)) (ev (top-three m)) (v (random-deviations (* s n))))
        (let ((sp (laps m v s n)))
          (out "s=~d pulses, n=~d cells, rho=~a: |eigenvalues| top three ~a" s n (py-float rho) (join (mapcar (lambda (e) (fmt-fixed e 4)) ev)))
          (out "   spread of deviations at laps 0,2,4,...,12: ~a" (join sp)))))))
(out "Break it on purpose:")
(dolist (rho '(0.0d0 1.5d0))
  (let* ((m (lap-matrix 3 12 rho)) (ev (top-three m)) (v (random-deviations 36)) (sp (laps m v 3 12)))
    (out "s=3, n=12, rho=~a: |eigenvalues| top three ~a" (py-float rho) (join (mapcar (lambda (e) (fmt-fixed e 4)) ev)))
    (out "   spread at laps 0,2,...,12: ~a" (join sp))))

(out "p. 5-18 arithmetic (N = p*s + q*(s+1)):")
(let ((ok t) (sharp-ok t))
  (loop for s from 2 to 30
        do (let ((rep (make-hash-table)))
             (dotimes (p (* s s)) (dotimes (q (* s s)) (setf (gethash (+ (* p s) (* q (1+ s))) rep) t)))
             (loop for nn from (1- (* s s)) below (* s s s) unless (gethash nn rep) do (setf ok nil))
             (let ((last-missing (loop for nn from (1- (* s s)) downto 0 unless (gethash nn rep) return nn)))
               (unless (= (1+ last-missing) (- (* s s) s)) (setf sharp-ok nil)))))
  (out "   every N in [s^2-1, s^3) representable for s=2..30: ~a" (py-bool ok))
  (out "   smallest threshold that works (largest gap + 1) equals s^2 - s for all s=2..30: ~a" (py-bool sharp-ok)))

;;; E. Gap cycles: compositions of N into parts from F, counted up to rotation.
(defun compositions (rem parts)
  (if (zerop rem) (list '())
      (loop for k in parts when (<= k rem)
            nconc (mapcar (lambda (c) (cons k c)) (compositions (- rem k) parts)))))
(defun rotations (c) (loop for i below (length c) collect (append (nthcdr i c) (subseq c 0 i))))
(defun list< (a b)
  (loop for x in a for y in b do (cond ((< x y) (return t)) ((> x y) (return nil)))
        finally (return (< (length a) (length b)))))
(defun canon (c) (first (sort (rotations c) #'list<)))
(defun gaps (js &optional (n 10))
  (loop for i below (length js)
        collect (let ((g (mod (- (nth (mod (1+ i) (length js)) js) (nth i js)) n))) (if (zerop g) n g))))
(defun py-tuple (xs) (format nil "(~a)" (join xs ", ")))
(let ((nk (sort (remove-duplicates (mapcar #'canon (compositions 10 '(2 3))) :test #'equal) #'list<)))
  (out "Part E: N=10, /F/={2,3}: gap cycles up to rotation: [~a]" (join (mapcar #'py-tuple nk) ", "))
  (out "   count = ~d. The dissertation's two, as typed: (J10,J2,J4,J7) gaps ~a, (Jn=J10,J2,J5,J8) gaps ~a"
       (length nk) (py-tuple (gaps '(10 2 4 7))) (py-tuple (gaps '(10 2 5 8))))
  (out "   same necklace up to rotation? ~a" (py-bool (equal (canon (gaps '(10 2 4 7))) (canon (gaps '(10 2 5 8)))))))
(save-output (merge-pathnames "l02_cycles_lisp_output.txt" *load-truename*))
