;; dependencies
;; 0. emacs 30+
;; 1. [optional] font: LXGW WenKai Mono, Symbols Nerd Font Mono, Liberation Sans Narrow 
;; 2. [optional] ripgrep
;; 3. universal-ctags for etags-regen-mode
;; 4. lsp server programs: clangd, pyright-langserver, rust-analyzer, gopls
;; 5. [optional] libtool for compiling libvterm

;;;;;;;;;;;;;;;;
;;;; use-package
;;;;;;;;;;;;;;;;

(setq package-enable-at-startup nil)
(require 'package)
(setq package-archives '(("gnu"    . "https://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/")
                         ("nongnu" . "https://mirrors.tuna.tsinghua.edu.cn/elpa/nongnu/")
                         ("melpa"  . "https://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/"))
      package-archive-priorities '(("gnu" . 30)
                                   ("nongnu" . 20)
                                   ("melpa" . 10)))
(package-initialize)
(setq use-package-always-ensure t
      use-package-expand-minimally t)
(unless package-archive-contents
  (package-refresh-contents))

;;;;;;;;;;;;;;;;
;;;; better defaults
;;;;;;;;;;;;;;;;

;; (setq native-comp-jit-compilation nil) ; disable native compilation
;; (setq native-comp-async-jobs-number 1) ; or specify the native complation process number

(setq inhibit-startup-message t
      initial-scratch-message ""
      warning-minimum-level :error
      create-lockfiles nil
      make-backup-files nil
      show-paren-delay 0
      show-paren-style 'parenthesis
      ring-bell-function 'ignore
      custom-file (expand-file-name "custom.el" user-emacs-directory)
      system-time-locale "C"
      large-file-warning-threshold 5000000)

(menu-bar-mode -1)
(tool-bar-mode -1)
(setq tab-bar-show nil)
(when (display-graphic-p)
  (toggle-scroll-bar -1)
  (tab-bar-mode -1))
(setq-default cursor-type 'box
              indent-tabs-mode nil
              tab-width 4
              kill-whole-line t
              fill-column 80)
(add-to-list 'default-frame-alist '(fullscreen . fullboth))

(defalias 'yes-or-no-p 'y-or-n-p)
(if (file-readable-p custom-file)
    (load custom-file nil t))

