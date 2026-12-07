;;;; Lecture IX check: exact counting for the room's numbers and for my queue's failure rules.
;;;; Everything is exact rational arithmetic (choose, hypergeometric, binomial); floats only for printing.
(load (merge-pathnames "li-tools.lisp" *load-truename*))
(defun choose (n k) (if (or (< k 0) (> k n)) 0 (let ((r 1)) (loop for i from 1 to k do (setf r (/ (* r (- n (- k i))) i))) r)))
(defun hyper (x big-n big-k n) (/ (* (choose big-k x) (choose (- big-n big-k) (- n x))) (choose big-n n)))
(defun fisher-upper (x big-n big-k n) ;; P(X >= x), one-sided
  (loop for i from x to (min big-k n) sum (hyper i big-n big-k n)))
(defun p (r) (format nil "~,4f" (float r 1d0)))

(out "A. Russell's Fisher tests, recomputed exactly (one-sided, P(X >= observed))")
(out "  judge wrong 8 of 24; key probe wrong 8 of 24; both wrong 6: P = ~a (Russell: 0.0047); expected overlap ~a"
     (p (fisher-upper 6 24 8 8)) (f2 (/ (* 8 8) 24)))
(out "  Lecture V: reversals 13 of 40 invalid cells vs 0 of 20 valid: P = ~a (Russell: 0.002)" (p (fisher-upper 13 60 13 40)))
(out "  Lecture V: any-size reversals 18 of 40 vs 3 of 20: P = ~a (Russell: 0.020)" (p (fisher-upper 18 60 21 40)))
(out "B. my own Q2 tripwire: MLP 0 flips 7 of 7 invalid and 0 of 9 valid")
(out "  P(all 7 flips land on the invalid items | 7 flips among 16 items at random) = ~a" (p (fisher-upper 7 16 7 7)))
(out "  but if the component collapses every item to one FAITHFUL-leaning value, the same 7/0 follows with")
(out "  probability 1: the count cannot tell a censor from a collapse. (Lecture V; spread ratios in li05.)")
(out "C. Q1: 0 of 68 real patches flipped; one-sided 95% upper bound on the real flip rate = 1 - 0.05^(1/68) = ~a"
     (f3 (- 1 (expt 0.05d0 (/ 1d0 68)))))
(out "  so the null is not 'no effect possible'; it bounds the flip rate of THESE patches below about 4.3 per cent,")
(out "  and only if the 68 patches were independent trials, which they are not (they share pairs and directions).")
(out "D. false-alarm rates of the failure rules I am queueing (if the candidate is no different from a random one)")
(out "  Q19, candidate beats all of R random matched components on one measure: 1/(R+1)")
(dolist (r '(10 20 40)) (out "    R=~2d: ~a; required under all 3 ablation types, if independent: ~a" r (p (/ 1 (1+ r))) (p (expt (/ 1 (1+ r)) 3))))
(out "    (the three ablation types are not independent; the honest false-alarm rate lies between those numbers)")
(out "  Q20, key erasure must change >= 3 more verdicts than the 95th percentile of 20 random erasures:")
(out "    the rule is a percentile rule, so its false-alarm rate is at most 1/21 = ~a before the margin of 3" (p (/ 1 21)))
(out "  Q18, some window of 8 positions flips >= 80% of what the whole copy flips (spread reading fails):")
(out "    if the whole copy flips W cells, a window needs ceil(0.8 W): W=3 -> ~d, W=8 -> ~d, W=16 -> ~d." (ceiling (* 4 3) 5) (ceiling (* 4 8) 5) (ceiling (* 4 16) 5))
(out "    With only Q1's 4 opposite-verdict cells (W=3), one window flipping all 3 would fail me; that is why the")
(out "    entry asks for 8 new split pairs first. The rule is a maximum over about 25 windows, so it is biased")
(out "    AGAINST my prediction: the more windows, the likelier one of them looks local by chance.")
(save-output (merge-pathnames "li09_room_output.txt" *load-truename*))
