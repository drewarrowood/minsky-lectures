;;;; Lecture IV check, in Lisp: two claims from the 1988 confocal memoir and the 1961 patent.
;;;; Claim 1 (sectioning): with a pinhole on BOTH sides, light from out-of-focus planes is rejected;
;;;; remove either pinhole and it is not. Model: Gaussian-beam paraxial optics; a point imaged from
;;;; defocus z has a spot of radius w(z) = sqrt(w0^2 + (z NA)^2). A thin uniform layer at defocus z is lit
;;;; by a focused spot (pinhole 1) or by the whole field, and its light is collected by pinhole 2 (radius ap)
;;;; or by a large detector. Signals by numerical integration, compared with the closed form a^2/(a^2+2w^2).
;;;; Claim 2 (resolution): the response is the product of two Airy patterns, so its central peak is narrower.
(load (merge-pathnames "check-tools.lisp" *load-truename*))

(defparameter *w0* 0.25d0)   ; micrometres
(defparameter *na* 0.5d0)
(defparameter *ap* 0.25d0)   ; pinhole radius referred to the specimen
(defun w (z) (sqrt (+ (expt *w0* 2) (expt (* z *na*) 2))))

(defun layer-signal (z illum detect)
  "Integrate illumination x collection over the layer, in rings of radius r = 0 .. 200 um, 400,001 points."
  (let* ((big-w (w z)) (ww (* big-w big-w)) (aa (* *ap* *ap*))
         (step (/ 200d0 400000)) (dr step) (sum 0d0))
    (declare (type double-float big-w ww aa step dr sum))
    (dotimes (i 400001)
      (let* ((r (* i step))
             (illum-value (if (eq illum :pinhole)
                              (/ (exp (- (/ (* r r) ww))) (* pi ww))
                              (/ 1d0 (* pi aa))))      ; field: same mean intensity over the pinhole
             (collect (if (eq detect :pinhole)
                          (* (/ aa (+ aa ww)) (exp (- (/ (* r r) (+ aa ww)))))
                          1d0)))                       ; large detector: everything
        (declare (type double-float r illum-value collect))
        (incf sum (* illum-value collect 2 pi r))))
    (* sum dr)))

(defparameter *zs* '(0 0.5d0 1 2 5 10 20 50))
(dolist (c '((:pinhole :pinhole "confocal (both pinholes)") (:pinhole :open "illumination pinhole only")
             (:field :pinhole "detection pinhole only") (:field :open "no pinholes (widefield-like)")))
  (destructuring-bind (illum detect name) c
    (let* ((s (mapcar (lambda (z) (layer-signal (float z 1d0) illum detect)) *zs*)) (s0 (first s)))
      (out "~32a relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:" name)
      (out "    ~a" (join (mapcar (lambda (v) (fmt-fixed (/ v s0) 4)) s))))))

(let* ((cf (mapcar (lambda (z) (let ((wz (w (float z 1d0)))) (/ (expt *ap* 2) (+ (expt *ap* 2) (* 2 (expt wz 2)))))) *zs*))
       (num (mapcar (lambda (z) (layer-signal (float z 1d0) :pinhole :pinhole)) *zs*)))
  (out "closed form a^2/(a^2+2w^2) vs numeric (confocal): max relative difference ~a"
       (fmt-exp (loop for a in cf for b in num maximize (/ (abs (- a b)) a)) 2)))

;;; a 100-um slab: the layers at z = -50, -49.5, ..., 50 (every 100th point of a 20,001-point grid)
(let ((zc (loop for i from 0 below 20001 by 100 collect (+ (* i (/ 100d0 20000)) -50d0))))
  (dolist (c '((:pinhole :pinhole "confocal") (:field :open "no pinholes")))
    (destructuring-bind (illum detect name) c
      (let* ((s (mapcar (lambda (z) (layer-signal z illum detect)) zc))
             (near (loop for z in zc for v in s when (<= (abs z) 1) sum v)))
        (out "100-um slab, ~12a: fraction of detected light from |z| <= 1 um: ~a"
             name (fmt-fixed (/ near (reduce #'+ s)) 3))))))

;;; Claim 2. J1 by its power series, which converges fast for the arguments used (v < 3).
(defun bessel-j1 (v)
  (loop for k from 0 below 40
        sum (/ (* (expt -1 k) (expt (/ v 2) (1+ (* 2 k)))) (* (gamma-int (1+ k)) (gamma-int (+ k 2))))))
(defun gamma-int (n) (if (<= n 1) 1 (* (1- n) (gamma-int (1- n)))))     ; (n-1)!
(defun airy (v) (let ((v (if (zerop v) 1d-12 v))) (expt (/ (* 2 (bessel-j1 v)) v) 2)))
(defun root (f a b)
  "Bisection to the last bit: the half-maximum point of a falling curve."
  (let ((fa (funcall f a)))
    (loop repeat 200
          do (let* ((m (/ (+ a b) 2)) (fm (funcall f m)))
               (if (eq (minusp fa) (minusp fm)) (setf a m fa fm) (setf b m))))
    (/ (+ a b) 2)))
(let ((h1 (root (lambda (v) (- (airy v) 0.5d0)) 0.1d0 3d0))
      (h2 (root (lambda (v) (- (expt (airy v) 2) 0.5d0)) 0.1d0 3d0)))
  (out "Airy pattern half-maximum at v = ~a; product of two Airy patterns: v = ~a; FWHM ratio ~a"
       (fmt-fixed h1 4) (fmt-fixed h2 4) (fmt-fixed (/ h2 h1) 4)))
(save-output (merge-pathnames "l04_confocal_lisp_output.txt" *load-truename*))
