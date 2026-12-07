;;;; Lecture 0 check, in Lisp. For each date in the itinerary, confirm that the exact supporting string
;;;; appears in the source file cited. Normalisation as in the Python version: NFKC, HTML entities and
;;;; tags removed, quote marks dropped, dashes unified, whitespace removed, lower case.
(load (merge-pathnames "check-tools.lisp" *load-truename*))

(defparameter *s* "/workspace/minsky-lectures/reference/sources/")
(defparameter *seed* "/workspace/minsky-seed/sources/")
(defparameter *r* "/workspace/minsky-likeness/reading/txt/")

(defun read-file (path)
  (with-open-file (in path :external-format '(:utf-8 :replacement #\ufffd) :if-does-not-exist nil)
    (when in
      (let ((s (make-string (file-length in))))
        (subseq s 0 (read-sequence s in))))))

(defun unescape-entities (s)
  "Enough of html.unescape for these files: numeric entities and the common named ones."
  (with-output-to-string (o)
    (let ((i 0) (n (length s)))
      (loop while (< i n)
            do (let ((c (char s i)) (semi (and (char= (char s i) #\&) (position #\; s :start i :end (min n (+ i 12))))))
                 (if semi
                     (let* ((name (subseq s (1+ i) semi))
                            (ch (cond ((and (> (length name) 1) (char= (char name 0) #\#))
                                       (ignore-errors
                                        (code-char (if (char-equal (char name 1) #\x)
                                                       (parse-integer name :start 2 :radix 16)
                                                       (parse-integer name :start 1)))))
                                      (t (cdr (assoc name '(("amp" . #\&) ("lt" . #\<) ("gt" . #\>)
                                                            ("quot" . #\") ("apos" . #\') ("nbsp" . #\No-break_space)
                                                            ("ndash" . #\En_dash) ("mdash" . #\Em_dash)
                                                            ("rsquo" . #\Right_single_quotation_mark)
                                                            ("lsquo" . #\Left_single_quotation_mark)
                                                            ("rdquo" . #\Right_double_quotation_mark)
                                                            ("ldquo" . #\Left_double_quotation_mark))
                                                     :test #'string=))))))
                       (if ch (progn (write-char ch o) (setf i (1+ semi)))
                           (progn (write-char c o) (incf i))))
                     (progn (write-char c o) (incf i))))))))

(defun strip-tags (s)
  "re.sub(r'<[^>]+>', ' ', s)"
  (with-output-to-string (o)
    (let ((i 0) (n (length s)))
      (loop while (< i n)
            do (let ((close (and (char= (char s i) #\<) (< (1+ i) n) (char/= (char s (1+ i)) #\>)
                                 (position #\> s :start (1+ i)))))
                 (if close (progn (write-char #\Space o) (setf i (1+ close)))
                     (progn (write-char (char s i) o) (incf i))))))))

(defun norm (s)
  (let ((s (strip-tags (sb-unicode:normalize-string (unescape-entities s) :nfkc))))
    (string-downcase
     (remove-if (lambda (c) (or (sb-unicode:whitespace-p c)
                                (member c '(#\Right_single_quotation_mark #\Left_single_quotation_mark
                                            #\Left_double_quotation_mark #\Right_double_quotation_mark
                                            #\" #\'))))
                (substitute #\- #\Em_dash (substitute #\- #\En_dash s))))))

(defparameter *claims*
  `(("born NYC Aug 9 1927" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "BIRTH: New York City, August 9, 1927")
    ("died Boston Jan 24 2016" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "DEATH: Boston, January 24, 2016")
    ("Navy 1944-45" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "United States Navy (1944–45)")
    ("Navy: finished school spring 1944" ,(concatenate 'string *s* "wos/wos-013.txt") "I finished school in 1944")
    ("Harvard BA 1950, Princeton PhD 1954" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "Harvard University, B.A. Mathematics (1950); Princeton University, Ph.D. Mathematics (1954)")
    ("SNARC 1951 (own page)" ,(concatenate 'string *s* "mirror-minskybiog.html") "In 1951 he built the first randomly wired neural network learning machine")
    ("SNARC 1951 first year at Princeton (obituary)" ,(concatenate 'string *seed* "S16-mit-news-obituary-2016-extract.md") "In 1951, his first year at Princeton")
    ("SNARC funding: AFOSR (2011 interview)" ,(concatenate 'string *s* "wos/wos-136.txt") "Air Force Office of Scientific Research")
    ("SNARC funding: ONR (Wikipedia)" ,(concatenate 'string *s* "wiki-SNARC-full.txt") "Office of Naval Research")
    ("thesis recommended Dec 1953 (image-verified)" ,(concatenate 'string *s* "phd-verified-quotes.md") "December 1953")
    ("Junior Fellow 1954-57" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "Junior Fellow, Harvard Society of Fellows (1954–1957)")
    ("confocal 1955 (memoir)" ,(concatenate 'string *r* "ConfocalMemoir.txt") "inventing the confocal scanning microscope in 1955")
    ("confocal 1956 (own page)" ,(concatenate 'string *s* "mirror-minskybiog.html") "In 1956, when a Junior Fellow at Harvard")
    ("patent filed Nov 7 1957" ,(concatenate 'string *r* "US3013467.txt") "1957")
    ("patent granted Dec 19 1961" ,(concatenate 'string *r* "US3013467.txt") "Dec. 19, 1961")
    ("Dartmouth proposal Aug 31 1955" ,(concatenate 'string *r* "dartmouth.txt") "August 31, 1955")
    ("Dartmouth summer 1956" ,(concatenate 'string *r* "dartmouth.txt") "during the summer of 1956")
    ("Lincoln 1957-58 (ACM)" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "Lincoln Laboratory (1957–1958)")
    ("Lincoln 58, MIT 59 (1989 interview)" ,(concatenate 'string *s* "norberg-1989-oh179.txt") "I went to Lincoln in '58, MIT in '59")
    ("MIT faculty from 1959 (ACM)" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "Faculty, M.I.T., (from 1959)")
    ("AI Lab early 1960s (ACM)" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "In the early 1960s, Minsky, along with John McCarthy, founded")
    ("Steps received Oct 24 1960" ,(concatenate 'string *r* "steps.txt") "October24, 1960")
    ("Turing Award 1969 header" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "Marvin Minsky — United States – 1969")
    ("Turing Award (1970) honours line" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "Turing Award, Association for Computing Machinery (1970)")
    ("Frames memo June 1974" ,(concatenate 'string *seed* "S06-frames-memo-306-extract.md") "1974")
    ("K-lines AIM-516 June 1979" ,(concatenate 'string *s* "aim-516-klines.txt") "June, 1979")
    ("Society of Mind 1985 (ACM)" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "In 1985, frames, k-lines and many other ideas came together")
    ("Society of Mind 1986 (archive.org metadata)" ,(concatenate 'string *s* "archive-som-meta.json") "\"date\":\"1986\"")
    ("Emotion Machine 2006 (ACM)" ,(concatenate 'string *seed* "S01-acm-turing-award-minsky.md") "In 2006, Minsky published a second seminal book")))

(let ((all-ok t))
  (dolist (c *claims*)
    (destructuring-bind (claim file needle) c
      (let* ((text (norm (or (read-file file) "")))
             (ok (search (norm needle) text)))
        (unless ok (setf all-ok nil))
        (out "~a ~a  [~a]" (if ok "FOUND  " "MISSING") claim (file-namestring file)))))
  (out (if all-ok "ALL FOUND" "SOME MISSING")))
(save-output (merge-pathnames "l00_dates_lisp_output.txt" *load-truename*))
