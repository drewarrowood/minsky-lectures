;;;; Lecture VIII check: a hand-wired two-layer induction circuit, a backup path, and ablations.
;;;; The residual stream at position p is split into named slots (plain lists, one-hot over V tokens):
;;;;   TOK  - the token at p (embedding)
;;;;   PREV-A, PREV-B - written by layer-1 heads A and B: the token at p-1 (each attends hard to p-1)
;;;; Layer 2 has induction heads IA (reads PREV-A) and IB (reads PREV-B): the query is TOK at the last
;;;; position, keys are PREV-x at earlier positions, score = beta * match + recency * position (beta 50, recency 1: a match always wins,
;;;; and among matches the latest wins),
;;;; softmax, value = TOK at the attended position; both heads add their values to the output logits.
;;;; The rule this is built to implement is `induct` of Induction.lean; we compare the two on random sequences.
(load (merge-pathnames "li-tools.lisp" *load-truename*))
(defparameter *v* 10) (defparameter *beta* 50d0) (defparameter *recency* 1d0)
(defun onehot (k) (loop for i below *v* collect (if (= i k) 1d0 0d0)))
(defun zeros () (make-list *v* :initial-element 0d0))
(defun softmax (xs) (let* ((m (reduce #'max xs)) (es (mapcar (lambda (x) (exp (- x m))) xs)) (z (reduce #'+ es))) (mapcar (lambda (e) (/ e z)) es)))
(defun prev-slot (toks ablated)
  ;; layer-1 head: position p receives TOK(p-1); position 0 receives zeros. Ablated (zero-ablation) -> all zeros.
  (loop for p below (length toks) collect (if (or ablated (= p 0)) (zeros) (onehot (nth (1- p) toks)))))
(defun induction-head (toks prev)
  (let* ((n (length toks)) (q (onehot (nth (1- n) toks)))
         (keys (loop for p below (1- n) collect (nth p prev)))
         (scores (loop for k in keys for p from 0 collect (+ (* *beta* (dot q k)) (* *recency* p))))
         (w (softmax scores)))
    (reduce #'v+ (loop for wi in w for p from 0 collect (v* wi (onehot (nth p toks)))) :initial-value (zeros))))
(defun model (toks &key ablate-a ablate-b ablate-ia ablate-ib)
  (let ((pa (prev-slot toks ablate-a)) (pb (prev-slot toks ablate-b)))
    (v+ (if ablate-ia (zeros) (induction-head toks pa)) (if ablate-ib (zeros) (induction-head toks pb)))))
(defun argmax (xs) (let ((b 0)) (loop for x in xs for i from 0 when (> x (nth b xs)) do (setf b i)) b))
(defun margin (xs) (let* ((s (sort (copy-list xs) #'>))) (- (first s) (second s))))
;; the Lean rule, transcribed
(defun follow-after-last (tk pre)
  (let ((ans nil)) (loop for (a b) on pre while b when (= a tk) do (setf ans b)) ans))
(defun induct (s) (if (null s) nil (follow-after-last (car (last s)) (butlast s))))

(out "A. the four cases proved in Induction.lean (by decide), run through the circuit")
(dolist (s '((3 1 4 1 5 9 2 6 3) (7 8 7 9 7) (1 2 3 4) (5 6 0 0 5)))
  (let ((lg (model s)))
    (out "  ~a: induct = ~a; circuit argmax ~d, top-two margin ~a" s (induct s) (argmax lg) (f3 (margin lg)))))
(out "  (for (1 2 3 4) the rule says none; the circuit still emits an answer, and not a hesitant one: it has no way to say none)")

(defun random-seq (n) (loop repeat n collect (rand-int *v*)))
(defun agree-rate (seqs &rest keys)
  (let ((hit 0) (tot 0))
    (dolist (s seqs) (let ((r (induct s))) (when r (incf tot) (when (= r (argmax (apply #'model s keys))) (incf hit)))))
    (list hit tot)))
(seed 8)
(defparameter *seqs* (loop repeat 2000 collect (random-seq (+ 4 (rand-int 13)))))
(defparameter *rep* (loop repeat 500 collect (let ((h (random-seq 8))) (append h (butlast h (- 8 (1+ (rand-int 7))))))))
(out "B. agreement with `induct` (sequences where the rule gives an answer); 2000 random sequences, 500 repeated-half sequences")
(dolist (cfg '((intact) (prev-head-A-zeroed :ablate-a t) (induction-IA-zeroed :ablate-ia t)
               (both-prev-heads-zeroed :ablate-a t :ablate-b t) (both-induction-heads-zeroed :ablate-ia t :ablate-ib t)))
  (destructuring-bind (h1 t1) (apply #'agree-rate *seqs* (cdr cfg))
    (destructuring-bind (h2 t2) (apply #'agree-rate *rep* (cdr cfg))
      (out "  ~28a random ~4d/~4d   repeated ~3d/~3d" (string-downcase (symbol-name (car cfg))) h1 t1 h2 t2))))
(out "  chance would be about 1 in ~d; with both induction heads zeroed the logits are all 0 and argmax returns token 0 every time" *v*)

(out "C. what a one-at-a-time ablation census sees: the logit for the right answer, mean over repeated-half sequences")
(defun mean-correct-logit (&rest keys)
  (let ((xs (loop for s in *rep* for r = (induct s) when r collect (nth r (apply #'model s keys)))))
    (/ (reduce #'+ xs) (length xs))))
(out "  intact ~a; A zeroed ~a; B zeroed ~a; both zeroed ~a"
     (f3 (mean-correct-logit)) (f3 (mean-correct-logit :ablate-a t)) (f3 (mean-correct-logit :ablate-b t))
     (f3 (mean-correct-logit :ablate-a t :ablate-b t)))
(out "  Read B and C together: zeroing one layer-1 head costs some answers (its induction head, now keyless, falls back")
(out "  on recency and casts a wrong vote that ties the right one); zeroing both costs most of them. Zeroing one")
(out "  INDUCTION head costs nothing at all, because the other head carries the same vote. The single-component census")
(out "  scores IA as irrelevant; only the pair ablation shows the two are one function done twice.")
(save-output (merge-pathnames "li08_circuits_output.txt" *load-truename*))
