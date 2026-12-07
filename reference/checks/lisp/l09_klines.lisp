;;;; Lecture IX check, in Lisp: K-lines (AI Memo 516, June 1979).
;;;; A. Cross-exclusion: does a forced state persist? can it be reset? does 'drop-out' happen?
;;;; B. An accumulating K-node: conflicting feature groups cancel; what is left is the common part.
;;;; C. K-recursion: wiring needed when a new memory attaches to active K-nodes, not to every P-agent.
;;;; D. Localist K-nodes vs a distributed Willshaw net, same number of units.
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))

;;; ---------- A ----------
(defun run-from (x0 w-self w-inh &key force drive (steps 60) (force-steps 5))
  "Units with self-excitation W-SELF and mutual inhibition W-INH, threshold 0.5, clipped to [0,1].
FORCE: a unit pushed on (input 2.0) for the first FORCE-STEPS steps. DRIVE: a constant input list."
  (let ((x (mapcar (lambda (v) (float v 1d0)) x0)))
    (dotimes (tt steps x)
      (let ((total (reduce #'+ x)))
        (setf x (loop for xi in x for i from 0
                      collect (let* ((inp (+ (if (and force (= i force) (< tt force-steps)) 2d0 0d0)
                                             (if drive (nth i drive) 0d0)))
                                     (net (- (+ (- (* w-self xi) (* w-inh (- total xi))) inp) 0.5d0)))
                                (max 0d0 (min 1d0 net)))))))))

(defun show (x) (format nil "[~a]" (join (mapcar (lambda (v) (py-float (np-round v 2))) x) ", ")))

(dolist (ws '(1.6d0 0.4d0))
  (out "A. persistence, self-excitation ~a: unit 2 forced on for 5 steps, then released; after 60 steps ~a"
       (py-float ws) (show (run-from '(0 0 0 0 0) ws 1d0 :force 2))))
(dolist (inh '(1.0d0 0.0d0))
  (out "A. reset, inhibition ~a: unit 0 on and persisting; force unit 2 for 5 steps; after 60 steps ~a"
       (py-float inh) (show (run-from '(1 0 0 0 0) 1.6d0 inh :force 2))))
(out "A. drop-out: units 1 and 2 driven equally (0.8), strong inhibition: ~a"
     (show (run-from '(0 0 0 0 0) 1.6d0 1d0 :drive '(0d0 0.8d0 0.8d0 0d0 0d0))))
(out "A. unequal drive (0.9 vs 0.8): ~a" (show (run-from '(0 0 0 0 0) 1.6d0 1d0 :drive '(0d0 0.9d0 0.8d0 0d0 0d0))))
(out "A. equal drive, unit 2 starts 0.001 ahead: ~a"
     (show (run-from '(0 0 0.001d0 0 0) 1.6d0 1d0 :drive '(0d0 0.8d0 0.8d0 0d0 0d0))))
(out "A. so plain cross-exclusion never 'drops out': it picks a winner or hangs at a symmetric half-state; the memo's drop-out needs an extra conflict detector that silences the group")

;;; ---------- B ----------
(defparameter *groups* '(material legs top rigid height use))
(defparameter *instances*
  '((box   (material . "cardboard") (legs . "0") (top . "flat") (rigid . "yes") (height . "knee")  (use . "storage"))
    (chair (material . "wood")      (legs . "4") (top . "flat") (rigid . "yes") (height . "knee")  (use . "sitting"))
    (table (material . "wood")      (legs . "4") (top . "flat") (rigid . "yes") (height . "waist") (use . "eating"))))
(defun feature (name group) (cdr (assoc group (cdr (assoc name *instances*)))))

(defun accumulate (names)
  "For each feature group: if every instance agrees, keep the value; if they conflict, the whole group drops out."
  (loop for g in *groups*
        collect (let ((vals (remove-duplicates (mapcar (lambda (n) (feature n g)) names) :test #'string=)))
                  (cons g (if (= (length vals) 1) (first vals) nil)))))

(defun py-dict (alist)
  (format nil "{~a}" (join (loop for (k . v) in alist collect (format nil "'~(~a~)': ~a" k v)) ", ")))
(defun py-strs (strs) (format nil "[~a]" (join (mapcar (lambda (s) (format nil "'~(~a~)'" s)) strs) ", ")))

(dolist (names '((box) (box chair) (box chair table)))
  (let* ((acc (accumulate names))
         (kept (loop for (g . v) in acc when v collect (cons g (format nil "'~a'" v))))
         (dropped (loop for (g . v) in acc unless v collect g)))
    (out "B. 'reach higher' K-node accumulating ~a: kept ~a; dropped ~a" (py-strs names) (py-dict kept) (py-strs dropped))))
(out "B. superposition (no cancellation) of all three: ~a"
     (py-dict (loop for g in *groups*
                    collect (cons g (py-strs (sort (remove-duplicates (mapcar (lambda (n) (feature (car n) g)) *instances*)
                                                                      :test #'string=)
                                                   #'string<))))))
(let ((acc (accumulate '(box chair table)))
      (crate '((material . "metal") (legs . "0") (top . "flat") (rigid . "yes") (height . "low") (use . "storage")))
      (cushion '((top . "curved") (rigid . "no"))))
  (out "B. metal crate matches the abstraction: ~a; a cushion (rigid=no, top=curved) matches: ~a"
       (py-bool (loop for (g . v) in acc always (or (null v) (string= (cdr (assoc g crate)) v))))
       (py-bool (loop for (g . v) in acc always (or (null v) (string= (or (cdr (assoc g cushion)) v) v))))))

;;; ---------- C ----------
(let* ((rng (make-py-random 9)) (p 5000) (kbase 50)
       (population (range-list p))
       (mem (make-array 0 :adjustable t :fill-pointer t)))
  (dotimes (i kbase) (vector-push-extend (py-sample rng population 40) mem))
  (let ((direct (loop for m across mem sum (length m))) (recursive 0))
    (setf recursive direct)
    (dotimes (i 950)
      (let* ((parts (py-sample rng (range-list (length mem)) 2))
             (fresh (py-sample rng population 5))
             (m (union (union (aref mem (first parts)) (aref mem (second parts))) fresh)))
        (vector-push-extend m mem)
        (incf direct (length m))                  ; K-line wired to every active P-agent
        (incf recursive (+ 2 (length fresh)))))   ; K-line wired to the 2 active K-nodes and the 5 new P-agents
    (out "C. 1000 memories: K-lines to P-agents ~d connections; K-recursion ~d (~a); mean P-agents per late memory ~a"
         direct recursive (fmt-pct (/ recursive direct) 1)
         (fmt-fixed (np-mean (loop for i from 900 below 1000 collect (length (aref mem i)))) 0))))
(out "C. recursive expansion reproduces the direct P-set by construction (same union); cost is depth of expansion, not wiring")

;;; ---------- D ----------
(let* ((n 256) (k 8) (g (make-np-rng 3)))
  (flet ((pattern () (np-choice-noreplace g n k)))
    (dolist (m '(50 200 500 1000 2000))
      (let* ((as (loop repeat m collect (pattern)))
             (bs (loop repeat m collect (pattern)))
             (w (make-array (list n n) :element-type 'bit :initial-element 0))
             (errs 0))
        ;; store: switch on every synapse from an active input unit to an active output unit
        (loop for a in as for b in bs
              do (dolist (i b) (dolist (j a) (setf (aref w i j) 1))))
        ;; recall: an output unit fires if all k of the cue's units reach it
        (loop for a in as for b in bs
              do (dotimes (i n)
                   (let ((fires (>= (loop for j in a sum (aref w i j)) k)))
                     (unless (eq fires (and (member i b) t)) (incf errs)))))
        (let ((load (/ (loop for i below n sum (loop for j below n sum (aref w i j))) (* n n))))
          (out "D. M=~5d: Willshaw net ~dx~d, matrix load ~a, mean wrong bits per recall ~a; localist K-nodes (~d available) store it exactly: ~a"
               m n n (fmt-fixed load 2) (fmt-fixed (/ errs m) 2) n (py-bool (<= m n))))))))
(save-output (merge-pathnames "l09_klines_lisp_output.txt" *load-truename*))
