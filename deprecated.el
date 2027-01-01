
;; Show the tab-bar as soon as tab-bar functions are invoked
(setopt tab-bar-show 1)
;; Add the time to the tab-bar, if visible
(add-to-list 'tab-bar-format 'tab-bar-format-align-right 'append)
(add-to-list 'tab-bar-format 'tab-bar-format-global 'append)

;; A transient menu to make working with the tab-bar easier
;; The `transient' library is built-in and makes defining little menus
;; easy to work with. Activate this menu with `C-c C-t'.
(use-package transient
  :ensure nil                           ; built-in
  :config
  ;; You can define as many of these as you like
  (transient-define-prefix tab-bar-transient ()
    "Tab-bar menu"
    [["Creation"
      ("t" "new tab" tab-bar-new-tab)
      ("n" "next command in new tab" other-tab-prefix)]
     ["Movement"
      ("j" "jump to tab" tab-switch)
      ("h" "move left" tab-bar-move-tab-backward :transient t)
      ("l" "move right" tab-bar-move-tab :transient t)]]
    [["Management"
      ("r" "rename tab" tab-rename)]]
    [[""
      ("RET" "Done" transient-quit-one)]])
  :bind (:map global-map
              ("C-c C-t" . tab-bar-transient)))


(display-time-mode)
(pixel-scroll-precision-mode)


(setq flymake-start-syntax-check-on-newline nil)
(setq flymake-max-errors 30)
(setq flymake-max-warnings 30)

(setq flymake-warning-face 'warning)
(setq flymake-error-face 'error)

(setq eglot-inlay-hints nil
      eglot-document-highlight nil
      eglot-eldoc-enable nil)

(use-package eldoc-box
  :diminish eldoc-box-hover-mode
  :custom
  (eldoc-box-max-pixel-width 720)
  (eldoc-box-max-pixel-height 900)
  (eldoc-box-lighter "")
  :hook (prog-mode . eldoc-box-hover-mode))


;;; Phase 3 variables

;; Org-roam variables
(setq org-roam-directory "~/Documents/org-roam/")
(setq org-roam-index-file "~/Documents/org-roam/index.org")


(advice-add 'org-capture :after
            (lambda (&rest _)
              (org-save-all-org-buffers)))

;; Advanced: Custom link types
;; This example is for linking a person's 7-character ID to their page on the
;; free genealogy website Family Search.
(setq org-link-abbrev-alist
      '(("family_search" . "https://www.familysearch.org/tree/person/details/%s")))

(use-package tempel
  ;; By default, tempel looks at the file "templates" in
  ;; user-emacs-directory, but you can customize that with the
  ;; tempel-path variable:
  ;; :custom
  ;; (tempel-path (concat user-emacs-directory "custom_template_file"))
  :bind (("M-*" . tempel-insert)
         ("M-+" . tempel-complete)
         :map tempel-map
         ("C-c RET" . tempel-done)
         ("C-<down>" . tempel-next)
         ("C-<up>" . tempel-previous)
         ("M-<down>" . tempel-next)
         ("M-<up>" . tempel-previous))
  :init
  ;; Make a function that adds the tempel expansion function to the
  ;; list of completion-at-point-functions (capf).
  (defun tempel-setup-capf ()
    (add-hook 'completion-at-point-functions #'tempel-expand -1 'local))
  ;; Put tempel-expand on the list whenever you start programming or
  ;; writing prose.
  (add-hook 'prog-mode-hook 'tempel-setup-capf)
  (add-hook 'text-mode-hook 'tempel-setup-capf))

;;;; I have no idea about the benefits of using treesit.
;;;; Anyhow, If you like it, do run M-x treesit-auto-install-all

;; (use-package treesit-auto
;;   :demand t
;;   :config
;;   (global-treesit-auto-mode))


(use-package emacs
  :config
  ;; Code folding config
  ;; (setopt hs-show-indicators t)         ; Show collapse indicators in margin
  ;; (setopt hs-display-lines-hidden t)    ; Show number of collapsed lines

  ;; Treesitter config
  ;; Enable tree-sitter in all available modes
  (setq treesit-enabled-modes t)
  ;; Amount to highlight: integer between 1-4; 4 is max highlighting
  (setq treesit-font-lock-level 3)
  ;; What to do if language grammar not installed: default is `ask';
  ;; other options are `always', and `ask-dir'.
  (setq treesit-auto-install-grammar 'ask)

  :hook
  ;; Auto parenthesis matching
  ((prog-mode . electric-pair-mode)))

;;;; The desktop-save-mode works well, except that it conflicts with etags-regen-mode sometimes.

;; (require 'desktop)
;; (setq desktop-restore-eager 2
;;       desktop-dirname             user-emacs-directory
;;       desktop-base-file-name      "emacs.desktop"
;;       desktop-base-lock-name      "lock"
;;       desktop-path                (list desktop-dirname)
;;       desktop-save                t
;;       desktop-files-not-to-save   "^$" ;reload tramp paths
;;       desktop-load-locked-desktop nil
;;       desktop-auto-save-timeout   30)
;; (unless noninteractive
;;   (desktop-save-mode 1))

;;;; Try easysession instead.

;; Corfu: Popup completion-at-point
;; (use-package corfu
;;   :init
;;   (global-corfu-mode)
;;   :bind
;;   (:map corfu-map
;;         ("SPC" . corfu-insert-separator)
;;         ("C-n" . corfu-next)
;;         ("C-p" . corfu-previous)))

;;;;;;;;;;;;;;;; not this package in my package list
;; Part of corfu
;; (use-package corfu-popupinfo
;;   :after corfu
;;   :ensure t
;;   :hook (corfu-mode . corfu-popupinfo-mode)
;;   :custom
;;   (corfu-popupinfo-delay '(0.25 . 0.1))
;;   (corfu-popupinfo-hide nil)
;;   :config
;;   (corfu-popupinfo-mode))

;;;; I use ace-pinyin instead.

;; (use-package avy
;;   :demand t
;;   :bind (("C-c j" . avy-goto-line)
;;          ("s-j"   . avy-goto-char-timer)
;; 	 :map isearch-mode-map
;; 	 ("s-j" . avy-isearch)		; Jump to highlighted isearch candidate
;; 	 ))

;;;; pinentry is useless at present.

;; (use-package pinentry
;;   :demand t
;;   :init
;;   (setq epg-pinentry-mode 'loopback)
;;   :config
;;   (require 'epg)
;;   (pinentry-start))

;;;; I switch to easysession.

;; (use-package recentf
;;   :defer 9
;;   :custom
;;   (recentf-auto-cleanup 432000)
;;   (recentf-max-saved-items 128)
;;   (recentf-save-file (concat user-emacs-directory "/recentf"))
;;   :config
;;   (recentf-mode 1))

;;;; Following vterm and vterm-toggle work well. However I prefer eshell.
;;;; To compile libvterm, libtool is needed.

;; (use-package vterm
;;   :custom
;;   (vterm-buffer-name-string "vterm %s")
;;   :config
;;   (add-hook 'vterm-mode-hook (lambda ()
;;                                (display-line-numbers-mode -1)
;;                                (global-hl-line-mode -1))))

;; (use-package vterm-toggle
;;   :custom
;;   (vterm-toggle-fullscreen-p t "Open a vterm in another window.")
;;   (vterm-toggle-scope 'project)
;;   :bind (("C-c t" . #'vterm-toggle)))
