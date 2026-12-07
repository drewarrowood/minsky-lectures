;;;; Lecture III check, in Lisp: two claims from "Steps Toward Artificial Intelligence" (1961).
;;;; A. The mesa phenomenon: a hill-climber on a hidden 30-bit string, with a smooth success function
;;;;    (bits matched) and with 'mesa' functions (leading blocks matched exactly).
;;;; B. Planning by islands: the 10^20 arithmetic, then blind search vs search with subgoals.
;;;; Random numbers: Python's Mersenne Twister, rebuilt in random-streams.lisp, same seeds.
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))

(defun run-climber (e &key (n 30) (budget 200000) (seed 0) strict)
  "Flip one random bit; keep the flip if E did not get worse (or, if STRICT, only if it got better)."
  (let* ((rng (make-py-random seed))
         (target (coerce (loop repeat n collect (py-randint rng 0 1)) 'vector))
         (x (coerce (loop repeat n collect (py-randint rng 0 1)) 'vector))
         (best (funcall e x target)))
    (loop for tt from 1 to budget
          do (let ((i (py-randrange rng n)))
               (setf (aref x i) (logxor (aref x i) 1))
               (let ((v (funcall e x target)))
                 (if (or (> v best) (and (= v best) (not strict)))
                     (setf best v)
                     (setf (aref x i) (logxor (aref x i) 1)))))
             (when (equalp x target) (return-from run-climber tt)))
    nil))

(defun e-smooth (x tg) (count t (map 'list #'= x tg)))
(defun e-mesa (x tg block)
  "How many leading blocks of BLOCK bits are exactly right: flat until a whole block is right."
  (loop for j from 0 below (length x) by block
        while (equalp (subseq x j (min (length x) (+ j block))) (subseq tg j (min (length tg) (+ j block))))
        count t))

(dolist (c (list (list "smooth (bits matched)" #'e-smooth nil)
                 (list "mesa, 5-bit blocks" (lambda (x tg) (e-mesa x tg 5)) nil)
                 (list "mesa, 10-bit blocks" (lambda (x tg) (e-mesa x tg 10)) nil)
                 (list "mesa, 15-bit blocks" (lambda (x tg) (e-mesa x tg 15)) nil)
                 (list "smooth, strict climber (no sideways moves)" #'e-smooth t)
                 (list "mesa 5-bit, strict climber (no sideways moves)" (lambda (x tg) (e-mesa x tg 5)) t)))
  (destructuring-bind (name e strict) c
    (let* ((res (loop for s below 20 collect (run-climber e :seed s :strict strict)))
           (solved (sort (remove nil res) #'<))
           (med (when solved (nth (floor (length solved) 2) solved))))
      (out "A. climber, E = ~a: solved ~d/20 within 200,000 evaluations; median evaluations ~a"
           name (length solved) (or med "None")))))

(let ((blind (expt 10 20)) (islands (* 5 (expt 10 4))))
  (out "B. 10 branches, 20 steps: 10**20 = ~a; with 4 subgoals -> 5 segments x 10**4 = ~a; ratio ~a; Steps' remark: even 10**6 failed plans leave a factor of ~a"
       (fmt-exp blind 1) (fmt-exp islands 1) (fmt-exp (/ blind islands) 1) (fmt-exp (/ blind (* islands (expt 10 6))) 0)))

(defun enumerate-count (b len goal)
  "Try every sequence of LEN choices from 0..b-1 in order; return how many were tried up to and
including GOAL. (Counting is the same as enumerating, without building each candidate.)"
  (1+ (reduce (lambda (acc d) (+ (* acc b) d)) goal :initial-value 0)))

(defun search-path (b len k seed)
  (let* ((rng (make-py-random seed))
         (path (loop repeat len collect (py-randrange rng b))))
    (if (null k)
        (enumerate-count b len path)                       ; blind enumeration of whole paths
        (loop for pos from 0 below len by k                ; one segment at a time, checked by the island test
              sum (enumerate-count b (min k (- len pos)) (subseq path pos (min len (+ pos k))))))))

(dolist (case '((4 10 2) (4 10 5) (10 6 2) (10 6 3)))
  (destructuring-bind (b len k) case
    (let ((tb (loop for s below 5 collect (search-path b len nil s)))
          (ti (loop for s below 5 collect (search-path b len k s))))
      (out "B. b=~d, L=~d: blind mean trials ~a (worst ~a); islands every ~d: mean ~a (worst ~a)"
           b len (fmt-comma (round (/ (reduce #'+ tb) 5))) (fmt-comma (expt b len)) k
           (fmt-comma (round (/ (reduce #'+ ti) 5))) (fmt-comma (* (ceiling len k) (expt b k)))))))
(save-output (merge-pathnames "l03_steps_lisp_output.txt" *load-truename*))
