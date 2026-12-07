;;;; li-tools.lisp -- helpers shared by the Looking Inside checks. Plain Common Lisp (SBCL), no libraries.
;;;; A seeded random generator of our own (so the numbers don't depend on the Lisp's RNG),
;;;; vectors as lists, exact least squares over rationals, and a small JSON reader for the queue's result files.

(setf *read-default-float-format* 'double-float)

(defvar *lines* '())
(defun out (fmt &rest args)
  "Print one line and keep it for the saved output."
  (let ((s (apply #'format nil fmt args)))
    (push s *lines*) (format t "~a~%" s)))
(defun save-output (path)
  (with-open-file (f path :direction :output :if-exists :supersede)
    (dolist (l (reverse *lines*)) (format f "~a~%" l))))
(defun f2 (x) (format nil "~,2f" x))
(defun f3 (x) (format nil "~,3f" x))

;;; A 64-bit xorshift* generator, seeded explicitly in every check.
(defvar *rng* 88172645463325252)
(defun seed (n) (setf *rng* (logand (+ (* n 2654435761) 88172645463325252) #xFFFFFFFFFFFFFFFF)))
(defun next-u64 ()
  (let ((x *rng*))
    (setf x (logxor x (ash x -12)))
    (setf x (logand (logxor x (ash x 25)) #xFFFFFFFFFFFFFFFF))
    (setf x (logxor x (ash x -27)))
    (setf *rng* x)
    (logand (* x 2685821657736338717) #xFFFFFFFFFFFFFFFF)))
(defun rand01 () (/ (float (ash (next-u64) -11) 1d0) (float (expt 2 53) 1d0)))
(defun rand-int (n) (floor (* n (rand01))))
(defun gauss ()
  "Box-Muller."
  (let ((u (max 1d-300 (rand01))) (v (rand01)))
    (* (sqrt (* -2 (log u))) (cos (* 2 pi v)))))
(defun shuffle (list)
  (let ((v (coerce list 'vector)))
    (loop for i from (1- (length v)) downto 1
          do (rotatef (aref v i) (aref v (rand-int (1+ i)))))
    (coerce v 'list)))

;;; Vectors are lists of numbers.
(defun dot (a b) (loop for x in a for y in b sum (* x y)))
(defun v+ (a b) (mapcar #'+ a b))
(defun v- (a b) (mapcar #'- a b))
(defun v* (s a) (mapcar (lambda (x) (* s x)) a))
(defun norm2 (a) (sqrt (dot a a)))
(defun unit (a) (v* (/ 1 (norm2 a)) a))
(defun median (xs)
  (let* ((s (sort (copy-list xs) #'<)) (n (length s)))
    (if (oddp n) (nth (floor n 2) s) (/ (+ (nth (1- (/ n 2)) s) (nth (/ n 2) s)) 2))))

;;; Exact linear algebra over rationals: solve A x = b by Gauss-Jordan. Returns NIL if singular.
(defun solve (a b)
  (let* ((n (length a))
         (m (make-array (list n (1+ n)))))
    (loop for i below n for row in a for bi in b
          do (loop for j below n for x in row do (setf (aref m i j) (rational x)))
             (setf (aref m i n) (rational bi)))
    (loop for c below n
          do (let ((p (loop for r from c below n when (/= 0 (aref m r c)) return r)))
               (unless p (return-from solve nil))
               (loop for j from 0 to n do (rotatef (aref m c j) (aref m p j)))
               (let ((piv (aref m c c)))
                 (loop for j from 0 to n do (setf (aref m c j) (/ (aref m c j) piv))))
               (loop for r below n
                     unless (= r c)
                       do (let ((f (aref m r c)))
                            (unless (zerop f)
                              (loop for j from 0 to n
                                    do (decf (aref m r j) (* f (aref m c j)))))))))
    (loop for i below n collect (aref m i n))))

(defun lstsq (rows ys)
  "Least squares: minimise sum (row.w - y)^2 by the normal equations, exactly. Rows are feature lists."
  (let* ((p (length (first rows)))
         (ata (loop for i below p
                    collect (loop for j below p
                                  collect (loop for r in rows sum (* (nth i r) (nth j r))))))
         (aty (loop for i below p collect (loop for r in rows for y in ys sum (* (nth i r) y)))))
    (solve ata aty)))

;;; Bit vectors of length n as lists of 0/1; all of them.
(defun all-inputs (n)
  (if (= n 0) (list '())
      (loop for rest in (all-inputs (1- n)) append (list (cons 0 rest) (cons 1 rest)))))
(defun parity (x) (mod (reduce #'+ x) 2))
(defun subsets (lst)
  (if (null lst) (list '())
      (let ((r (subsets (rest lst)))) (append r (mapcar (lambda (s) (cons (first lst) s)) r)))))
(defun mask (s x) "1 if every point of S is on in X." (if (every (lambda (i) (= 1 (nth i x))) s) 1 0))

;;; A small JSON reader: objects -> alists with string keys, arrays -> lists, true/false/null -> T/:false/:null.
(defun json-read (stream)
  (labels ((ws () (loop for c = (peek-char nil stream nil) while (and c (member c '(#\Space #\Tab #\Newline #\Return))) do (read-char stream)))
           (val ()
             (ws)
             (let ((c (peek-char nil stream)))
               (cond ((char= c #\{) (read-char stream) (obj))
                     ((char= c #\[) (read-char stream) (arr))
                     ((char= c #\") (read-char stream) (str))
                     ((char= c #\t) (dotimes (i 4) (read-char stream)) t)
                     ((char= c #\f) (dotimes (i 5) (read-char stream)) :false)
                     ((char= c #\n) (dotimes (i 4) (read-char stream)) :null)
                     (t (num)))))
           (obj () (ws)
             (if (char= (peek-char nil stream) #\}) (progn (read-char stream) '())
                 (loop collect (progn (ws) (read-char stream) (let ((k (str))) (ws) (read-char stream) (cons k (val))))
                       until (progn (ws) (char= (read-char stream) #\})))))
           (arr () (ws)
             (if (char= (peek-char nil stream) #\]) (progn (read-char stream) '())
                 (loop collect (val) until (progn (ws) (char= (read-char stream) #\])))))
           (str () (with-output-to-string (o)
                     (loop for c = (read-char stream)
                           until (char= c #\")
                           do (if (char= c #\\) (let ((e (read-char stream)))
                                                  (if (char= e #\u) (let ((h (make-string 4))) (dotimes (i 4) (setf (char h i) (read-char stream)))
                                                                      (write-char (code-char (parse-integer h :radix 16)) o))
                                                      (write-char (case e (#\n #\Newline) (#\t #\Tab) (t e)) o)))
                                  (write-char c o)))))
           (num () (let ((s (with-output-to-string (o)
                              (loop for c = (peek-char nil stream nil)
                                    while (and c (find c "+-0123456789.eE")) do (write-char (read-char stream) o)))))
                     (let ((*read-default-float-format* 'double-float)) (read-from-string s)))))
    (val)))
(defun jget (obj &rest keys)
  (loop for k in keys do (setf obj (if (stringp k) (cdr (assoc k obj :test #'string=)) (nth k obj))))
  obj)
(defun read-jsonl (path)
  (with-open-file (s path)
    (loop for line = (read-line s nil) while line
          when (> (length line) 1) collect (with-input-from-string (i line) (json-read i)))))

(defun solve-float (a b)
  "Solve A x = b in double floats, Gaussian elimination with partial pivoting."
  (let* ((n (length a)) (m (make-array (list n (1+ n)) :element-type 'double-float)))
    (loop for i below n for row in a for bi in b
          do (loop for j below n for x in row do (setf (aref m i j) (float x 1d0)))
             (setf (aref m i n) (float bi 1d0)))
    (loop for c below n
          do (let ((p c))
               (loop for r from c below n when (> (abs (aref m r c)) (abs (aref m p c))) do (setf p r))
               (when (< (abs (aref m p c)) 1d-12) (return-from solve-float nil))
               (loop for j from 0 to n do (rotatef (aref m c j) (aref m p j)))
               (loop for r from (1+ c) below n
                     do (let ((f (/ (aref m r c) (aref m c c))))
                          (loop for j from c to n do (decf (aref m r j) (* f (aref m c j))))))))
    (let ((x (make-list n :initial-element 0d0)))
      (loop for i from (1- n) downto 0
            do (setf (nth i x) (/ (- (aref m i n) (loop for j from (1+ i) below n sum (* (aref m i j) (nth j x)))) (aref m i i))))
      x)))
(defun lstsq-float (rows ys &optional (ridge 0))
  (let* ((p (length (first rows)))
         (ata (loop for i below p collect (loop for j below p collect (+ (loop for r in rows sum (* (nth i r) (nth j r))) (if (= i j) ridge 0)))))
         (aty (loop for i below p collect (loop for r in rows for y in ys sum (* (nth i r) y)))))
    (solve-float ata aty)))
