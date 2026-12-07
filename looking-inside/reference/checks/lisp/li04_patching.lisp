;;;; Lecture IV check: patching, the K-line I predicted, and Q1 recounted.
;;;; A. Q1 recounted from the queue's q1.jsonl and q1_sanity.json.
;;;; B. A toy with Q1's shape: the verdict is read from every suffix position, each position through
;;;;    its own direction, and twin pairs also differ in pair-specific content. Directions fitted
;;;;    (top principal directions of pooled twin differences, other pairs only) are copied at every
;;;;    position; then the whole state is copied. What a K-line would have looked like (my criterion:
;;;;    an effect growing with k) is also shown, on a toy where one shared direction carries it.
;;;; C. The subspace illusion in three numbers (Makelov, Lange and Nanda 2023), as in Patching.lean.
(load (merge-pathnames "li-tools.lisp" *load-truename*))

;;; A
(let* ((rows (read-jsonl "/workspace/fidelity-experiments/results/Q1/q1.jsonl"))
       (real (remove-if-not (lambda (r) (string= (jget r "arm") "real")) rows))
       (rand (remove-if-not (lambda (r) (search "random" (jget r "arm"))) rows))
       (unrel (remove-if-not (lambda (r) (string= (jget r "arm") "unrelated_donor")) rows))
       (flips (lambda (rs) (count t rs :key (lambda (r) (jget r "verdict_flipped"))))))
  (out "A. Q1 from q1.jsonl: ~d rows; real patches ~d (flipped ~d); random-direction patches ~d (flipped ~d); unrelated-donor patches ~d (flipped ~d)"
       (length rows) (length real) (funcall flips real) (length rand) (funcall flips rand) (length unrel) (funcall flips unrel))
  (dolist (k '(1 2 4 8))
    (let ((rk (remove-if-not (lambda (r) (= k (jget r "k"))) real)))
      (out "  k=~d: ~2d real cells; median fraction of logit gap moved ~a; median later-layer closure outside V (layers 20-36, per cell median) ~a"
           k (length rk) (f3 (median (mapcar (lambda (r) (jget r "frac_logit_gap_moved")) rk)))
           (f3 (median (mapcar (lambda (r) (median (mapcar (lambda (l) (jget l "frac_closed_outside_V")) (jget r "later")))) rk))))))
  (let ((s (with-open-file (f "/workspace/fidelity-experiments/results/Q1/q1_sanity.json") (json-read f))))
    (out "  sanity (whole layer-19 state copied over the shared suffix): ~d recipients" (length s))
    (dolist (r s)
      (out "    ~22a ld ~7a -> ~7a (donor ~7a); own-difference direction only (oracle k=1): ~a~a"
           (jget r "recipient") (f2 (jget r "ld_rec")) (f2 (jget r "ld_full_copy")) (f2 (jget r "ld_don")) (f2 (jget r "ld_oracle_dir"))
           (if (/= (signum (jget r "ld_rec")) (signum (jget r "ld_full_copy"))) "   [verdict flipped by full copy]" "")))))

;;; B. Toy: D dims, T suffix positions. Each pair p has a reading direction r_{p,t} at each position;
;;; the verdict readout of a state sequence is sum_t r_{p,t} . h_t. Twins differ by content (scale 3,
;;; pair- and position-specific) plus the verdict signal +-1 along r_{p,t}. Three cases for r:
;;;   shared   : r_{p,t} = s, one direction for every pair and position (a writer, K-line-like);
;;;   positional: r_{p,t} = u_t, a different direction per position, shared across pairs;
;;;   content-gated: r_{p,t} depends on the pair's own content at t (as attention's reading would).
(seed 4)
(defparameter *d* 32) (defparameter *tt* 16) (defparameter *npairs* 9)
(defun rvec () (loop repeat *d* collect (gauss)))
(defparameter *s* (unit (rvec)))
(defparameter *u* (loop repeat *tt* collect (unit (rvec))))
(defun readout (r states) (loop for h in states for rt in r sum (dot rt h)))
(defun make-pair (case)
  (let* ((base (loop repeat *tt* collect (v* 0.5 (rvec))))
         (r (ecase case
              (:shared (loop repeat *tt* collect *s*))
              (:positional *u*)
              (:content (loop for b in base collect (unit (rvec)))))))
    (flet ((member-states (sign)
             (loop for h in base for rt in r
                   collect (v+ (v+ h (v* 3 (unit (rvec)))) (v* sign rt)))))
      (list r (member-states 1) (member-states -1)))))
