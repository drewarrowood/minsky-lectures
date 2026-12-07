;;;; Lecture VI check, in Lisp: what Perceptrons proves, on small cases.
;;;; A. Parity order: for |R| = n = 1..7, the least k such that parity is a linear threshold function of
;;;;    the masks of size <= k (a linear-programming feasibility question; see linear-programs.lisp).
;;;; B. The polynomial step of the 1967 proof: after group-averaging, P(j) = sum_i c_i C(j,i) - theta must
;;;;    change sign n times on j = 0..n, so its degree is n. Exhibited for n = 6, in exact rationals.
;;;; C. Theorem 0.8: four figures X00, X01, X10, X11 on a 9 x 40 grid; every window narrower than the end
;;;;    separation sees the same multiset of patterns, so no window-local perceptron separates them.
;;;; D. The Gamba shape: parity from n order-1 threshold units [|X| >= k] with weights (-1)^(k+1).
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "linear-programs.lisp" *load-truename*))

;;; A mask is a list of points; it fires on figure X when every one of its points is black.
(defun masks-up-to (n k) (loop for r from 0 to k append (combinations (range-list n) r)))
(defun mask-value (mask x) (if (every (lambda (i) (= 1 (nth i x))) mask) 1 0))
(defun parity-rows (n k)
  "One row per figure: sign * (mask values ..., -1), sign + for odd parity, - for even."
  (let ((masks (masks-up-to n k)))
    (loop for x in (cartesian '(0 1) n)
          collect (let ((s (if (oddp (reduce #'+ x)) 1 -1)))
                    (mapcar (lambda (v) (* s v)) (append (mapcar (lambda (m) (mask-value m x)) masks) '(-1)))))))
(out "A. parity, least order of masks needed: ~a"
     (join (loop for n from 1 to 7
                 collect (format nil "n=~d: least order ~d" n
                                 (loop for k from 0 to n when (perceptron-weights-exist-p (parity-rows n k)) return k)))
           "; "))

;;; B. Symmetric form: one coefficient c_i per mask size i. Solve with every constraint tight,
;;; P(j) = s_j exactly, in rationals: c_i is the i-th finite difference of the signs.
(defun binom (n k) (if (or (< k 0) (> k n)) 0 (/ (gamma-fact n) (* (gamma-fact k) (gamma-fact (- n k))))))
(defun gamma-fact (n) (if (<= n 1) 1 (* n (gamma-fact (1- n)))))
(let* ((n 6)
       (target (loop for j from 0 to n collect (if (oddp j) 1 -1)))   ; P(j) = +1 for odd j, -1 for even
       ;; with theta = 0, sum_i c_i C(j,i) = target(j)  =>  c_i = sum_j (-1)^(i-j) C(i,j) target(j)
       (c (loop for i from 0 to n
                collect (loop for j from 0 to i sum (* (expt -1 (- i j)) (binom i j) (nth j target)))))
       (p (loop for j from 0 to n collect (loop for i from 0 to n sum (* (nth i c) (binom j i)))))
       (signs (coerce (mapcar (lambda (v) (if (plusp v) #\+ #\-)) p) 'string))
       (changes (loop for a across signs for b across (subseq signs 1) count (char/= a b))))
  (out "B. n=6 averaged solution: P(j)-theta for j=0..6 has signs ~a (~d sign changes); top coefficient c_6 = ~a (nonzero, so the size-6 mask is used)"
       signs changes (fmt-g (nth 6 c) 3))
  ;; without the size-6 coefficient: is there any c_0..c_5, theta with s_j P(j) >= 1?
  (let ((rows (loop for j from 0 to n
                    collect (let ((s (if (oddp j) 1 -1)))
                              (append (loop for i from 0 below n collect (* s (binom j i))) (list (- s)))))))
    (out "   same with masks of size <= 5 only: LP status ~a"
         (if (perceptron-weights-exist-p rows) "0 (FEASIBLE?!)" "2 (infeasible)"))))

;;; C. The four figures of Theorem 0.8.
(defparameter *h* 9)
(defparameter *w* 40)
(defun figure (left right)
  (let ((g (make-array (list *h* *w*) :element-type 'bit :initial-element 0)) (c0 4) (c1 (- *w* 5)))
    (dolist (row '(1 3 5 7)) (loop for c from c0 to c1 do (setf (aref g row c) 1)))   ; four strands
    (flet ((end (col state outward)
             (if (zerop state)
                 (progn (loop for r from 1 below 4 do (setf (aref g r col) 1))     ; join strands 1-2 and 3-4
                        (loop for r from 5 below 8 do (setf (aref g r col) 1)))
                 (let ((oc (+ col (* 2 outward))))                                ; join 2-3, and 1-4 around the outside
                   (loop for r from 3 below 6 do (setf (aref g r col) 1))
                   (loop for r from 1 below 8 do (setf (aref g r oc) 1))
                   (loop for c from (min col oc) to (max col oc) do (setf (aref g 1 c) 1 (aref g 7 c) 1))))))
      (end c0 left -1) (end c1 right 1))
    g))
(defun components (g)
  (let ((seen (make-array (list *h* *w*) :initial-element nil)) (comp 0))
    (dotimes (i *h*)
      (dotimes (j *w*)
        (when (and (= 1 (aref g i j)) (not (aref seen i j)))
          (incf comp)
          (let ((queue (list (cons i j))))
            (setf (aref seen i j) t)
            (loop while queue
                  do (destructuring-bind (a . b) (pop queue)
                       (dolist (d '((1 . 0) (-1 . 0) (0 . 1) (0 . -1)))
                         (let ((x (+ a (car d))) (y (+ b (cdr d))))
                           (when (and (< -1 x *h*) (< -1 y *w*) (= 1 (aref g x y)) (not (aref seen x y)))
                             (setf (aref seen x y) t)
                             (setf queue (append queue (list (cons x y)))))))))))))
    comp))
(defparameter *figs* (loop for k in '((0 0) (0 1) (1 0) (1 1)) collect (cons k (figure (first k) (second k)))))
(defparameter *labels* (loop for (k . g) in *figs* collect (cons k (components g))))
(out "C. components: X00=~d, X01=~d, X10=~d, X11=~d (1 = connected)"
     (cdr (assoc '(0 0) *labels* :test #'equal)) (cdr (assoc '(0 1) *labels* :test #'equal))
     (cdr (assoc '(1 0) *labels* :test #'equal)) (cdr (assoc '(1 1) *labels* :test #'equal)))

(defun windows (d) (loop for i from 0 below (max 1 (1+ (- *h* d))) nconc (loop for j from 0 to (- *w* d) collect (list i j d))))
(defun patch (g i j d)
  "What a window sees: the bits inside it, as a list (rows clipped at the grid's edge)."
  (loop for r from i below (min *h* (+ i d)) collect (loop for c from j below (+ j d) collect (aref g r c))))
(defun fig (k) (cdr (assoc k *figs* :test #'equal)))
(defun check-identity (d)
  (let ((bad 0) (nw 0))
    (dolist (win (windows d))
      (destructuring-bind (i j dd) win
        (incf nw)
        (let ((a (list (patch (fig '(0 0)) i j dd) (patch (fig '(1 1)) i j dd)))
              (b (list (patch (fig '(0 1)) i j dd) (patch (fig '(1 0)) i j dd))))
          (unless (or (and (equal (first a) (first b)) (equal (second a) (second b)))
                      (and (equal (first a) (second b)) (equal (second a) (first b))))
            (incf bad)))))
    (values nw bad)))
(defun lp-windows (d)
  "One indicator per window and per pattern seen there; one row per figure."
  (let ((feats (loop for (k) in *figs* collect (cons k '()))))
    (dolist (win (windows d))
      (destructuring-bind (i j dd) win
        (let ((pats (remove-duplicates (loop for (k . g) in *figs* collect (patch g i j dd)) :test #'equal)))
          (dolist (p pats)
            (dolist (entry feats)
              (push (if (equal (patch (fig (car entry)) i j dd) p) 1 0) (cdr entry)))))))
    (let ((m (length (cdr (first feats)))))
      (values m (perceptron-weights-exist-p
                 (loop for (k . f) in feats
                       collect (let ((s (if (= 1 (cdr (assoc k *labels* :test #'equal))) 1 -1)))
                                 (mapcar (lambda (v) (* s v)) (append (reverse f) '(-1))))))))))
(dolist (d '(9 20))
  (multiple-value-bind (nw bad) (check-identity d)
    (multiple-value-bind (m ok) (lp-windows d)
      (out "   windows ~dx~d (end separation ~d columns): ~d windows, identity fails in ~d; LP over ~d window-local indicators: ~a"
           d d (- *w* 9) nw bad m (if ok "FEASIBLE" "infeasible")))))
(multiple-value-bind (nw bad) (check-identity *w*)
  (multiple-value-bind (m ok) (lp-windows *w*)
    (declare (ignore m))
    (out "   break it on purpose, windows ~d wide (see both ends): identity fails in ~d of ~d; LP: ~a"
         *w* bad nw (if ok "FEASIBLE" "infeasible"))))

;;; D. Gamba: n units, unit k fires when at least k points are black; weights +1, -1, +1, ...
(let ((ok t))
  (loop for n from 1 to 12
        do (dolist (x (cartesian '(0 1) n))
             (let* ((s (reduce #'+ x))
                    (val (loop for k from 1 to n sum (* (expt -1 (1+ k)) (if (>= s k) 1 0)))))
               (unless (eq (> val 1/2) (oddp s)) (setf ok nil)))))
  (out "D. parity from n order-1 threshold units [|X|>=k], weights (-1)^(k+1), threshold 1/2, exhaustive n=1..12: ~a" (py-bool ok)))
(save-output (merge-pathnames "l06_theorems_lisp_output.txt" *load-truename*))