(prefer-coding-system 'utf-8)
(setq locale-coding-system 'utf-8)
(set-file-name-coding-system 'utf-8)
(set-clipboard-coding-system 'utf-8)
(set-buffer-file-coding-system 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-language-environment 'utf-8)
(set-default-coding-systems 'utf-8)
(unless (eq system-type 'windows-nt)
  (set-selection-coding-system 'utf-8))
(setenv "LANG" "en_US.UTF-8")

(column-number-mode)
;; (global-display-line-numbers-mode t)
(global-so-long-mode)
(global-auto-revert-mode)
(electric-pair-mode)
(delete-selection-mode)
(savehist-mode)
(display-time-mode)
(which-function-mode)
(pixel-scroll-precision-mode)
(global-visual-line-mode)

(setq-default display-line-numbers-type t)

(require 'dired-x)
(add-hook 'dired-mode-hook (lambda () (dired-omit-mode 1)))
(setq dired-omit-files (concat dired-omit-files "\\|^\\..+$"))

(setq eshell-save-history-on-exit t
      eshell-history-size         512
      eshell-hist-ignoredups      t
      eshell-cmpl-ignore-case     t
      eshell-cp-interactive-query t
      eshell-ln-interactive-query t
      eshell-mv-interactive-query t
      eshell-rm-interactive-query t
      eshell-mv-overwrite-files   nil
      eshell-highlight-prompt     t)

(defun my-insert-date ()
  (interactive)
  (insert (format-time-string "%Y-%m-%d %H:%M" (current-time))))
(global-set-key (kbd "C-c m d") 'my-insert-date)

(defun my-insert-calendar ()
  (interactive)
  (insert (format-time-string "%Y-%m-%d" (current-time))))
(global-set-key (kbd "C-c m c") 'my-insert-calendar)

;; (global-set-key (kbd "M-SPC") 'set-mark-command) ;; use C-SPC instead
(global-set-key (kbd "C-j") nil)
(global-set-key (kbd "C-x k") 'kill-current-buffer)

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

(use-package easysession
  :demand t ;; ensures the package is loaded immediately upon startup
  :config
  (setq easysession-save-interval (* 10 60))
  (setq easysession-switch-to-save-session t)
  (setq easysession-switch-to-exclude-current nil)
  (setq easysession-setup-load-session t)
  (easysession-setup))

;;;;;;;;;;;;;;;;
;;;; appearance
;;;;;;;;;;;;;;;;

(defconst my-main-font "LXGW WenKai Mono")
(defconst my-symbol-font "Symbols Nerd Font Mono")
(defconst my-modeline-font "Liberation Sans Narrow")

(use-package emacs
  :ensure nil
  :if (display-graphic-p)
  :config
  (set-frame-font (font-spec :family my-main-font :size 26) nil t)
  (set-fontset-font t 'han (font-spec :family my-main-font))
  (set-fontset-font t 'symbol (font-spec :family my-symbol-font))
  )

;; SETUP: To install the fonts, exec nerd-icons-install-fonts
;; In case github is not accessible, you can download the default
;; font file SymbolsNerdFont-Regular.ttf saving it in ~/.local/share/fonts
;; and execute: fc-cache -fv ~/.local/share/fonts
(use-package nerd-icons
  :custom
  (nerd-icons-font-family my-symbol-font)
  )

(use-package doom-modeline
  :init
  (doom-modeline-mode 1)
  :config
  (setq doom-modeline-project-detection 'projec)
  (setq doom-modeline-buffer-file-name-style 'relative-from-project)
  (set-face-attribute 'mode-line nil
                      :family my-modeline-font
                      :slant 'italic)
  (set-face-attribute 'mode-line-inactive nil
                      :family my-modeline-font
                      :slant 'italic)
  ;; (set-fringe-mode '(0 . 0))
  )

;;;;;;;;;;;;;;;;
;;;; vertico + orderless + marginalia + consult + embark + corfu + cape
;;;;;;;;;;;;;;;;

(use-package vertico
  :init
  (vertico-mode 1)
  :custom
  (vertico-cycle t)
  (vertico-count 36)
  (vertico-resize t)
  :bind (:map vertico-map
              ("/" . vertico-directory-enter)
              ("DEL" . vertico-directory-delete-char)
              ("M-RET" . minibuffer-force-complete-and-exit)
              ("M-TAB" . minibuffer-complete)
              ("C-r" . vertico-repeat)))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :init
  (marginalia-mode t))

(use-package consult
  :config
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  (consult-customize
   consult-line
   :initial (let ((sym (thing-at-point 'symbol))) (if sym (format "%s" sym) ""))
   consult-ripgrep
   :initial (let ((sym (thing-at-point 'symbol))) (if sym (format "%s" sym) "")))

  :bind (
         ("C-x p g" . consult-ripgrep) ;; follow project keybindings
         ("C-s" . consult-line)
         )
  )

(use-package embark
  :bind
  (("C-." . embark-act)
   ("C-;" . embark-dwim)
   ("C-h B" . embark-bindings))
  :init
  (setq prefix-help-command #'embark-prefix-help-command)
  :config
  (add-hook 'embark-collect-mode-hook #'consult-preview-at-point-mode))

(use-package embark-consult
  :after (embark consult)
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package corfu
  :ensure t
  :init
  (setq corfu-auto t
        corfu-auto-prefix 2
        corfu-auto-delay 0.15
        corfu-popupinfo-delay 0.)
  :config
  (corfu-mode 1))

(use-package cape
  :ensure t
  :init
  ;; 注册补全源，按需取舍
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)   ;; 打开缓冲区里的单词
  (add-to-list 'completion-at-point-functions #'cape-file)     ;; 文件路径补全
  (add-to-list 'completion-at-point-functions #'cape-ispell)   ;; 拼写补全
  ;; cape-elisp 用于 elisp 补全
  (add-to-list 'completion-at-point-functions #'cape-elisp))

;;;;;;;;;;;;;;;;
;;;; utilities
;;;;;;;;;;;;;;;;

(use-package ace-pinyin
  :diminish ace-pinyin-mode
  :commands (ace-pinyin-jump-char-2)
  :bind
  ("M-j" . ace-pinyin-jump-char-2))

(use-package easy-kill
  :demand t
  :config
  (global-set-key [remap kill-ring-save] #'easy-kill)
  (global-set-key [remap mark-sexp] #'easy-mark))

(use-package vlf
  :config
  (require 'vlf-setup))

(use-package which-key
  :ensure t
  :config
  (setq which-key-idle-delay 0.8)
  (which-key-mode 1))

(use-package exec-path-from-shell
  :if (memq window-system '(mac ns))
  :ensure t
  :init
  (setq exec-path-from-shell-arguments nil)
  (exec-path-from-shell-initialize))

(use-package diminish
  :config
  (diminish 'visual-line-mode))

(use-package ace-window
  :ensure t
  :config
  (setq aw-scope 'frame)
  :bind (("C-x o" . 'ace-window))
  )

(use-package mwim
  :defer 4
  :bind (("C-a" . mwim-beginning-of-code-or-line)
         ("C-e" . mwim-end-of-code-or-line))
  )

(use-package crux
  :defer 9
  :bind (("C-c f" . crux-recentf-find-file)
         ("C-c r" . crux-rename-file-and-buffer)
         ("C-c D" . crux-delete-file-and-buffer))
  )

(use-package amx
  :ensure t
  :init (amx-mode))

;;;; Why not expand your vocabulary?

;; (use-package dictionary
;;   :commands (dictionary-lookup-definition))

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

;;;;;;;;;;;;;;;;
;;;; project management
;;;;;;;;;;;;;;;;

(use-package magit
  :custom
  ;; display magit-status and diff buffer fullscreen
  (magit-display-buffer-function #'magit-display-buffer-fullcolumn-most-v1)
  :bind
  (:map project-prefix-map
        ("v" . magit-status))
  )

(use-package yasnippet
  :defer 2
  :diminish yas-minor-mode
  :config
  (yas-reload-all)
  (setq require-final-newline nil)
  :hook
  ((text-mode
    prog-mode
    conf-mode
    org-mode
    snippet-mode) . yas-minor-mode-on)
  :custom
  (yas-prompt-functions '(yas-completing-prompt))
  )

(use-package yasnippet-snippets :after yasnippet)

(use-package apheleia
  :diminish
  :init
  (apheleia-global-mode t)
  :config
  ;; If no .clang-format is found, do nothing.
  (setf (alist-get 'clang-format apheleia-formatters)
        '("clang-format" "-style=file" "-fallback-style=none" "-assume-filename" (or (buffer-file-name) "main.cpp")))
  (setf (alist-get 'prettier apheleia-formatters)
        '("prettier" "--require-config" "--stdin-filepath" (buffer-file-name))))

(use-package yafolding
  :bind
  (:map yafolding-mode-map
        ("C-c x p" . yafolding-hide-parent-element)
        ("C-c x e" . yafolding-toggle-element)
        ("C-c x a" . yafolding-toggle-all))
  :hook
  (prog-mode . yafolding-mode))

(use-package treemacs
  :custom
  (treemacs-follow-mode t)
  (treemacs-project-follow-mode t)
  (treemacs-width 32))

(use-package project
  :ensure nil
  :custom
  (project-vc-extra-root-markers '(".project"))
  (project-auto-enable-backends t)
  :bind
  (
   (:map project-prefix-map
         ("a" . ff-find-related-file)
         ("4 a" . my/ff-find-related-file-other-window)
         ("t" . treemacs))
   )
  :config
  (defun my/ff-find-related-file-other-window ()
    (interactive)
    (ff-find-related-file t)))

(use-package ibuffer
  :bind ("C-x C-b" . ibuffer)
  )

(use-package ibuffer-vc
  :hook (ibuffer . (lambda () (ibuffer-vc-set-filter-groups-by-vc-root))))

(use-package edit-indirect)

(use-package etags-regen
  :config
  (etags-regen-mode 1)
  (setq etags-regen-program "ctags -e")
  (setq etags-regen-ignores '("build/**" "dist/**" "*.min.js")))

(use-package flymake
  :ensure nil
  :init
  (setq flymake-no-changes-timeout 1.5)
  (setq flymake-start-syntax-check-on-newline nil)
  (setq flymake-max-errors 30)
  (setq flymake-max-warnings 30)
  (setq flymake-fringe-indicator-position nil)
  (setq flymake-warning-face 'warning)
  (setq flymake-error-face 'error)
  )

(use-package eglot
  :init
  (setq eglot-stay-out-of '(flymake)) ;; CAUTION! Without this, the cursor moves very laggy.
  (setq eglot-autoshutdown t)
  (setq eglot-server-programs
        '((c-mode . ("clangd" "--inlay-hints=0" "--header-insertion=never"))
          (c-ts-mode . ("clangd" "--inlay-hints=0" "--header-insertion=never"))
          (c++-mode . ("clangd" "--inlay-hints=0" "--header-insertion=never"))
          (c++-ts-mode . ("clangd" "--inlay-hints=0" "--header-insertion=never"))
          (python-mode . ("pyright-langserver" "--stdio"))
          (python-ts-mode . ("pyright-langserver" "--stdio"))
          (rust-mode . ("rust-analyzer"))
          (rust-ts-mode . ("rust-analyzer"))
          (go-mode . ("gopls"))
          (go-ts-mode . ("gopls"))
          )
        )
  :config
  (setq eglot-events-buffer-config '(:size 0)
        eglot-report-progress nil
        eglot-inlay-hints nil
        eglot-document-highlight nil
        eglot-eldoc-enable nil
        eglot-sync-connect nil)

  (defun my/eglot-toggle ()
    "Toggle Eglot on/off for current buffer."
    (interactive)
    (if (eglot-managed-p)
        (progn
          (call-interactively #'eglot-shutdown)
          (revert-buffer t t))
      (eglot-ensure)))
  :bind (
         :map project-prefix-map
         ("l" . my/eglot-toggle)
         :map eglot-mode-map
         ("C-c e l" . eglot-list-connections)
         ("C-c e a" . eglot-code-actions)
         ("C-c e o" . eglot-code-actions-organize-imports)
         ("C-c e r" . eglot-rename)
         ("C-c e d" . eglot-find-declaration)
         ("C-c e f" . eglot-format))

  ;; I spent lots of time on configuring enable or disable eglot with C/C++ projects
  ;; on the condition whether compile_commands.json was presented. At last I decided
  ;; to toggle eglot manually.
  ;; :hook (prog-mode . eglot-ensure)
  )

(use-package eldoc
  :diminish
  :config
  (global-eldoc-mode 1)
  (setq eldoc-echo-area-use-multiline-p 3
        eldoc-echo-area-display-truncation-message nil))

(use-package eldoc-box
  :diminish eldoc-box-hover-mode
  :custom
  (eldoc-box-max-pixel-width 720)
  (eldoc-box-max-pixel-height 900)
  (eldoc-box-lighter "")
  :hook (prog-mode . eldoc-box-hover-mode))

(use-package realgud)

;;;; I have no idea about the benefits of using treesit.
;;;; Anyhow, If you like it, do run M-x treesit-auto-install-all

;; (use-package treesit-auto
;;   :demand t
;;   :config
;;   (global-treesit-auto-mode))

;;;;;;;;;;;;;;;;
;;;; programming languages
;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;
;;;; Org mode GTD
;;;;;;;;;;;;;;;;

(use-package org-appear
  :config
  (setq org-appear-autolinks t)
  :hook (org-mode . org-appear-mode))

(require 'org-id)
(setq org-id-link-to-org-use-id 'create-if-interactive-and-no-custom-id)

(defconst my-org-root-directory "~/org")
(defconst my-org-default-file (expand-file-name "index.org" my-org-root-directory))
(defconst my-org-journal-file (expand-file-name "logs/journal.org" my-org-root-directory))
(defconst my-org-publish-directory "~/www")

(use-package org
  :ensure nil
  :config
  (setq org-agenda-start-on-weekday 1
        org-agenda-include-diary t
        org-agenda-inhibit-startup t ;; ~50x speedup
        org-agenda-use-tag-inheritance nil ;; 3-4x speedup
        org-clock-in-switch-to-state "Proceeding"
        org-clock-into-drawer t ;; Save clock data and notes in the LOGBOOK drawer
        ;; Removes clocked tasks with 0:00 duration
        org-clock-out-remove-zero-time-clocks t)

  ;; https://jeffbradberry.com/posts/2022/06/orgmode-multiple-files/
  (setq org-agenda-files (mapcar 'file-truename (list
                                                 my-org-default-file
                                                 ;; other files if you want
                                                 )))

  (setq org-refile-targets '((my-org-default-file :level . 1)
                             ;; other files if you want
                             ))

  ;; configure org-capture templates; more details, see https://emacsdocs.org/docs/org/Capture-templates
  (setq org-capture-templates
        '(
          ("i" "Inbox" entry (file+headline my-org-default-file "Inbox") "* TODO %?\n" :empty-lines 1 :jump-to-captured nil)

          ("j" "Journal")
          ("jj" "Journal" entry (file+datetree my-org-journal-file) "* Journal: %<%H:%M>\n%?\n" :kill-buffer t)
          ("jt" "Trading" entry (file+datetree my-org-journal-file) "* Trading: %<%H:%M>\n%?\n" :kill-buffer t)

          ("w" "Work")
          ("ww" "Tasks" entry (file+headline my-org-default-file "Work") "* TODO Task: %<%Y-%m-%d %H:%M> %? :work:\n")
          ("wl" "Logs" entry (file+headline my-org-default-file "Work") "* Log: %<%Y-%m-%d %H:%M> %? :work:\n")
          ))

  (setq org-reverse-note-order t)

  (setq org-todo-keywords
        '((sequence "TODO(t!)" "Proceeding(p!)" "DONE(d!)")))

  (setq org-todo-keyword-faces
        '(("TODO" . "red")
          ("Proceeding" . (:foreground "#ffd700" :weight bold))
          ("DONE" . "green")))

  (setq org-tag-alist '(("work" . ?w) ("study" . ?s) ("coding" . ?c)))

  (advice-add 'org-refile :after
              (lambda (&rest _)
                (org-save-all-org-buffers)))

  (advice-add 'org-capture :after
              (lambda (&rest _)
                (org-save-all-org-buffers)))
  :bind
  (("C-c d" . org-cycle-agenda-files)
   ("C-c c" . org-capture)
   ("C-c a" . org-agenda)
   :map org-mode-map
   ("C-," . nil)
   ("C-'" . nil)))

;;;;
;;;; A notifier function begins
;;;;

(defvar my-notifier-blink-timer nil
  "当前 mode-line 闪烁通知的定时器。")
(defvar my-notifier-blink-state nil
  "闪烁状态切换标记。")
(defvar my-notifier-blink-elem nil
  "保存插入到 global-mode-string 的元素，用于精准删除。")

(defun my-notifier-blink-start (text &optional blink-interval timeout)
  "Mode-line 闪烁提醒。
TEXT：提示文字
BLINK-INTERVAL：闪烁间隔（默认 0.4s）
TIMEOUT：总时长，超时自动清除（默认 3s）"
  (interactive "sBlink text: \nnBlink interval: \nnTimeout seconds: ")
  ;; 先清理上一次残留，防止多个通知叠加
  (my-notifier-blink-stop)

  (setq blink-interval (or blink-interval 0.4)
        timeout (or timeout 3)
        my-notifier-blink-state nil
        my-notifier-blink-elem
        `(:eval (if my-notifier-blink-state
                    (propertize ,text 'face '(:foreground "#ff4444" :weight bold))
                  (propertize ,text 'face '(:foreground "#ffdd00" :weight bold)))))

  ;; 插入到 global-mode-string 末尾
  (add-to-list 'global-mode-string my-notifier-blink-elem t)

  ;; 闪烁定时器
  (setq my-notifier-blink-timer
        (run-with-timer 0 blink-interval
                        (lambda ()
                          (setq my-notifier-blink-state (not my-notifier-blink-state))
                          (force-mode-line-update t))))

  ;; 超时定时器：到点自动关掉
  (run-with-timer timeout nil #'my-notifier-blink-stop))

(defun my-notifier-blink-stop ()
  "停止闪烁、移除提示元素，恢复 mode-line。"
  (interactive)
  (when my-notifier-blink-timer
    (cancel-timer my-notifier-blink-timer)
    (setq my-notifier-blink-timer nil))
  (when my-notifier-blink-elem
    (setq global-mode-string (delq my-notifier-blink-elem global-mode-string))
    (setq my-notifier-blink-elem nil))
  (setq my-notifier-blink-state nil)
  (force-mode-line-update t))

;;;;
;;;; A notifier function ends
;;;;

(use-package org-pomodoro
  :init
  (setq org-pomodoro-format "💪%s")
  (setq org-pomodoro-short-break-format "👓%s")
  (setq org-pomodoro-long-break-format "💧%s")
  (setq org-pomodoro-play-sounds nil)
  (setq org-pomodoro-manual-break nil) ;; or t if interruptions is not expected
  (setq org-pomodoro-keep-killed-pomodoro-time t)
  (setq org-pomodoro-length 25)
  (setq org-pomodoro-short-break-length 5)
  (setq org-pomodoro-long-break-length 20)
  (setq org-pomodoro-long-break-frequency 4)
  (setq org-clock-clocked-in-display nil) ;; display in header line; see below
  :bind ("C-c p" . org-pomodoro)

  :config
  (add-hook 'org-pomodoro-finished-hook
            (lambda ()
              (my-notifier-blink-start "Take A Rest" 0.5 5)))
  (add-hook 'org-pomodoro-break-finished-hook
            (lambda ()
              (my-notifier-blink-start "START NOW!" 0.5 5)))

  (defun with-face (str &rest face-plist)
    (propertize str 'face face-plist))

  ;; Show the clocked-in task - if any - in the header line
  (defun my-show-org-clock-in-header-line ()
    (setq-default header-line-format '(("Task: "
                                        (:eval (with-face org-mode-line-string
                                                          :background "forest green"
                                                          :foreground "purple"
                                                          :weight 'bold
                                                          ))
                                        )))
    (org-save-all-org-buffers)
    )

  (defun my-hide-org-clock-in-header-line ()
    (setq-default header-line-format nil)
    (org-save-all-org-buffers)
    )
  (add-hook 'org-clock-in-hook 'my-show-org-clock-in-header-line)
  (add-hook 'org-clock-out-hook 'my-hide-org-clock-in-header-line)
  (add-hook 'org-clock-cancel-hook 'my-hide-org-clock-in-header-line)
  ;; use C-c C-x C-j to jump back the current org clock entry
  ;; use C-u C-c p to resume the task
  )

;;;;;;;;;;;;;;;;
;;;; Org export
;;;;;;;;;;;;;;;;

(use-package org-contrib)

(use-package htmlize
  :config
  (setq org-html-htmlize-output-type 'inline-css)
  :commands (org-export-dispatch))

(use-package org
  :ensure nil
  :config
  (require 'ox-publish)
  (require 'ox-md nil t) ;; for markdown export
  (setq org-export-html-coding-system 'utf-8-unix)
  (setq org-html-viewport nil)
  (setq org-export-with-toc 3
        org-export-headline-levels 3
        org-export-with-section-numbers t
        org-export-with-smart-quotes t
        org-export-with-sub-superscripts '{}
        org-export-allow-bind-keywords t ;; it's dangerous to enable this, anyway.
        )
  (setq org-publish-project-alist
        `(
          ("notes"
           :base-directory ,my-org-root-directory
           :base-extension "org"
           :publishing-directory ,my-org-publish-directory
           :recursive t
           :publishing-function org-html-publish-to-html
           :auto-sitemap nil ;; or t with following optionis
           ;; :sitemap-title "All Posts"
           ;; :sitemap-filename "posts.org"
           ;; :sitemap-style tree ;; or list
           ;; :sitemap-sort-files anti-chronologically ;; newer files first
           :author ,user-full-name
           :email ,user-mail-address
           :htmlized-source t
           :with-creator t
           :exclude ,(regexp-opt '("archive" "dotfiles" "logs" "static"))
           :exclude-tags ("noexport" "todo")
           :html-preamble nil
           :html-postamble nil
           :html-head nil
           :html-doctype "html5"
           :html-html5-fancy t
           :html-head-include-scripts nil
           :html-head-include-default-style nil
           )
          ("notes-static"
           :base-directory ,my-org-root-directory
           :base-extension "css\\|js\\|svg\\|png\\|jpg\\|gif\\|ico\\|pdf\\|mp3\\|ogg\\|swf"
           :publishing-directory ,my-org-publish-directory
           :recursive t
           :publishing-function org-publish-attachment
           :exclude ,(regexp-opt '("archive" "dotfiles" "logs" "static"))
           )

          ("gtd" :components ("notes" "notes-static"))
          ))
  )
