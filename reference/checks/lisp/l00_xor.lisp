;;;; Lecture 0, the chalk argument, as a search: one linear threshold unit with two inputs.
;;;; Try every integer weight a, b and threshold t from -5 to 5 (half-integers would do no better,
;;;; since the chalk argument rules out all real values) and list the truth tables that come out.
;;;; AND and OR turn up; exclusive or never does. Then three units in two layers compute it.
(load (merge-pathnames "check-tools.lisp" *load-truename*))

(defun unit (a b th) (lambda (x1 x2) (if (> (+ (* a x1) (* b x2)) th) 1 0)))
(defun table (f) (list (funcall f 0 0) (funcall f 0 1) (funcall f 1 0) (funcall f 1 1)))

(let ((seen '()))
  (loop for a from -5 to 5
        do (loop for b from -5 to 5
                 do (loop for th from -5 to 5
                          do (pushnew (table (unit a b th)) seen :test #'equal))))
  (out "one unit, weights and threshold in -5..5: ~d of the 16 truth tables appear" (length seen))
  (out "AND (0 0 0 1): ~a; OR (0 1 1 1): ~a; XOR (0 1 1 0): ~a; XNOR (1 0 0 1): ~a"
       (py-bool (member '(0 0 0 1) seen :test #'equal)) (py-bool (member '(0 1 1 1) seen :test #'equal))
       (py-bool (member '(0 1 1 0) seen :test #'equal)) (py-bool (member '(1 0 0 1) seen :test #'equal))))

;; Two layers: x1 AND NOT x2, NOT x1 AND x2, then OR.
(let* ((left (unit 1 -1 0)) (right (unit -1 1 0)) (either (unit 1 1 0))
       (xor (lambda (x1 x2) (funcall either (funcall left x1 x2) (funcall right x1 x2)))))
  (out "three units in two layers: ~a" (table xor)))
(save-output (merge-pathnames "l00_xor_lisp_output.txt" *load-truename*))
