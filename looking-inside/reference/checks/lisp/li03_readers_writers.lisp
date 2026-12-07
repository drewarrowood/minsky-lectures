;;;; Lecture III check: decodable is not used, and used is not decodable.
;;;; A. A state whose first number codes a label the output never reads: a probe reads it perfectly;
;;;;    zeroing it, or projecting out the probe's direction (amnesic probing), changes no output.
;;;; B. The converse: the output is XOR of two signs; no linear threshold of the state reads it on more
;;;;    than 3 of the 4 corner states (exhaustive search over a grid of weights), yet it is the output.
;;;; C. Hewitt and Liang's control task in miniature: with as many dimensions as items, a least-squares
;;;;    probe fits random labels perfectly in-sample and is at chance held out.
(load (merge-pathnames "li-tools.lisp" *load-truename*))
(seed 3)

;;; A
(let* ((items (loop repeat 400 collect (let ((y (rand-int 2)) (z (gauss)))
                                         (list y (list (+ (* 2 y) -1 (* 0.2 (gauss))) z (* 0.5 (gauss)))))))
       (output (lambda (h) (if (> (+ (second h) (* 0.3 (third h))) 0) 1 0)))   ; reads h2 and h3, never h1
       (train (subseq items 0 200)) (test (subseq items 200))
       (w (lstsq-float (mapcar (lambda (it) (cons 1 (second it))) train) (mapcar #'first train)))
       (probe (lambda (h) (if (> (dot w (cons 1 h)) 1/2) 1 0)))
       (u (unit (rest w))))
  (out "A. probe weights (bias h1 h2 h3) = (~{~a~^ ~})" (mapcar #'f3 w))
  (out "  probe reads the label on held-out items: ~d of ~d" (count-if (lambda (it) (= (first it) (funcall probe (second it)))) test) (length test))
  (out "  outputs changed by zeroing h1: ~d of ~d" (count-if (lambda (it) (let ((h (second it))) (/= (funcall output h) (funcall output (cons 0 (rest h)))))) test) (length test))
  (out "  outputs changed by projecting out the probe direction (amnesic): ~d of ~d"
       (count-if (lambda (it) (let* ((h (second it)) (h2 (v- h (v* (dot u h) u)))) (/= (funcall output h) (funcall output h2)))) test) (length test))
  (out "  outputs changed by adding 10 x the probe direction: ~d of ~d (the probe direction is not exactly h1, so it leaks a little into what is read)"
       (count-if (lambda (it) (let* ((h (second it)) (h2 (v+ h (v* 10 u)))) (/= (funcall output h) (funcall output h2)))) test) (length test)))

;;; B
(let ((corners '((1 1) (1 -1) (-1 1) (-1 -1))) (best 0))
  (loop for w1 from -5 to 5
        do (loop for w2 from -5 to 5
                 do (loop for th from -10 to 10
                          do (let ((c (count-if (lambda (p) (eq (> (* (first p) (second p)) 0)
                                                                (> (+ (* w1 (first p)) (* w2 (second p))) (/ th 2))))
                                                corners)))
                               (setf best (max best c))))))
  (out "B. output = [a*b > 0] on the corners (+-1, +-1): best linear threshold of (a, b) gets ~d of 4 (grid search; Lean proves 4 is impossible)" best))

;;; C
(dolist (d '(10 40 80))
  (let* ((n 40)
         (xs (loop repeat n collect (loop repeat d collect (gauss))))
         (random-labels (loop repeat n collect (rand-int 2)))
         (real-labels (mapcar (lambda (x) (if (> (first x) 0) 1 0)) xs)))
    (flet ((fit-and-score (ys)
             (let* ((ridge 1d-3)
                    (rows (mapcar (lambda (x) (cons 1 x)) xs))
                    (p (length (first rows)))
                    ;; ridge-regularised normal equations so d >= n is solvable
                    (ata (loop for i below p collect (loop for j below p collect (+ (loop for r in rows sum (* (nth i r) (nth j r))) (if (= i j) ridge 0)))))
                    (aty (loop for i below p collect (loop for r in rows for y in ys sum (* (nth i r) y))))
                    (w (solve-float ata aty))
                    (in (count-if #'identity (mapcar (lambda (r y) (= y (if (> (dot w r) 1/2) 1 0))) rows ys)))
                    (loo (loop for i below n
                               count (let* ((tr (loop for r in rows for j from 0 unless (= j i) collect r))
                                            (ty (loop for y in ys for j from 0 unless (= j i) collect y))
                                            (a2 (loop for a below p collect (loop for b below p collect (+ (loop for r in tr sum (* (nth a r) (nth b r))) (if (= a b) ridge 0)))))
                                            (b2 (loop for a below p collect (loop for r in tr for y in ty sum (* (nth a r) y))))
                                            (w2 (solve-float a2 b2)))
                                       (= (nth i ys) (if (> (dot w2 (nth i rows)) 1/2) 1 0))))))
               (list in loo))))
      (let ((rr (fit-and-score random-labels)) (re (fit-and-score real-labels)))
        (out "C. d=~2d, n=~d: random labels in-sample ~2d/40, held-out (LOO) ~2d/40 | real label (sign of x1) in-sample ~2d/40, LOO ~2d/40; selectivity ~d"
             d n (first rr) (second rr) (first re) (second re) (- (second re) (second rr)))))))
(save-output (merge-pathnames "li03_readers_writers_output.txt" *load-truename*))
