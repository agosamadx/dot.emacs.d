;;; func.el --- Indentation editing commands -*- lexical-binding: t; -*-

(defun my/indent-step (&optional backward)
  "Return the distance to the next tab boundary in leading spaces.
If BACKWARD is non-nil, use the previous boundary.  Outside the
applicable indentation, return one character."
  (let* ((line-start (line-beginning-position))
         (remainder (% (- (point) line-start) tab-width))
         (forward-step (- tab-width remainder))
         ;; Backward commands at a boundary check only the spaces behind point.
         (check-end (if (and backward (zerop remainder))
                        (point)
                      (+ (point) forward-step))))
    (if (and (< line-start check-end)
             (<= check-end (line-end-position))
             (save-excursion
               (goto-char line-start)
               (= (skip-chars-forward " " check-end) (- check-end line-start))))
        (cond ((not backward) forward-step)
              ((zerop remainder) tab-width)
              (t remainder))
      1)))

(defun my/indent-forward-char ()
  (interactive)
  (forward-char (my/indent-step)))

(defun my/indent-backward-char ()
  (interactive)
  (backward-char (my/indent-step t)))

(defun my/indent-delete-forward ()
  (interactive)
  (delete-char (my/indent-step)))

(defun my/indent-delete-backward ()
  (interactive)
  (backward-delete-char (my/indent-step t)))

(defun my/beginning-of-indented-line ()
  "Move to the first nonblank character, or to the start of the line from there."
  (interactive)
  (let ((start (point)))
    (back-to-indentation)
    (when (= start (point))
      (move-beginning-of-line nil))))

;;; func.el ends here
