;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

;;; settings
(setq inhibit-startup-screen t)
(setq make-backup-files nil)
(setq auto-save-default nil)
(setq kill-whole-line t)

(setq-default truncate-lines t)
(setq-default tab-width 4)
(setq-default indent-tabs-mode nil)

;;; customize
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; package
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

;;; frame and line display
(when (display-graphic-p)
  (setf (alist-get 'width default-frame-alist) 180
        (alist-get 'height default-frame-alist) 50
        (alist-get 'tool-bar-lines default-frame-alist) 0
        (alist-get 'vertical-scroll-bars default-frame-alist) nil))

;;; language servers
(add-hook 'c++-ts-mode-hook #'eglot-ensure)
(add-hook 'csharp-ts-mode-hook #'eglot-ensure)

;;; whitespace display
(require 'whitespace)
(setq whitespace-style '(face trailing tabs spaces empty space-mark tab-mark)
      whitespace-display-mappings
      '((space-mark ?\u3000 [?\u25a1])
        (tab-mark ?\t [?\u00BB ?\t] [?\\ ?\t]))
      whitespace-space-regexp "\\(\u3000+\\)"
      whitespace-action nil)

(let ((background "#232323"))
  (set-face-attribute 'whitespace-trailing nil
                      :background background :foreground "DeepPink" :underline t)
  (set-face-attribute 'whitespace-tab nil
                      :background background :foreground "LightSkyBlue" :underline t)
  (set-face-attribute 'whitespace-space nil
                      :background background :foreground "GreenYellow" :weight 'bold)
  (set-face-attribute 'whitespace-empty nil :background background))

(global-whitespace-mode 1)

;;; key bindings
(load-file (locate-user-emacs-file "func.el"))

(keymap-global-set "C-a" #'my/beginning-of-indented-line)
(keymap-global-set "C-h" #'backward-delete-char)
(keymap-global-set "C-x C-b" #'electric-buffer-list)

;;; skk
(use-package skk
  :ensure ddskk
  :defer t
  :init
  (setq default-input-method "japanese-skk")
  :config
  (setq-default skk-isearch-start-mode 'latin)
  (add-hook 'isearch-mode-hook #'skk-isearch-mode-setup)
  (add-hook 'isearch-mode-end-hook #'skk-isearch-mode-cleanup))

;;; Undo and redo
(use-package undo-tree
  :ensure t
  :custom
  (undo-tree-enable-undo-in-region nil)
  (undo-tree-auto-save-history nil)
  :config
  (keymap-set undo-tree-map "C-x u" #'undo-tree-undo)
  (keymap-set undo-tree-map "C-M-/" #'undo-tree-redo)
  (global-undo-tree-mode 1))

;;; completion
(use-package company
  :ensure t
  :hook ((c++-ts-mode . company-mode)
         (csharp-ts-mode . company-mode))
  :config
  (keymap-unset company-active-map "C-h"))

;;; cc-mode
(with-eval-after-load 'cc-mode
  (keymap-set c-mode-base-map "C-f" #'my/indent-forward-char)
  (keymap-set c-mode-base-map "C-b" #'my/indent-backward-char)
  (keymap-set c-mode-base-map "C-d" #'my/indent-delete-forward)
  (keymap-set c-mode-base-map "C-h" #'my/indent-delete-backward))

;;; c-ts-mode
(add-hook 'c++-ts-mode-hook
          (lambda ()
            (setq-local c-ts-mode-indent-offset 4)))

(with-eval-after-load 'c-ts-mode
  (keymap-set c++-ts-mode-map "C-f" #'my/indent-forward-char)
  (keymap-set c++-ts-mode-map "C-b" #'my/indent-backward-char)
  (keymap-set c++-ts-mode-map "C-d" #'my/indent-delete-forward)
  (keymap-set c++-ts-mode-map "C-h" #'my/indent-delete-backward)
  (keymap-set c++-ts-mode-map "C-M-i" #'company-complete))

;;; csharp-mode
(with-eval-after-load 'csharp-mode
  (keymap-set csharp-ts-mode-map "C-f" #'my/indent-forward-char)
  (keymap-set csharp-ts-mode-map "C-b" #'my/indent-backward-char)
  (keymap-set csharp-ts-mode-map "C-d" #'my/indent-delete-forward)
  (keymap-set csharp-ts-mode-map "C-h" #'my/indent-delete-backward)
  (keymap-set csharp-ts-mode-map "C-M-i" #'company-complete))

;;; tree-sitter
(when (treesit-available-p)
  (require 'treesit)
  ;; Emacs 30 checks both grammars when loading c-ts-mode.
  (dolist (source '((c "https://github.com/tree-sitter/tree-sitter-c" "v0.24.2")
                    (cpp "https://github.com/tree-sitter/tree-sitter-cpp" "v0.23.4")
                    (c-sharp "https://github.com/tree-sitter/tree-sitter-c-sharp" "v0.24.0")))
    (let ((language (car source)))
      (add-to-list 'treesit-language-source-alist source)
      (unless (treesit-language-available-p language)
        (treesit-install-language-grammar language))))

  (when (treesit-language-available-p 'cpp)
    ;; Keep CC Mode's file detection and use Tree-sitter only for C++.
    (add-to-list 'major-mode-remap-alist '(c-mode . nil))
    (add-to-list 'major-mode-remap-alist '(c-or-c++-mode . nil))
    (add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode)))

  (when (treesit-language-available-p 'c-sharp)
    (add-to-list 'major-mode-remap-alist '(csharp-mode . csharp-ts-mode))))

;;; init.el ends here
