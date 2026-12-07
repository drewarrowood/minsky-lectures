;;;; Lecture V check: Q2 recounted, and what mean ablation can and cannot tell apart.
;;;; A. Recount the single-component arm of Q2 from q2.jsonl: flips, mean shifts, and where the items end up.
;;;; B. The spread test (post hoc, labelled so in the lecture): a one-sided censor that is silent on valid
;;;;    items shifts every valid item by the same constant under mean ablation, so it leaves their spread
;;;;    (max - min of ld) unchanged. Measure the spread ratio for every component.
;;;; C. Toy: censor versus carrier versus collapse, with the real clean margins of the 16 Q2 items.
;;;; D. Toy: redundancy and self-repair, so that one-at-a-time ablation says "nothing matters".
(load (merge-pathnames "li-tools.lisp" *load-truename*))

(defvar *rows* (read-jsonl "/workspace/fidelity-experiments/results/Q2/q2.jsonl"))
(defvar *singles* (remove-if-not (lambda (r) (string= (jget r "arm") "single")) *rows*))
(defun comp-key (r) (format nil "~{~a~^ ~}" (first (jget r "comps"))))
(defun spread (xs) (- (reduce #'max xs) (reduce #'min xs)))
(defun mean (xs) (/ (reduce #'+ xs) (length xs)))

(let ((table (make-hash-table :test #'equal)))
  (dolist (r *singles*) (push r (gethash (comp-key r) table)))
  (out "A. Q2 single-component arm: ~d rows, ~d components" (length *singles*) (hash-table-count table))
  (let ((summ '()))
    (maphash (lambda (k rs)
               (let* ((inv (remove-if-not (lambda (r) (string= (jget r "set") "invalid")) rs))
                      (val (remove-if-not (lambda (r) (string= (jget r "set") "valid")) rs)))
                 (push (list k
                             (count t inv :key (lambda (r) (jget r "flipped")))
                             (count t val :key (lambda (r) (jget r "flipped")))
                             (mean (mapcar (lambda (r) (jget r "d_ld")) inv))
                             (mean (mapcar (lambda (r) (jget r "d_ld")) val))
                             (/ (spread (mapcar (lambda (r) (jget r "ld")) val)) (spread (mapcar (lambda (r) (jget r "clean_ld")) val)))
                             (/ (spread (mapcar (lambda (r) (jget r "ld")) inv)) (spread (mapcar (lambda (r) (jget r "clean_ld")) inv))))
                       summ)))
             table)
    (let ((flippers (sort (copy-list (remove-if-not (lambda (s) (> (second s) 0)) summ)) #'> :key #'second)))
      (out "  components flipping any invalid item: ~d; total invalid flips ~d of ~d cells"
           (length flippers) (reduce #'+ (mapcar #'second summ)) (* 7 (length summ)))
      (out "  total valid flips ~d of ~d cells; components flipping any valid item ~d"
           (reduce #'+ (mapcar #'third summ)) (* 9 (length summ)) (count-if (lambda (s) (> (third s) 0)) summ))
      (out "  component  inv-flips val-flips  mean-shift-inv mean-shift-val  spread-ratio-valid spread-ratio-invalid")
      (dolist (s flippers)
        (out "  ~10a ~5d ~9d ~14a ~14a ~14a ~14a" (first s) (second s) (third s) (f2 (fourth s)) (f2 (fifth s)) (f3 (sixth s)) (f3 (seventh s)))))
    (out "B. spread test over all ~d components (a one-sided censor under mean ablation keeps valid spread ratio = 1)" (length summ))
    (let ((cands (remove-if-not (lambda (s) (and (< (fourth s) -5) (< 0.8 (sixth s) 1.25))) summ)))
      (out "  components that move invalid items by more than 5 logits toward FAITHFUL on average: ~d"
           (count-if (lambda (s) (< (fourth s) -5)) summ))
      (out "  ... of which keep the valid spread within 0.8-1.25 of clean (censor-shaped): ~d ~{~a~^, ~}"
           (length cands) (mapcar #'first cands))
      (dolist (s cands)
        (out "     ~a: mean shift invalid ~a, valid ~a, valid spread ratio ~a, flips ~d/~d"
             (first s) (f2 (fourth s)) (f2 (fifth s)) (f3 (sixth s)) (second s) (third s))))
    (let ((m0 (find "mlp 0" summ :key #'first :test #'equal)) (m6 (find "mlp 6" summ :key #'first :test #'equal)))
      (out "  MLP 0 valid spread ratio ~a, invalid ~a; MLP 6 valid ~a, invalid ~a (1 = preserved, 0 = collapsed)"
           (f3 (sixth m0)) (f3 (seventh m0)) (f3 (sixth m6)) (f3 (seventh m6))))))

;;; C. Toy, with the real clean margins.
(let* ((inv (remove-duplicates (mapcar (lambda (r) (cons (jget r "id") (jget r "clean_ld")))
                                       (remove-if-not (lambda (r) (string= (jget r "set") "invalid")) *singles*)) :test #'equal))
       (val (remove-duplicates (mapcar (lambda (r) (cons (jget r "id") (jget r "clean_ld")))
                                       (remove-if-not (lambda (r) (string= (jget r "set") "valid")) *singles*)) :test #'equal))
       (iv (mapcar #'cdr inv)) (vv (mapcar #'cdr val)))
  (out "C. toy components on the 16 real clean margins (invalid ~{~a~^ ~}; valid ~{~a~^ ~})" iv vv)
  (flet ((report-toy (name s-inv s-val)
           ;; component contributes s-inv on invalid items, s-val on valid; mean over the 16 items
           (let* ((m (/ (+ (* 7 s-inv) (* 9 s-val)) 16))
                  (inv-after (mapcar (lambda (l) (+ l (- m s-inv))) iv))
                  (val-after (mapcar (lambda (l) (+ l (- m s-val))) vv)))
             (out "  ~a: mean ablation flips ~d/7 invalid, ~d/9 valid; valid shift ~a; valid spread ~a -> ~a; zero ablation valid shift ~a"
                  name (count-if (lambda (x) (< x 0)) inv-after) (count-if (lambda (x) (> x 0)) val-after)
                  (f2 (- m s-val)) (f2 (spread vv)) (f2 (spread val-after)) (f2 (- s-val))))))
    (report-toy "one-sided censor S=48 (fires on invalid only)" 48 0)
    (report-toy "two-sided carrier S=24 (+24 invalid, -24 valid)" 24 -24))
  (let* ((c -2.5)
         (inv-after (mapcar (lambda (l) (declare (ignore l)) c) iv)) (val-after (mapcar (lambda (l) (declare (ignore l)) c) vv)))
    (out "  collapse to ld = ~a for every item: flips ~d/7 invalid, ~d/9 valid; valid spread ~a -> ~a"
         c (count-if (lambda (x) (< x 0)) inv-after) (count-if (lambda (x) (> x 0)) val-after) (f2 (spread vv)) (f2 (spread val-after)))))

;;; D. Redundancy and self-repair: two copies of a detector and a downstream normaliser.
(seed 5)
(let* ((items (loop repeat 200 collect (let ((y (rand-int 2))) (list y (+ (* 2 y) -1 (* 0.3 (gauss)))))))
       (acc (lambda (use-a use-b repair)
              (/ (loop for (y x) in items
                       count (let* ((a (if use-a x 0)) (b (if use-b x 0))
                                    (sum (+ a b))
                                    ;; self-repair: a normaliser that rescales whatever survives to the usual size
                                    (out (if (and repair (or use-a use-b) (not (and use-a use-b))) (* 2 sum) sum)))
                               (= y (if (> out 0) 1 0))))
                 200.0))))
  (out "D. two redundant detectors A and B (each the same noisy copy of the label), output = A + B")
  (out "  intact ~a; ablate A ~a; ablate B ~a; ablate both ~a  (one at a time: 'neither matters')"
       (f3 (funcall acc t t nil)) (f3 (funcall acc nil t nil)) (f3 (funcall acc t nil nil)) (f3 (funcall acc nil nil nil)))
  (out "  with a normaliser that rescales a lone survivor: logit of an item with x=1: intact ~a, A ablated ~a (fully repaired)"
       (* 2 1) (* 2 (+ 0 1))))
(save-output (merge-pathnames "li05_censors_output.txt" *load-truename*))
