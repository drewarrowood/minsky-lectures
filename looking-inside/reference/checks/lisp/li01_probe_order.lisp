;;;; Lecture I check: a linear probe is a perceptron, so the order theorem says what it can read.
;;;; A. The signed-sum identity behind the parity theorem, exactly, for every mask of order < n.
;;;; B. Rosenblatt's error-correction rule on parity with masks of order <= k: never converges for k < n,
;;;;    converges for k = n.
;;;; C. The leave-one-out least-squares probe reading parity (Russell's Lecture II, 0 of 16): every
;;;;    left-out input is misread, for features of order 1 and of order n-1; the two LOO predictions
;;;;    agree with the hat-matrix formula (1/2 - h*y)/(1 - h), h = p/N.
;;;; D. The same probe on a Gamba layer [|X| >= j], which reads parity in-sample exactly.
(load (merge-pathnames "li-tools.lisp" *load-truename*))

(defun masks-up-to (n k) (remove-if (lambda (s) (> (length s) k)) (subsets (loop for i below n collect i))))
(defun features (x ms) (mapcar (lambda (s) (mask s x)) ms))

(out "A. signed sums  S(phi) = sum over X of (-1)^|X| * phi(X)")
(loop for n from 2 to 8
      do (let* ((xs (all-inputs n)) (ms (masks-up-to n (1- n)))
                (nonzero (count-if-not #'zerop
                                       (mapcar (lambda (s) (loop for x in xs sum (* (expt -1 (reduce #'+ x)) (mask s x)))) ms)))
                (par (loop for x in xs sum (* (expt -1 (reduce #'+ x)) (- (* 2 (parity x)) 1)))))
           (out "  n=~d: ~d masks of order < n, nonzero signed sums: ~d; signed sum of (2*parity-1): ~d"
                n (length ms) nonzero par)))

(defun perceptron-epochs (rows ys max-epochs)
  "Rosenblatt's rule on 0/1 targets. Returns epochs to converge, or NIL and the final error count."
  (let ((w (make-list (length (first rows)) :initial-element 0)))
    (loop for e from 1 to max-epochs
          do (let ((errs 0))
               (loop for r in rows for y in ys
                     do (let ((p (if (> (dot w r) 0) 1 0)))
                          (unless (= p y) (incf errs) (setf w (v+ w (v* (- y p) r))))))
               (when (zerop errs) (return-from perceptron-epochs (values e 0)))))
    (values nil (loop for r in rows for y in ys count (/= y (if (> (dot w r) 0) 1 0))))))

(out "B. error-correction rule on parity, features = masks of order <= k (the empty mask is the bias)")
(loop for n from 2 to 6
      do (let ((xs (all-inputs n)))
           (loop for k in (remove-duplicates (list 1 (1- n) n))
                 do (let ((ms (masks-up-to n k)))
                      (multiple-value-bind (e errs) (perceptron-epochs (mapcar (lambda (x) (features x ms)) xs)
                                                                       (mapcar #'parity xs) (if (= k n) 20000 300))
                        (out "  n=~d k=~d (~d masks): ~a" n k (length ms)
                             (if e (format nil "converged in ~d epochs" e)
                                 (format nil "not converged after ~d epochs, ~d of ~d inputs wrong" (if (= k n) 20000 300) errs (length xs)))))))))

(defun loo-probe (xs ys featfn)
  "Leave-one-out least squares, threshold 1/2. Returns (correct predictions-list)."
  (let ((rows (mapcar featfn xs)) (correct 0) (preds '()))
    (loop for i below (length xs)
          do (let* ((tr (loop for r in rows for j from 0 unless (= j i) collect r))
                    (ty (loop for y in ys for j from 0 unless (= j i) collect y))
                    (w (lstsq tr ty)))
               (if (null w) (push :singular preds)
                   (let ((p (dot w (nth i rows))))
                     (push p preds)
                     (when (= (if (> p 1/2) 1 0) (nth i ys)) (incf correct))))))
    (values correct (reverse preds))))

(out "C. leave-one-out least-squares probe for parity (threshold 1/2)")
(loop for (n k) in '((2 1) (3 1) (4 1) (5 1) (6 1) (7 1) (8 1) (3 2) (4 3) (5 4))
      do (let* ((xs (all-inputs n)) (ys (mapcar #'parity xs)) (ms (masks-up-to n k))
                (p (length ms)) (nn (length xs)) (h (/ p nn)))
           (multiple-value-bind (c preds) (loo-probe xs ys (lambda (x) (features x ms)))
             (let ((vals (remove-duplicates preds :test #'equal)))
               (out "  n=~d order<=~d: ~d features, LOO correct ~d of ~d; distinct LOO predictions ~{~a~^, ~}; formula (1/2-h)/(1-h) = ~a and (1/2)/(1-h) = ~a"
                    n k p c nn (sort (copy-list vals) #'<) (/ (- 1/2 h) (- 1 h)) (/ 1/2 (- 1 h)))))))

(out "D. the same probe on a Gamba layer h_j = [|X| >= j], j = 1..n, plus a bias")
(loop for n from 2 to 7
      do (let* ((xs (all-inputs n)) (ys (mapcar #'parity xs))
                (feat (lambda (x) (cons 1 (loop for j from 1 to n collect (if (>= (reduce #'+ x) j) 1 0)))))
                (w (lstsq (mapcar feat xs) ys))
                (insample (loop for x in xs for y in ys count (= y (if (> (dot w (funcall feat x)) 1/2) 1 0)))))
           (multiple-value-bind (c preds) (loo-probe xs ys feat)
             (out "  n=~d: in-sample weights ~a, correct ~d of ~d; LOO correct ~d of ~d (~d singular fits: a level seen only once)"
                  n w insample (length xs) c (length xs) (count :singular preds)))))
(save-output (merge-pathnames "li01_probe_order_output.txt" *load-truename*))
