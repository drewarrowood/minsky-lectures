;;;; Lecture VI check, part 2, in Lisp (small retinas only: a finite check doesn't see infinity).
;;;; The 1967 transcription says 'the predicate "X has a single connected component OR X contains a hole"
;;;; has order 2, using the Euler relation'. Test it: the least order k of masks for which
;;;; psi = [X connected OR X has a hole] is a linear threshold function, on 2x3, 3x3 and 3x4 retinas.
;;;; Also the least order for [Euler number of X <= 0] (components - holes <= 0).
(load (merge-pathnames "check-tools.lisp" *load-truename*))
(load (merge-pathnames "linear-programs.lisp" *load-truename*))

(defparameter *n4* '((1 . 0) (-1 . 0) (0 . 1) (0 . -1)))
(defparameter *n8* (append *n4* '((1 . 1) (1 . -1) (-1 . 1) (-1 . -1))))

(defun comps (g h w val nbrs)
  "Connected components of the cells equal to VAL; for each, whether it touches the border."
  (let ((seen (make-array (list h w) :initial-element nil)) (out '()))
    (dotimes (i h)
      (dotimes (j w)
        (when (and (= val (aref g i j)) (not (aref seen i j)))
          (let ((queue (list (cons i j))) (border nil))
            (setf (aref seen i j) t)
            (loop while queue
                  do (destructuring-bind (a . b) (pop queue)
                       (when (or (= a 0) (= a (1- h)) (= b 0) (= b (1- w))) (setf border t))
                       (dolist (d nbrs)
                         (let ((x (+ a (car d))) (y (+ b (cdr d))))
                           (when (and (< -1 x h) (< -1 y w) (= val (aref g x y)) (not (aref seen x y)))
                             (setf (aref seen x y) t)
                             (setf queue (append queue (list (cons x y)))))))))
            (push border out)))))
    (reverse out)))

(defun figures (h w bn wn)
  "Every figure on the retina, with its number of black components and of holes."
  (loop for bits in (cartesian '(0 1) (* h w))
        collect (let ((g (make-array (list h w))))
                  (loop for b in bits for k from 0 do (setf (aref g (floor k w) (mod k w)) b))
                  (list bits (length (comps g h w 1 bn)) (count nil (comps g h w 0 wn))))))

(defun least-order (h w pred bn wn &optional (kmax 5))
  (let ((figs (figures h w bn wn)) (n (* h w)))
    (loop for k from 0 to kmax
          do (let* ((masks (loop for r from 0 to k append (combinations (range-list n) r)))
                    (rows (loop for (bits c holes) in figs
                                collect (let ((s (if (funcall pred c holes) 1 -1)) (v (coerce bits 'vector)))
                                          (append (mapcar (lambda (m) (if (every (lambda (i) (= 1 (aref v i))) m) s 0)) masks)
                                                  (list (- s)))))))
               (when (perceptron-weights-exist-p rows) (return-from least-order k))))
    (format nil ">~d" kmax)))

(dolist (conv (list (list "black 4-connected / white 8-connected" *n4* *n8*)
                    (list "black 8-connected / white 4-connected" *n8* *n4*)))
  (destructuring-bind (name bn wn) conv
    (dolist (hw '((2 3) (3 3) (3 4)))
      (destructuring-bind (h w) hw
        (let ((k1 (least-order h w (lambda (c holes) (or (= c 1) (>= holes 1))) bn wn))
              (k2 (least-order h w (lambda (c holes) (<= (- c holes) 0)) bn wn)))
          (out "[~a] ~dx~d retina: least order for [connected OR hole] = ~a; for [Euler number <= 0] = ~a" name h w k1 k2))))))
(save-output (merge-pathnames "l06_euler_lisp_output.txt" *load-truename*))
