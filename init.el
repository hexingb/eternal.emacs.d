;; dependencies
;; 0. emacs 30+
;; 1. [optional] lxgw wenkai font and cascadia mono italic font
;; 2. [optional] ripgrep
;; 3. universal-ctags for etags-regen-mode
;; 4. lsp server programs: clangd, pyright-langserver, rust-analyzer, gopls


;;;; use-package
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

;;;; better defaults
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

(setq-default display-line-numbers-type t)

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

(use-package emacs
  :ensure nil
  :if (display-graphic-p)
  :config
  (set-frame-font (font-spec :family "LXGW WenKai Mono" :size 20) nil t)
  (set-fontset-font t 'han (font-spec :family "LXGW WenKai Mono"))
  (set-fontset-font t 'symbol (font-spec :family "LXGW WenKai Mono"))
  )

;; SETUP: To install the fonts, exec nerd-icons-install-fonts
;; In case github is not accessible, you can download the default
;; font file SymbolsNerdFont-Regular.ttf and save it in ~/.local/share/fonts
;; and execute: fc-cache -fv ~/.local/share/fonts
(use-package nerd-icons
  :custom
  ;; The Nerd Font you want to use in GUI
  ;; "Symbols Nerd Font Mono" is the default and is recommended
  ;; but you can use any other Nerd Font if you want
  (nerd-icons-font-family "Symbols Nerd Font Mono")
  )

(use-package doom-modeline
  :init
  (doom-modeline-mode 1)
  :config
  (setq doom-modeline-project-detection 'projec)
  (setq doom-modeline-buffer-file-name-style 'relative-from-project)
  (set-face-attribute 'mode-line nil
                      :family "Cascadia Mono"
                      :slant 'italic)
  (set-face-attribute 'mode-line-inactive nil
                      :family "Cascadia Mono"
                      :slant 'italic)
  )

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

(use-package diminish)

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

(require 'dired-x)
(add-hook 'dired-mode-hook (lambda () (dired-omit-mode 1)))
(setq dired-omit-files (concat dired-omit-files "\\|^\\..+$"))

;;;; vertico + orderless + consult + embark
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
  (setq eglot-stay-out-of '(flymake)) ;; IMPORTANT without this, the cursor moves very laggy.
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
  :bind
  (:map project-prefix-map
        ("l" . my/eglot-toggle)))