(defun top-directions (diffs k)
  "Top-k principal directions of a list of vectors, by power iteration with deflation."
  (let ((dirs '()))
    (dotimes (i k)
      (let ((v (unit (rvec))))
        (dotimes (it 60)
          (let ((w (make-list *d* :initial-element 0d0)))
            (dolist (x diffs) (setf w (v+ w (v* (dot x v) x))))
            (dolist (q dirs) (setf w (v- w (v* (dot w q) q))))
            (setf v (unit w))))
        (push v dirs)))
    (reverse dirs)))
(defun random-directions (k)
  (let ((dirs '()))
    (dotimes (i k) (let ((v (rvec))) (dolist (q dirs) (setf v (v- v (v* (dot v q) q)))) (push (unit v) dirs)))
    dirs))
(defun patch-dirs (rec don dirs)
  (loop for hr in rec for hd in don
        collect (let ((h hr)) (dolist (q dirs) (setf h (v+ h (v* (dot q (v- hd hr)) q)))) h)))
(defun run-toy (label case)
  (let* ((pairs (loop repeat *npairs* collect (make-pair case))))
    (out "  ~a" label)
    (dolist (k '(1 2 4 8 16))
      (let ((moved '()) (flipped 0) (cells 0) (rmoved '()))
        (loop for p in pairs for i from 0
              do (let* ((others (loop for q in pairs for j from 0 unless (= i j) collect q))
                        (diffs (loop for q in others append (mapcar #'v- (second q) (third q))))
                        (dirs (top-directions diffs k)) (r (first p)))
                   (loop for (rec don) in (list (list (second p) (third p)) (list (third p) (second p)))
                         do (let* ((l0 (readout r rec)) (l1 (readout r don)) (lp (readout r (patch-dirs rec don dirs))))
                              (incf cells) (push (/ (- lp l0) (- l1 l0)) moved)
                              (push (/ (- (readout r (patch-dirs rec don (random-directions k))) l0) (- l1 l0)) rmoved)
                              (when (/= (signum lp) (signum l0)) (incf flipped))))))
        (out "    k=~2d fitted directions (other pairs) copied at every position: median fraction of gap moved ~a (random ~d-dim subspace: ~a; k/D = ~a); flips ~d of ~d"
             k (f3 (median moved)) k (f3 (median rmoved)) (f3 (/ k *d*)) flipped cells)))
    (let ((fl 0))
      (dolist (p pairs) (when (/= (signum (readout (first p) (third p))) (signum (readout (first p) (second p)))) (incf fl 2)))
      (out "    whole state copied at every position: flips ~d of ~d" fl (* 2 (length pairs))))))
(out "B. toy with Q1's shape (D=~d, T=~d positions, ~d pairs, both directions)" *d* *tt* *npairs*)
(run-toy "shared reading direction (a writer of the K-line kind):" :shared)
(run-toy "a different reading direction per position, shared across pairs:" :positional)
(run-toy "reading direction gated by each pair's own content (fitted directions cannot transfer):" :content)

;;; C
(flet ((out3 (s) (+ (second s) (* 3 (third s))))
       (clean (y) (list y y 0))
       (patch (v h d) (let ((c (/ (dot v (v- d h)) (dot v v)))) (v+ h (v* c v)))))
  (out "C. illusion: state (a b c), output b + 3c, clean (y y 0)")
  (dolist (y '(1 -1))
    (out "  y=~2d: clean ~a; patch along a: ~a; along c: ~a; along a+c: ~a"
         y (out3 (clean y)) (out3 (patch '(1 0 0) (clean y) (clean (- y)))) (out3 (patch '(0 0 1) (clean y) (clean (- y))))
         (out3 (patch '(1 0 1) (clean y) (clean (- y)))))))
(save-output (merge-pathnames "li04_patching_output.txt" *load-truename*))
