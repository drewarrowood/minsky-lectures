;;;; Lecture VIII check, in Lisp: four small measurements on 'A Framework for Representing Knowledge'
;;;; (MIT AI Memo 306, June 1974). Same seed and same random stream as the Python version.
;;;; A. The cube frame-system: face analyses on a 1,000-step walk, with and without shared terminals.
;;;; B. 'Most A's are B's and most B's are C's' => 'most A's are C's': how often false? And for 'all'.
;;;; C. Transitivity of 'near': unrestricted closure vs five graded steps.
;;;; D. Default assignments: storage and error, full listing vs defaults plus exceptions.
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "random-streams.lisp" *load-truename*))
(defparameter *rng* (make-py-random 1974))

;;; ---------- A ----------
(defun visible-faces (v) (if (evenp v) (list (floor v 2)) (list (floor v 2) (mod (1+ (floor v 2)) 4))))
(let ((v 0) (naive 0) (framed 0) (seen '()))
  (dotimes (i 1000)
    (incf naive (length (visible-faces v)))
    (dolist (f (visible-faces v))
      (unless (member f seen) (push f seen) (incf framed)))       ; a terminal is filled once, then shared
    (setf v (mod (+ v (py-choice *rng* '(-1 1))) 8)))
  (out "A. cube walk, 1000 views: face analyses without frames ~d; with shared terminals ~d (= the 4 faces, each once)" naive framed))

;;; ---------- B ----------
(defun random-subset (universe)
  (loop for x below universe when (< (py-random *rng*) 0.5d0) collect x))
(defun most-p (x y) (> (length (intersection x y)) (/ (length x) 2)))
(defun all-p (x y) (subsetp x y))
(defun trial (q)
  (let* ((u (if (eq q :most) 20 5))      ; 'all' premises are too rare on 20 elements to sample
         (a (random-subset u)) (b (random-subset u)) (c (random-subset u))
         (rel (if (eq q :most) #'most-p #'all-p)))
    (cond ((or (null a) (null b)) nil)
          ((and (funcall rel a b) (funcall rel b c)) (if (funcall rel a c) :holds :fails))
          (t nil))))
(dolist (q '(:most :all))
  (let ((prem 0) (fails 0))
    (dotimes (i 200000)
      (let ((r (trial q)))
        (when r (incf prem) (when (eq r :fails) (incf fails)))))
    (out "B. '~(~a~)': premises both true in ~d of 200,000 random triples; conclusion false in ~d (~a%)"
         q prem fails (fmt-fixed (if (plusp prem) (* 100 (/ fails prem)) 0) 1))))
(let ((a '(1 2 3)) (b '(2 3 4 5 6)) (c '(4 5 6 7)))
  (out "   hand example: A=[~a], B=[~a], C=[~a]: most A are B ~d/~d, most B are C ~d/~d, A&C = [~a] (no A is C)"
       (join a ", ") (join b ", ") (join c ", ")
       (length (intersection a b)) (length a) (length (intersection b c)) (length b)
       (join (intersection a c) ", ")))

;;; ---------- C ----------
(let* ((n 50)
       (near (make-hash-table :test #'equal))
       (closure (make-hash-table :test #'equal))
       (grade (make-hash-table :test #'equal)))
  (dotimes (i n) (dotimes (j n) (when (<= (abs (- i j)) 1) (setf (gethash (cons i j) near) t))))
  (maphash (lambda (k v) (setf (gethash k closure) v)) near)
  ;; unrestricted transitive closure: keep composing until nothing new appears
  (loop for new = (let ((add '()))
                    (maphash (lambda (ab v1) (declare (ignore v1))
                               (maphash (lambda (cd v2) (declare (ignore v2))
                                          (when (and (= (cdr ab) (car cd))
                                                     (not (gethash (cons (car ab) (cdr cd)) closure)))
                                            (push (cons (car ab) (cdr cd)) add)))
                                        closure))
                             closure)
                    add)
        while new do (dolist (p new) (setf (gethash p closure) t)))
  ;; the memo's graded scheme: near*1 + near*1 -> near*2, ..., up to five grades
  (maphash (lambda (k v) (declare (ignore v)) (setf (gethash k grade) 1)) near)
  (loop for k from 2 to 5
        do (let ((add '()))
             (maphash (lambda (ab g1)
                        (maphash (lambda (cd g2)
                                   (when (and (= (cdr ab) (car cd)) (<= (+ g1 g2) k)
                                              (not (gethash (cons (car ab) (cdr cd)) grade)))
                                     (push (cons (cons (car ab) (cdr cd)) (+ g1 g2)) add)))
                                 grade))
                      grade)
             (dolist (p add) (setf (gethash (car p) grade) (cdr p)))))
  (let ((maxdist 0))
    (maphash (lambda (k v) (declare (ignore v)) (setf maxdist (max maxdist (abs (- (car k) (cdr k)))))) grade)
    (out "C. 'near' on ~d points: base pairs ~d; unrestricted transitive closure ~d = all ~d pairs (everything near everything); five grades: ~d pairs, max distance ~d"
         n (hash-table-count near) (hash-table-count closure) (* n n) (hash-table-count grade) maxdist)))

;;; ---------- D ----------
(let ((classes 40) (props 10) (inst 2000))
  (dolist (p '(0.02d0 0.1d0 0.3d0))
    (let* ((default (loop repeat classes collect (loop repeat props collect (< (py-random *rng*) 0.5d0))))
           (data (loop repeat inst
                       collect (let ((c (py-randrange *rng* classes)))
                                 (cons c (loop for d in (nth c default)
                                               collect (if (> (py-random *rng*) p) d (not d)))))))
           (full (* inst props))
           (exc (loop for (c . vals) in data
                      sum (loop for v in vals for d in (nth c default) count (not (eq v d)))))
           (framed (+ (* classes props) (* exc 2))))   ; each exception stored as a (property, value) pair
      (out "D. p=~a: full listing ~d values; defaults+exceptions ~d (~a%); answering from defaults alone wrong on ~a% of queries"
           (py-float p) full framed (fmt-fixed (* 100 (/ framed full)) 0) (fmt-fixed (* 100 (/ exc full)) 1)))))
(save-output (merge-pathnames "l08_frames_lisp_output.txt" *load-truename*))
