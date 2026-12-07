;;;; Lecture IX, the red paint: a K-line as a list of the resources that were active during a job.
;;;; Haase's analogy, as the Emotion Machine draft quotes it: smear your hands with paint before a job;
;;;; every tool you touch gets marked; afterwards the colour means 'good for this job'.
;;;; A builder's example, not a check of anything in the memo.
(load (merge-pathnames "check-tools.lisp" *load-truename*))

(defvar *marks* '())                       ; (tool . colours) for every tool ever touched

(defun touch (tool colour)
  "Using a tool while your hands are painted COLOUR leaves a mark on it."
  (let ((entry (assoc tool *marks*)))
    (if entry (pushnew colour (cdr entry)) (push (list tool colour) *marks*))))

(defun do-job (colour tools) (dolist (tool tools) (touch tool colour)))

(defun k-line (colour)
  "Everything marked COLOUR: the set of resources to switch back on, not a record of what was done."
  (sort (loop for (tool . colours) in *marks* when (member colour colours) collect tool)
        #'string< :key #'symbol-name))

(do-job 'red  '(spanner tyre-lever pump puncture-kit))       ; fixing the bicycle
(do-job 'blue '(spanner screwdriver drill))                   ; putting up a shelf
(out "red (fixing bicycles): ~(~a~)" (k-line 'red))
(out "blue (putting up shelves): ~(~a~)" (k-line 'blue))
(out "marked with several colours: ~(~a~)"
     (loop for (tool . colours) in (reverse *marks*) when (cdr colours) collect tool))
(save-output (merge-pathnames "l09_red_paint_lisp_output.txt" *load-truename*))
