;;;; Lecture VII check, in Lisp: Rosenblatt's machine, its rule, and what back-propagation added.
;;;; A. Fixed random A-units (each a threshold of s random retina points, random +-1 weights, random
;;;;    threshold); only the output weights are free. Parity on 6 points: representable (an LP) with N units?
;;;; B. The error-correction rule on XOR: raw inputs, it cycles; with the order-2 mask x1*x2 added, it converges.
;;;; C. A two-layer net trained by back-propagation on parity, n = 2..8, 2n hidden units, 10 seeds.
;;;; D. Connectedness on a 4x4 retina: the net vs order-1 and order-2 least-squares perceptrons.
;;;; Same seeds and the same random streams as the Python (random-streams.lisp reproduces NumPy's).
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))
(load (merge-pathnames "linear-programs.lisp" *load-truename*))
(load (merge-pathnames "networks.lisp" *load-truename*))

(defparameter *rng* (make-np-rng 1958))
(defparameter *n* 6)
(defparameter *figures* (cartesian '(0 1) *n*))

;;; A. An A-unit is a list (points weights threshold); it fires when the weighted sum beats the threshold.
(defun random-a-unit (s)
  (let* ((points (np-choice-noreplace *rng* *n* s))
         (weights (loop repeat s collect (if (zerop (np-integers *rng* 0 2)) -1 1)))
         (threshold (+ (np-integers *rng* (- s) (1+ s)) 1/2)))
    (list points weights threshold)))
(defun fires-p (unit x)
  (destructuring-bind (points weights threshold) unit
    (> (loop for p in points for w in weights sum (* w (nth p x))) threshold)))
(defun representable-p (units)
  (perceptron-weights-exist-p
   (loop for x in *figures*
         collect (let ((s (if (oddp (reduce #'+ x)) 1 -1)))
                   (append (mapcar (lambda (u) (if (fires-p u x) s 0)) units) (list (- s)))))))
(out "A. parity on 6 points, fixed random A-units, only output weights free (feasible draws):~%   ~a"
     (join (loop for s in '(2 4 6)
                 collect (format nil "fan-in ~d: ~a" s
                                 (join (loop for big-n in '(8 16 32 64 128 256)
                                             collect (format nil "N=~d:~d/20" big-n
                                                             (loop repeat 20
                                                                   count (representable-p
                                                                          (loop repeat big-n collect (random-a-unit s)))))))))
           (format nil "~%   ")))

;;; B. Rosenblatt's rule. A weight vector, a bias input of 1; on a mistake add or subtract the input.
(defun perceptron-rule (features targets &optional (max-epochs 1000))
  (let ((w (make-list (1+ (length (first features))) :initial-element 0)) (seen '()))
    (loop for epoch from 1 to max-epochs
          do (let ((errors 0))
               (loop for f in features for target in targets
                     do (let* ((fb (append f '(1)))
                               (fired (> (reduce #'+ (mapcar #'* fb w)) 0)))
                          (unless (eq fired target)
                            (setf w (mapcar (lambda (wi fi) (+ wi (if target fi (- fi)))) w fb))
                            (incf errors))))
               (when (zerop errors) (return-from perceptron-rule (values "converged" epoch)))
               (when (member w seen :test #'equal)
                 (return-from perceptron-rule (values "cycle (weight vector repeats at end of epoch)" epoch)))
               (push w seen)))
    (values "no convergence" max-epochs)))
(let ((xor-in '((0 0) (0 1) (1 0) (1 1))) (xor-out '(nil t t nil)))
  (multiple-value-bind (r1 e1) (perceptron-rule xor-in xor-out)
    (multiple-value-bind (r2 e2) (perceptron-rule (mapcar (lambda (x) (append x (list (* (first x) (second x))))) xor-in) xor-out)
      (out "B. perceptron rule on XOR, raw inputs: ~a after ~d epochs; with the order-2 mask x1*x2 added: ~a after ~d epochs" r1 e1 r2 e2))))

;;; C. Back-propagation on parity.
(out "C. back-propagation, 2n tanh hidden units, parity, seeds reaching 100%: ~a"
     (join (loop for m from 2 to 8
                 collect (let* ((figs (cartesian '(0 1) m)) (nf (length figs))
                                (x (to-dvec (apply #'append figs)))
                                (y (to-dvec (mapcar (lambda (f) (if (oddp (reduce #'+ f)) 1 0)) figs))))
                           (format nil "n=~d:~d/10" m
                                   (loop for seed below 10
                                         count (let ((net (train-mlp x nf m y (* 2 m) seed)))
                                                 (every (lambda (p f) (eq p (oddp (reduce #'+ f)))) (funcall net x nf) figs))))))))

;;; D. Connectedness on 4x4.
;;; The first port built the least-squares design matrices as enormous lists and then
;;; converted them with ELT, which is quadratic in the length of a list. On the order-2
;;; matrix (about 45,875 rows by 137 columns) that never finished. The matrices are
;;; now filled directly into double-float arrays; the computation is the same.
(defun connected-p (bits)
  "Black 4-connected, empty is not connected. BITS is a list of 16 bits in row order."
  (let ((n 0))
    (loop for b in bits for k from 0 do (when (= b 1) (setf n (logior n (ash 1 k)))))
    (when (plusp n)
      (let ((start 0) (seen 0) (q 0))
        (dotimes (i 16) (when (logbitp i n) (setf start i) (return)))
        (setf seen (ash 1 start) q seen)
        (loop while (plusp q)
              do (let* ((k (1- (integer-length q))) (b (logand k 3)))
                   (setf q (logandc2 q (ash 1 k)))
                   (macrolet ((try (nn pred)
                                `(let ((j ,nn))
                                   (when (and ,pred (logbitp j n) (not (logbitp j seen)))
                                     (setf seen (logior seen (ash 1 j))
                                           q (logior q (ash 1 j)))))))
                     (try (+ k 4) (< k 12))
                     (try (- k 4) (>= k 4))
                     (try (+ k 1) (< b 3))
                     (try (- k 1) (> b 0)))))
        (= seen n)))))

(defun fill-raw-matrix (figs indices)
  (let* ((n (length indices)) (v (dvec (* n 16))))
    (dotimes (r n v)
      (let ((fig (aref figs (aref indices r))) (base (* r 16)))
        (loop for b in fig for j from 0
              do (setf (aref v (+ base j)) (float b 1d0)))))))

(defun fill-design (figs labels indices featurize)
  "Rows: FEATURIZE of the figure, then a 1 for the bias. Targets: +1 / -1."
  (let* ((n (length indices))
         (m (1+ (length (funcall featurize (aref figs 0)))))
         (f (dvec (* n m)))
         (tv (dvec n)))
    (dotimes (r n (values f n m tv))
      (let* ((i (aref indices r))
             (feat (funcall featurize (aref figs i)))
             (base (* r m)))
        (loop for x in feat for j from 0 do (setf (aref f (+ base j)) (float x 1d0)))
        (setf (aref f (+ base (1- m))) 1d0
              (aref tv r) (if (aref labels i) 1d0 -1d0))))))

(defun lsq-accuracy (w f n m figs labels indices)
  (declare (type dvec w f) (type fixnum n m) (ignore figs))
  (/ (loop for r below n
           for i = (aref indices r)
           count (eq (> (loop for j below m sum (* (aref f (+ (* r m) j)) (aref w j))) 0)
                     (aref labels i)))
     (float n 1d0)))

(let* ((figs (coerce (cartesian '(0 1) 16) 'vector))
       (labels (map 'vector #'connected-p figs))
       (perm (np-permutation *rng* 65536))
       (cut (floor (* 7 65536) 10))
       (tr (subseq perm 0 cut)) (te (subseq perm cut))
       (frac (/ (count t (map 'list (lambda (i) (aref labels i)) te)) (float (length te) 1d0)))
       (base (max frac (- 1 frac)))
       (sub (map 'vector (lambda (k) (aref tr k)) (coerce (np-choice-noreplace *rng* (length tr) 8000) 'vector))))
  (format *error-output* "~&D: ~d connected; training the net...~%" (count t labels))
  (finish-output *error-output*)
  (flet ((accuracy (preds indices)
           (/ (loop for p in preds for i across indices count (eq p (aref labels i)))
              (float (length indices) 1d0))))
    (let* ((t0 (get-internal-real-time))
           (net (train-mlp (fill-raw-matrix figs sub) 8000 16
                           (to-dvec (map 'list (lambda (i) (if (aref labels i) 1 0)) sub))
                           64 0 :epochs 1500 :lr 0.01d0))
           (acc-tr (accuracy (funcall net (fill-raw-matrix figs sub) 8000) sub))
           (acc-te (accuracy (funcall net (fill-raw-matrix figs te) (length te)) te)))
      (format *error-output* "~&D: net trained in ~,1f s; least squares...~%"
              (/ (- (get-internal-real-time) t0) (float internal-time-units-per-second 1d0)))
      (finish-output *error-output*)
      (flet ((lsq-acc (featurize)
               (multiple-value-bind (ftr ntr m tv) (fill-design figs labels tr featurize)
                 (let ((w (least-squares ftr ntr m tv)))
                   (list (lsq-accuracy w ftr ntr m figs labels tr)
                         (multiple-value-bind (fte nte m2 tv2) (fill-design figs labels te featurize)
                           (declare (ignore tv2 m2))
                           (lsq-accuracy w fte nte m figs labels te)))))))
        (let ((o1 (lsq-acc #'identity))
              (o2 (lsq-acc (lambda (x) (append x (mapcar (lambda (pr) (* (nth (first pr) x) (nth (second pr) x)))
                                                        (combinations (range-list 16) 2)))))))
          (out "D. connectedness, 4x4, ~d of 65536 figures connected; test-set majority baseline ~a~%   order-1 linear (least squares): train ~a test ~a~%   order-2 features (least squares): train ~a test ~a~%   back-propagation, 64 hidden units, 8,000 training figures: train ~a test ~a"
               (count t labels) (fmt-fixed base 3) (fmt-fixed (first o1) 3) (fmt-fixed (second o1) 3)
               (fmt-fixed (first o2) 3) (fmt-fixed (second o2) 3) (fmt-fixed acc-tr 3) (fmt-fixed acc-te 3)))))))

(save-output (merge-pathnames "l07_rosenblatt_lisp_output.txt" *load-truename*))
