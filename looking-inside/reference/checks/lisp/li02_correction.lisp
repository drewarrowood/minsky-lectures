;;;; Lecture II check: the corrections to Lord Russell's Lecture II, run.
;;;; A. His perceptron (raw bits plus a bias, so order 1) on n-bit parity, as in his table; then the same
;;;;    rule given masks of order n, and given the n Gamba units [|X| >= j]; both converge.
;;;; B. Receptive fields of layered nets with fan-in k: exact supports, against the bound k^d.
;;;; C. "Invert both classes" (his Lecture V on Q2): recount from the queue's q2.jsonl what MLP 0 and
;;;;    MLP 6 did to the valid items.
(load (merge-pathnames "li-tools.lisp" *load-truename*))

(defun perceptron (rows ys max-epochs)
  (let ((w (make-list (length (first rows)) :initial-element 0)))
    (loop for e from 1 to max-epochs
          do (let ((errs 0))
               (loop for r in rows for y in ys
                     do (let ((p (if (> (dot w r) 0) 1 0)))
                          (unless (= p y) (incf errs) (setf w (v+ w (v* (- y p) r))))))
               (when (zerop errs) (return-from perceptron (values e 1 w)))))
    (values nil (/ (loop for r in rows for y in ys count (= y (if (> (dot w r) 0) 1 0))) (length ys)) w)))

(out "A. Rosenblatt's error-correction rule on n-bit parity, three feature sets")
(loop for n from 2 to 6
      do (let* ((xs (all-inputs n)) (ys (mapcar #'parity xs))
                (raw (mapcar (lambda (x) (cons 1 x)) xs))
                (allmasks (mapcar (lambda (x) (mapcar (lambda (s) (mask s x)) (subsets (loop for i below n collect i)))) xs))
                (gamba (mapcar (lambda (x) (cons 1 (loop for j from 1 to n collect (if (>= (reduce #'+ x) j) 1 0)))) xs)))
           (multiple-value-bind (e1 a1) (perceptron raw ys 1000)
             (multiple-value-bind (e2) (perceptron allmasks ys 20000)
               (multiple-value-bind (e3 a3 w3) (perceptron gamba ys 20000)
                 (declare (ignore a3))
                 (out "  n=~d  raw bits (order 1): ~a | masks of order n: ~a | Gamba units: ~a, weights (~{~a~^ ~})"
                      n (if e1 (format nil "converged ~d" e1) (format nil "no convergence in 1000, accuracy ~a" (f3 a1)))
                      (if e2 (format nil "converged ~d" e2) "no convergence")
                      (if e3 (format nil "converged ~d" e3) "no convergence") w3))))))

;;; B. A unit's support is a set of input indices. Inputs: (i). Node: union of children's supports.
(defun random-net-supports (n k depth width)
  "Layered net: layer 0 = n inputs; each later layer has WIDTH units, each reading K random units below."
  (let ((layer (loop for i below n collect (list i))))
    (loop repeat depth
          do (setf layer (loop repeat width
                               collect (let ((u '()))
                                         (loop repeat k do (setf u (union u (nth (rand-int (length layer)) layer))))
                                         u))))
    layer))
(defun tree-support (n k depth)
  "Best case: a k-ary tree over disjoint inputs."
  (min n (expt k depth)))
(seed 2)
(out "B. receptive fields, n = 64 inputs; random nets of width 64 (max support over units) and the k-ary tree")
(loop for k in '(2 3 4)
      do (loop for d from 1 to 6
               do (let* ((sup (random-net-supports 64 k d 64)) (mx (reduce #'max (mapcar #'length sup))))
                    (out "  fan-in ~d depth ~d: random net max support ~2d, tree ~2d, bound k^d = ~d~a"
                         k d mx (tree-support 64 k d) (expt k d)
                         (if (< (expt k d) 64) "  -> no probe on this layer reads 64-bit parity" "")))))
(out "  depth needed for 64-bit parity with fan-in 2: ~d (2^6 = 64); attention reads every earlier position, so the bound does not apply to it"
     (loop for d from 0 when (>= (expt 2 d) 64) return d))

;;; C. Q2: what MLP 0 and MLP 6 did to the valid items.
(let* ((rows (read-jsonl "/workspace/fidelity-experiments/results/Q2/q2.jsonl"))
       (singles (remove-if-not (lambda (r) (string= (jget r "arm") "single")) rows)))
  (out "C. Q2 single ablations, from q2.jsonl (~d single-component rows)" (length singles))
  (dolist (c '(0 6))
    (let* ((mine (remove-if-not (lambda (r) (let ((cs (jget r "comps"))) (and (= 1 (length cs)) (string= (first (first cs)) "mlp") (= c (second (first cs)))))) singles))
           (inv (remove-if-not (lambda (r) (string= (jget r "set") "invalid")) mine))
           (val (remove-if-not (lambda (r) (string= (jget r "set") "valid")) mine)))
      (out "  MLP ~d: invalid items ~d, flipped ~d, mean change ~a; valid items ~d, flipped ~d, mean change ~a"
           c (length inv) (count t inv :key (lambda (r) (jget r "flipped"))) (f2 (/ (reduce #'+ (mapcar (lambda (r) (jget r "d_ld")) inv)) (length inv)))
           (length val) (count t val :key (lambda (r) (jget r "flipped"))) (f2 (/ (reduce #'+ (mapcar (lambda (r) (jget r "d_ld")) val)) (length val))))
      (out "     valid items after ablation: ld from ~a to ~a (negative = still FAITHFUL); clean valid ld from ~a to ~a"
           (f2 (reduce #'min (mapcar (lambda (r) (jget r "ld")) val))) (f2 (reduce #'max (mapcar (lambda (r) (jget r "ld")) val)))
           (f2 (reduce #'min (mapcar (lambda (r) (jget r "clean_ld")) val))) (f2 (reduce #'max (mapcar (lambda (r) (jget r "clean_ld")) val))))
      (out "     invalid items after ablation: ld from ~a to ~a; clean invalid ld from ~a to ~a"
           (f2 (reduce #'min (mapcar (lambda (r) (jget r "ld")) inv))) (f2 (reduce #'max (mapcar (lambda (r) (jget r "ld")) inv)))
           (f2 (reduce #'min (mapcar (lambda (r) (jget r "clean_ld")) inv))) (f2 (reduce #'max (mapcar (lambda (r) (jget r "clean_ld")) inv)))))))
(save-output (merge-pathnames "li02_correction_output.txt" *load-truename*))
