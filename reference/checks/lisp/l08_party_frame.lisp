;;;; Lecture VIII, the blackboard frame: a birthday party as terminals with defaults.
;;;; Not a check of anything in the memo; a builder's example of the format, small enough to read.
;;;; A terminal is (name default needs): its default value, and what filling it commits you to.
(load (merge-pathnames "check-tools.lisp" *load-truename*))

(defparameter *party*
  '((present  "a toy"            (bought gift-wrapped must-please-host))
    (games    "hide and seek"    ())
    (meal     "cake and ice-cream" (fills-lunch))))

(defun fill-frame (frame facts)
  "Each terminal gets the story's value if the story gave one, else its default."
  (loop for (name default needs) in frame
        collect (let ((given (assoc name facts)))
                  (list name (if given (cdr given) default) (if given :told :default) needs))))

(defun expectations (filled)
  "What the frame now expects, though nobody said it."
  (loop for (name value how needs) in filled
        append (mapcar (lambda (n) (list name value n)) needs)))

;; "She wondered if he would like a kite." The kite fills the present terminal.
(let* ((filled (fill-frame *party* '((present . "a kite"))))
       (expect (expectations filled)))
  (dolist (f filled) (out "~(~a~): ~a (~(~a~))" (first f) (second f) (third f)))
  (dolist (e expect) (out "expect: ~(~a~) ~a is ~(~a~)" (first e) (second e) (third e)))
  ;; buying needs money: that is why the piggy bank makes sense
  (out "so: ~a" (if (find 'bought expect :key #'third) "she will need money -> the piggy bank" "nothing to buy")))

;; The memo's child, stuffed after the party meal, who asks when he will get lunch:
;; in his copy of the frame the meal terminal carries no FILLS-LUNCH, so nothing fills his day's lunch.
(let* ((childs-party (mapcar (lambda (tm) (if (eq (first tm) 'meal) (list 'meal (second tm) '()) tm)) *party*))
       (lunch-filled (find 'fills-lunch (expectations (fill-frame childs-party '())) :key #'third)))
  (out "the child's frame: lunch ~a" (if lunch-filled "already eaten" "still to come -> he asks when he will get lunch")))
(save-output (merge-pathnames "l08_party_frame_lisp_output.txt" *load-truename*))
