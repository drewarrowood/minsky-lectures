;;;; check-tools.lisp -- small helpers shared by the Lisp checks: printing numbers exactly the way
;;;; Python's format strings print them, so that the two outputs can be compared line for line,
;;;; plus a few list utilities. Plain Common Lisp; no libraries.

(setf *read-default-float-format* 'double-float)

(defun join (strings &optional (sep " "))
  (with-output-to-string (s)
    (loop for (x . more) on strings do (princ x s) (when more (princ sep s)))))

(defun fmt-fixed (x digits)
  "Python's f\"{x:.Nf}\": round the exact binary value half-to-even, as CPython does."
  (let* ((q (round (* (rational x) (expt 10 digits))))
         (neg (or (minusp q) (and (zerop q) (minusp (float-sign (float x 1d0))))))
         (a (abs q))
         (int (floor a (expt 10 digits)))
         (frac (mod a (expt 10 digits))))
    (format nil "~:[~;-~]~d~:[.~v,'0d~;~*~*~]" neg int (zerop digits) digits frac)))

(defun pad-left (s width) (format nil "~v@a" width s))

(defun fmt-exp (x digits)
  "Python's f\"{x:.Ne}\"."
  (if (zerop x) (format nil "~a~ae+00" (fmt-fixed 0 digits) "")
      (let* ((r (abs (rational x)))
             (e (floor (log (abs x) 10d0))))
        ;; fix the exponent estimate exactly
        (loop while (>= r (expt 10 (1+ e))) do (incf e))
        (loop while (< r (expt 10 e)) do (decf e))
        (let ((m (round (* r (expt 10 (- digits e))))))
          (when (>= m (expt 10 (1+ digits))) (setf m (round m 10)) (incf e))
          (let ((ms (format nil "~d" m)))
            (format nil "~:[~;-~]~a~:[.~a~;~*~]e~:[+~;-~]~2,'0d"
                    (minusp x) (subseq ms 0 1) (zerop digits) (subseq ms 1)
                    (minusp e) (abs e)))))))

(defun strip-trailing-zeros (s)
  (if (find #\. s)
      (let ((end (length s)))
        (loop while (char= (char s (1- end)) #\0) do (decf end))
        (when (char= (char s (1- end)) #\.) (decf end))
        (subseq s 0 end))
      s))

(defun fmt-g (x digits)
  "Python's f\"{x:.Ng}\" (enough of it for the checks)."
  (if (zerop x) "0"
      (let* ((es (fmt-exp x (1- digits)))
             (e (parse-integer es :start (1+ (position #\e es)))))
        (if (and (<= -4 e) (< e digits))
            (strip-trailing-zeros (fmt-fixed x (- digits 1 e)))
            (let ((p (position #\e es)))
              (concatenate 'string (strip-trailing-zeros (subseq es 0 p)) (subseq es p)))))))

(defun fmt-pct (x digits) (concatenate 'string (fmt-fixed (* 100 x) digits) "%"))

(defun fmt-comma (n)
  "Python's f\"{n:,}\" for integers."
  (format nil "~:d" n))

(defun py-float (x)
  "Python's repr of a float, for the values the checks print (no exponent cases)."
  (let ((s (let ((*read-default-float-format* 'double-float)) (prin1-to-string (float x 1d0)))))
    (if (search "e" s) s s)))

(defun py-bool (b) (if b "True" "False"))

(defun np-round (x digits)
  "numpy.round: scale, round half to even, scale back (not exact decimal rounding)."
  (let ((f (expt 10d0 digits))) (/ (fround (* x f)) f)))

(defun mean (xs) (/ (reduce #'+ xs) (float (length xs) 1d0)))

(defun np-mean (xs)
  "numpy's mean uses pairwise summation; for the short lists here (< 8 items per block) that is the
plain left-to-right sum, and for longer ones we follow its blocks of 128 with an 8-way unrolled loop."
  (/ (pairwise-sum (coerce xs 'vector) 0 (length xs)) (float (length xs) 1d0)))

(defun pairwise-sum (v start n)
  "numpy's pairwise_sum for float64, as in numpy/core/src/umath/loops_utils.h."
  (cond ((< n 8)
         (let ((res -0d0)) (dotimes (i n) (setf res (+ res (float (aref v (+ start i)) 1d0)))) res))
        ((<= n 128)
         (let ((r (make-array 8)))
           (dotimes (j 8) (setf (aref r j) (float (aref v (+ start j)) 1d0)))
           (loop for i from 8 below (- n (mod n 8)) by 8
                 do (dotimes (j 8) (setf (aref r j) (+ (aref r j) (aref v (+ start i j))))))
           (let ((res (+ (+ (+ (aref r 0) (aref r 1)) (+ (aref r 2) (aref r 3)))
                         (+ (+ (aref r 4) (aref r 5)) (+ (aref r 6) (aref r 7))))))
             (loop for i from (- n (mod n 8)) below n do (setf res (+ res (aref v (+ start i)))))
             res)))
        (t (let ((n2 (* 8 (floor (floor n 2) 8))))
             (+ (pairwise-sum v start n2) (pairwise-sum v (+ start n2) (- n n2)))))))

(defun median (xs)
  (let* ((v (sort (coerce xs 'vector) #'<)) (n (length v)))
    (if (oddp n) (aref v (floor n 2)) (/ (+ (aref v (1- (floor n 2))) (aref v (floor n 2))) 2d0))))

(defun range-list (a &optional b)
  (if b (loop for i from a below b collect i) (loop for i below a collect i)))

(defun cartesian (values repeat)
  "itertools.product(values, repeat=n), in the same order."
  (if (zerop repeat) (list '())
      (loop for v in values nconc (mapcar (lambda (rest) (cons v rest)) (cartesian values (1- repeat))))))

(defun combinations (items r)
  "itertools.combinations, in the same order."
  (cond ((zerop r) (list '()))
        ((null items) '())
        (t (append (mapcar (lambda (c) (cons (car items) c)) (combinations (cdr items) (1- r)))
                   (combinations (cdr items) r)))))

(defvar *output-lines* '())
(defun out (fmt &rest args)
  "Print one line of results and keep it for the output file."
  (let ((line (apply #'format nil fmt args)))
    (write-line line) (finish-output)
    (push line *output-lines*)))
(defun save-output (file)
  (with-open-file (s file :direction :output :if-exists :supersede)
    (dolist (l (reverse *output-lines*)) (write-line l s))))

(defun py-pow (x y)
  "Python's float ** number: the C library's pow(), not repeated multiplication."
  (sb-kernel:%pow (float x 1d0) (float y 1d0)))

(defmacro with-ieee-floats (&body body)
  "Let overflow give infinity and 0/0 give NaN, as in Python and C, instead of signalling an error."
  `(sb-int:with-float-traps-masked (:overflow :invalid :divide-by-zero :inexact :underflow) ,@body))

(defun finitep (x)
  (and (not (sb-ext:float-infinity-p x)) (not (sb-ext:float-nan-p x))))

(defconstant +inf+ sb-ext:double-float-positive-infinity)
