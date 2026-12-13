;;; -*- lexical-binding: t; -*-

;; dependencies
;; 0. emacs 30+
;; 1. [optional] font: LXGW WenKai Mono, Symbols Nerd Font Mono, Liberation Sans Narrow 
;; 2. [optional] ripgrep
;; 3. universal-ctags for etags-regen-mode
;; 4. lsp server programs: clangd, pyright-langserver, rust-analyzer, gopls
;; 5. [optional] libtool for compiling libvterm and jinx

;; NOTE: if you add new packages, make sure run M-x package-quickstart-refresh.

;;;;;;;;;;;;;;;;
;;;; use-package
;;;;;;;;;;;;;;;;

(require 'package)
(setq package-archives '(("gnu"    . "https://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/")
                         ("nongnu" . "https://mirrors.tuna.tsinghua.edu.cn/elpa/nongnu/")
                         ("melpa"  . "https://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/"))
      package-archive-priorities '(("gnu" . 30)
                                   ("nongnu" . 20)
                                   ("melpa" . 10)))
(setq use-package-always-ensure t
      use-package-expand-minimally t)

(setq user-full-name "Bao Hexing")
(setq user-mail-address "HexingB@qq.com")

(setopt initial-major-mode 'fundamental-mode)  ; default mode for the *scratch* buffer
(setopt display-time-default-load-average nil) ; this information is useless for most

;; Save existing clipboard content to the kill ring---useful if you've
;; copied something from an external program and then kill some text
;; in Emacs shortly after. Also, deduplicate kill ring contents.
(setopt save-interprogram-paste-before-kill t)
(setopt kill-do-not-save-duplicates t)

;; Don't ping url-looking things when running find-file
(setopt ffap-machine-p-known 'reject)

;; Move through windows with Ctrl-<arrow keys>
(windmove-default-keybindings 'control) ; You can use other modifiers here

;; Rebalance windows automatically when splitting
(setopt window-combination-resize t)

;; On macOS, make the first click raise the window but don't
;; reposition the cursor to where the click happened.
(setopt ns-click-through nil)

;; Prefer horizontal split on landscape monitors: `longest' is
;; default; can be `vertical' or `horizontal'.
;; See also the variable `split-width-threshold'.
(setopt split-window-preferred-direction 'longest)

;; Fix archaic defaults; justification: https://practicaltypography.com/one-space-between-sentences.html
(setopt sentence-end-double-space nil)

;; Make all confirmation prompts use `y' or `n'. Default is for some
;; prompts to ask for a full `yes' or `no' when the operation is
;; potentially dangerous. Commented out to keep the safer behavior.
                                        ; (setopt use-short-answers t)

;; Make right-click do something sensible and shift-drag behave better
(when (display-graphic-p)
  (mouse-shift-adjust-mode)
  (context-menu-mode))

;; Basic speedups
;;
;; Emacs works really hard to be incredibly compatible out-of-the-box
;; with a wide variety of languages. That comes at the cost of a
;; little performance. These tell Emacs to assume left-to-right text
;; in all buffers.
;; Remove/comment if you read right-to-left languages (Arabic, Hebrew, etc.)
(setq-default bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)

(setopt view-lossage-auto-refresh t)

(setopt enable-recursive-minibuffers t)                ; Use the minibuffer whilst in the minibuffer
(setopt completion-cycle-threshold 1)                  ; TAB cycles candidates
(setopt completions-detailed t)                        ; Show annotations
(setopt tab-always-indent 'complete)                   ; When I hit TAB, try to complete, otherwise, indent
;; (setopt completion-styles '(basic initials substring)) ; Different styles to match input to candidates

(setopt minibuffer-visible-completions t)              ; Use ↑↓ to select candidates
(setopt completion-auto-help 'always)                  ; Open completion always; `lazy' another option
(setopt completions-max-height 32)                     ; This is an arbitrary value
(setopt completions-format 'one-column)                ; Makes it easier to scroll
(setopt completions-group t)

;; Eager completion setup: show *Completions* buffer immediately
(setopt completion-auto-select 'second-tab)            ; Much more eager
(setopt completion-eager-display t)                    ; Show the completions buffer immediately
(setopt completion-eager-update t)                     ; Update display as-you-type

;; Uncomment to get automatic inline completion previews
                                        ;(completion-preview-mode)


(keymap-set minibuffer-mode-map "TAB" 'minibuffer-complete) ; TAB acts more like how it does in the shell

;; I use vertico instead of fido-mode. Make sure fido-mode is disabled.

;;;;;;;    (icomplete-vertical-mode)
;;;;;;;    (fido-vertical-mode)
;;;;;;;    (setopt icomplete-delay-completions-threshold 4000)


;; isearch is Emacs's built-in searching system
(use-package isearch
  :ensure nil                           ; already installed
  :bind
  (:map isearch-mode-map
        ("C-." . isearch-forward-thing-at-point)) ; Search for thing under cursor ;;;;;;;; It doesn't work?
  :custom
  (lazy-count-prefix-format "(%s/%s) ")
  (isearch-lazy-count t)                 ; show match count
  (isearch-allow-motion t)
  (isearch-allow-scroll t)               ; lets you scroll without breaking search
  (isearch-repeat-on-direction-change t) ; C-r immediately goes to previous match
  (isearch-wrap-pause 'no-ding)          ; Automatically wrap search to top
  )

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Interface enhancements/defaults
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setopt menu-bar-mode nil)
;; Mode line information
(setopt line-number-mode t)                        ; Show current line in modeline
(setopt column-number-mode t)                      ; Show column as well
(setopt mode-line-collapse-minor-modes nil)        ; nil default; set to `t' to hide minor modes

(setopt x-underline-at-descent-line nil)           ; Prettier underlines
(setopt switch-to-buffer-obey-display-actions t)   ; Make switching buffers more consistent

(setopt show-trailing-whitespace nil)      ; By default, don't underline trailing spaces
(setopt indicate-buffer-boundaries 'left)  ; Show buffer top and bottom in the margin

;; Enable horizontal scrolling
(setopt mouse-wheel-tilt-scroll t)
(setopt mouse-wheel-flip-direction t)

;; Update the cursor shape inside a terminal; e.g. when in insert mode
;; when using Evil (Vim emulation) change the cursor to a bar.
(setopt xterm-update-cursor t)

;; These are too personal to prescribe a default; uncomment and
;; configure according to your tastes
                                        ;(setopt indent-tabs-mode nil) ; Only use spaces to perform indentation
                                        ;(setopt tab-width 4)

;; Misc. UI tweaks
(blink-cursor-mode -1)                                ; Steady cursor
(pixel-scroll-precision-mode)                         ; Smooth scrolling
;; If you use a mouse and scrolling seems a little jittery, you might
;; want to set this to `nil':
                                        ;(setopt pixel-scroll-precision-interpolate-mice nil)

;; Makes it easier to repeat commands; `C-x o C-x o' becomes `C-x o o'
;; See https://karthinks.com/software/it-bears-repeating/
(repeat-mode)

;; Display line numbers in programming mode
(add-hook 'prog-mode-hook 'display-line-numbers-mode)
(setopt display-line-numbers-width 3)           ; Set a minimum width

;; Nice line wrapping when working with text
(add-hook 'text-mode-hook 'visual-line-mode)

(setopt global-hl-line-sticky-flag 'window) ; Every window gets own hl-line instance
(global-hl-line-mode)

;; Use this to enable the line highlight in only certain modes:
                                        ;(let ((hl-line-hooks '(text-mode-hook prog-mode-hook)))
                                        ;  (mapc (lambda (hook) (add-hook hook 'hl-line-mode)) hl-line-hooks))

;; Show the tab-bar as soon as tab-bar functions are invoked
(setopt tab-bar-show 1)

;; Add the time to the tab-bar, if visible
(add-to-list 'tab-bar-format 'tab-bar-format-align-right 'append)
(add-to-list 'tab-bar-format 'tab-bar-format-global 'append)
(setopt display-time-format "%a %F %T")
(setopt display-time-interval 1)
(display-time-mode)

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

;; (use-package emacs
;;   :config
;;   (load-theme 'modus-vivendi))          ; for light theme, use modus-operandi


;;;;;;;;;;;;;;;;
;;;; better defaults
;;;;;;;;;;;;;;;;

;; (setq native-comp-jit-compilation nil) ; disable native compilation
;; (setq native-comp-async-jobs-number 1) ; or specify the native complation process number

;; If you want to turn off the welcome screen, uncomment this
;; (setopt inhibit-splash-screen t)

;; Show matching delimiters
(setopt show-paren-mode t)
(setopt show-paren-context-when-offscreen 'overlay)

(setq inhibit-startup-message t
      initial-scratch-message ""
      warning-minimum-level :error
      create-lockfiles nil
      make-backup-files nil
      show-paren-delay 0
      show-paren-style 'expression ; default is 'parenthesis and just does delimiters
      ring-bell-function 'ignore
      custom-file (expand-file-name "custom.el" user-emacs-directory)
      system-time-locale "C"
      large-file-warning-threshold 5000000)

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

;; Automatically reread from disk if the underlying file changes by
;; using the OS file change notification interface rather than
;; repeatedly polling to see if there are changes.
;;
;; Some systems don't do file notifications well; see
;; https://todo.sr.ht/~ashton314/emacs-bedrock/11
;; Set this to `nil' if Emacs is having trouble picking up changes.
(setopt auto-revert-avoid-polling t)
(setopt auto-revert-interval 5)
(setopt auto-revert-check-vc-info t)
(global-auto-revert-mode)

(electric-pair-mode)
(delete-selection-mode)

;; Save history of minibuffer: future invocations will have
;; recently-used selections sorted first
(savehist-mode)


(display-time-mode)
(which-function-mode)
(pixel-scroll-precision-mode)
(global-visual-line-mode)

(setq-default display-line-numbers-type t)

(use-package dired-x
  :ensure nil
  :after dired
  :demand t
  :hook (dired-mode . dired-omit-mode)
  :config
  (setq dired-omit-files (concat dired-omit-files "\\|^\\..+$")))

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

(add-hook 'text-mode-hook 'visual-wrap-prefix-mode)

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
  (setq doom-modeline-project-detection 'project)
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
              ("DEL" . vertico-directory-delete-char)
              ("M-RET" . minibuffer-force-complete-and-exit)
              ("M-TAB" . minibuffer-complete)
              ("C-r" . vertico-repeat)))

(use-package vertico-directory
  :ensure nil
  :after vertico
  :bind (:map vertico-map
              ("M-DEL" . vertico-directory-delete-word)))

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
  ;; Narrowing lets you restrict results to certain groups of candidates
  (setq consult-narrow-key "<")
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  (consult-customize
   consult-line
   :initial (let ((sym (thing-at-point 'symbol))) (if sym (format "%s" sym) ""))
   consult-ripgrep
   :initial (let ((sym (thing-at-point 'symbol))) (if sym (format "%s" sym) "")))

  :bind (
         ;; Drop-in replacements
         ("C-x b" . consult-buffer)     ; orig. switch-to-buffer
         ("M-y"   . consult-yank-pop)   ; orig. yank-pop
         ;; Searching
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)       ; Alternative: rebind C-s to use
         ("M-s s" . consult-line)       ; consult-line instead of isearch, bind
         ("M-s L" . consult-line-multi) ; isearch to M-s s
         ("M-s o" . consult-outline)

         ("C-x p g" . consult-ripgrep) ;; follow project keybindings
         ("C-s" . consult-line)

         ;; Isearch integration
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)   ; orig. isearch-edit-string
         ("M-s e" . consult-isearch-history) ; orig. isearch-edit-string
         ("M-s l" . consult-line)            ; needed by consult-line to detect isearch
         ("M-s L" . consult-line-multi)      ; needed by consult-line to detect isearch
         )
  )

;; Embark: supercharged context-dependent menu; kinda like a
;; super-charged right-click.
(use-package embark
  :demand t
  :after (avy embark-consult)
  :bind ;; (("C-c a" . embark-act))        ; bind this to an easy key to hit
  (("C-." . embark-act)
   ("C-;" . embark-dwim)
   ("C-h B" . embark-bindings))
  :init
  (setq prefix-help-command #'embark-prefix-help-command)
  ;; Add the option to run embark when using avy
  (defun bedrock/avy-action-embark (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)

  ;; After invoking avy-goto-char-timer, hit "." to run embark at the next
  ;; candidate you select
  (setf (alist-get ?. avy-dispatch-alist) 'bedrock/avy-action-embark)

  :config
  ;; Replace which-key-mode with a completing-read menu that does
  ;; approximately the same thing
  (which-key-mode -1)
  ;; (setopt embark-auto-prefix-help-delay 1.0)
  ;; (embark-auto-prefix-help-mode) ;; not found this mode in embark-1.2
  )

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

;; Pretty icons for corfu
(use-package kind-icon
  :if (display-graphic-p)
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'kind-icon-margin-formatter))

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

;; Fancy completion-at-point functions; there's too much in the cape package to
;; configure here; dive in when you're comfortable!
(use-package cape
  :ensure t
  :init
  ;; Register completion sources, enable/disable as needed
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)   ;; Open words in buffer
  (add-to-list 'completion-at-point-functions #'cape-file)     ;; File path completion
  (add-to-list 'completion-at-point-functions #'cape-ispell)   ;; Spelling completion
  ;; cape-elisp for elisp completion
  (add-to-list 'completion-at-point-functions #'cape-elisp))

;;;;;;;;;;;;;;;;
;;;; utilities
;;;;;;;;;;;;;;;;

(use-package eshell
  :init
  (defun bedrock/setup-eshell ()
    ;; Something funny is going on with how Eshell sets up its keymaps; this is
    ;; a work-around to make C-r bound in the keymap
    (keymap-set eshell-mode-map "C-r" 'consult-history))
  :hook ((eshell-mode . bedrock/setup-eshell)))

;;;; Eat: Emulate A Terminal
;; (use-package eat
;;   :custom
;;   (eat-term-name "xterm")
;;   :config
;;   (eat-eshell-mode)                     ; use Eat to handle term codes in program output
;;   (eat-eshell-visual-command-mode))     ; commands like less will be handled by Eat

;;;; manual installation:
;;;; wget "https://github.com/dakra/ghostel/releases/download/v0.68.0/ghostel-module-x86_64-linux.so" -O ~/.emacs.d/elpa/ghostel-20261201.918/ghostel-module.so
(use-package ghostel
  :defer t
  :ensure t
  ;; :custom
  ;; (ghostel-shell-integration nil) ;; if your fish shell version is low
  )

(use-package ghostel-eshell
  :ensure nil ;; already in ghostel
  :defer t
  :hook (eshell-load . ghostel-eshell-visual-command-mode))

(use-package ghostel-org
  :ensure nil ;; already in ghostel
  :defer t
  :after org)

;;;; I use ace-pinyin instead.

;; (use-package avy
;;   :demand t
;;   :bind (("C-c j" . avy-goto-line)
;;          ("s-j"   . avy-goto-char-timer)
;; 	 :map isearch-mode-map
;; 	 ("s-j" . avy-isearch)		; Jump to highlighted isearch candidate
;; 	 ))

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
  :commands vlf
  :init
  ;; Install the large-file prompt and Dired binding without loading the viewer.
  (require 'vlf-setup)
  ;; Dired-X may load on the first Dired buffer and overwrite VLF's binding.
  (with-eval-after load 'dired-x
                   (keymap-set dired-mode-map "V" #'dired-vlf)))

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

;; Olivetti: Set the window margins so your text is centered
(use-package olivetti
  :defer t
  ;; Uncomment below to make olivetti-mode turn on automatically in certain modes
                                        ; :hook ((markdown-mode . olivetti-mode))
  )

;;;; Why not expand your vocabulary?

;; (use-package dictionary
;;   :commands (dictionary-lookup-definition))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Dictionary
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setopt dictionary-use-single-buffer t)
(setopt dictionary-server "dict.org")

;; Jinx: Enchanted spell-checking
;; NOTICE: see the Jinx README https://github.com/minad/jinx for
;; installation instructions

(use-package jinx
  :ensure t
  :hook (((text-mode prog-mode org-mode) . jinx-mode))
  :bind (("C-;" . jinx-correct))
  :config
  (add-to-list 'jinx-exclude-regexps '(t "\\cc\\|\\cj\\|\\ch"))
  :custom
  (jinx-camel-modes '(prog-mode))
  (jinx-delay 0.01))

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
  :commands treemacs
  :custom
  (treemacs-width 32)
  :config
  (treemacs-follow-mode t)
  (treemacs-project-follow-mode t))

(use-package project
  :ensure nil
  :custom
  (project-mode-line t)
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
  :defer t
  :hook (ibuffer . (lambda () (ibuffer-vc-set-filter-groups-by-vc-root))))

(use-package edit-indirect :defer t)

(use-package etags-regen
  :config
  (etags-regen-mode 1)
  (setq etags-regen-program "ctags -e")
  (setq etags-regen-ignores '("build/**" "dist/**" "*.min.js")))

(use-package flymake
  :ensure nil
  :defer t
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
  :ensure nil
  :commands (eglot eglot-ensure)
  :custom
  (eglot-send-changes-idle-time 0.1)
  (eglot-extend-to-xref t)              ; activate Eglot in referenced non-project files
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
  ;; Avoid changing line heights if your font is wonky. See
  ;; https://github.com/joaotavora/eglot/discussions/1492
  (setopt eglot-code-action-indicator "h")

  (fset #'jsonrpc--log-event #'ignore)  ; massive perf boost---don't log every event
  ;; You can set various options for each language server. For
  ;; example, you can raise the number of completions surfaced by a
  ;; given langauge server to Emacs:
  (setopt eglot-workspace-configuration
	      '((haskell (maxCompletions . 100))
	        (elixir  (maxCompletions . 100))))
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

                                        ; :hook
                                        ; (((python-mode ruby-mode elixir-mode) . eglot-ensure))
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

(use-package realgud :defer t)

(use-package markdown-mode
  :hook ((markdown-mode . visual-line-mode)))

(use-package yaml-mode :defer t)

(use-package json-mode :defer t)

(use-package emacs
  :config
  ;; Code folding config
  ;; (setopt hs-show-indicators t)         ; Show collapse indicators in margin
  ;; (setopt hs-display-lines-hidden t)    ; Show number of collapsed lines

  ;; Treesitter config
  ;; Enable tree-sitter in all available modes
  (setopt treesit-enabled-modes t)
  ;; Amount to highlight: integer between 1-4; 4 is max highlighting
  (setopt treesit-font-lock-level 3)
  ;; What to do if language grammar not installed: default is `ask';
  ;; other options are `always', and `ask-dir'.
  (setopt treesit-auto-install-grammar 'ask)

  :hook
  ;; Auto parenthesis matching
  ((prog-mode . electric-pair-mode)))

;;;; I have no idea about the benefits of using treesit.
;;;; Anyhow, If you like it, do run M-x treesit-auto-install-all

;; (use-package treesit-auto
;;   :demand t
;;   :config
;;   (global-treesit-auto-mode))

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

;;;;;;;;;;;;;;;;
;;;; programming languages
;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Org Mode critical variables
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; These variables need to be set for Org-mode's full power to be unlocked!
;;;
;;; You can read the documentation for any variable with `C-h v'. If you have
;;; Consult configured (see the `base.el' file) then it should help you find
;;; what you're looking for.

;;; Phase 1 variables

;;; Phase 2 variables

;; Agenda variables
(setq org-directory "~/org/") ; Non-absolute paths for agenda and
                                        ; capture templates will look here.

;;; Phase 3 variables

;; Org-roam variables
(setq org-roam-directory "~/Documents/org-roam/")
(setq org-roam-index-file "~/Documents/org-roam/index.org")

;;; Optional variables

;; Advanced: Custom link types
;; This example is for linking a person's 7-character ID to their page on the
;; free genealogy website Family Search.
(setq org-link-abbrev-alist
      '(("family_search" . "https://www.familysearch.org/tree/person/details/%s")))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Phase 1: editing and exporting files
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package org
  :hook ((org-mode . visual-line-mode)  ; wrap lines at word breaks
         (org-mode . flyspell-mode))    ; spell checking!

  :bind (:map global-map
              ("C-c l s" . org-store-link)          ; Mnemonic: link → store
              ("C-c l i" . org-insert-link-global)) ; Mnemonic: link → insert
  :init
  ;; keep commands like org-id-goto and org-publish available before Org loads.
  (require 'org-loaddefs)
  (setq org-id-link-to-org-use-id 'create-if-interactive-and-no-custom-id)
  :config
  (add-to-list 'org-modules 'org-id) ;; register ID links on first Org use
  (add-to-list 'org-export-backends 'md) ;; loaded when Org exports

  ;; Make org-open-at-point follow file links in the same window
  (setf (cdr (assoc 'file org-link-frame-setup)) 'find-file)
  )

;;;;;;;;;;;;;;;;
;;;; Org mode GTD
;;;;;;;;;;;;;;;;

(use-package org-appear
  :config
  (setq org-appear-autolinks t)
  :hook (org-mode . org-appear-mode))

(defconst my-org-root-directory "~/org")
(defconst my-org-default-file (expand-file-name "index.org" my-org-root-directory))
(defconst my-org-journal-file (expand-file-name "logs/journal.org" my-org-root-directory))
(defconst my-org-publish-directory "~/www")

(use-package org
  :ensure nil
  :config

  ;; Refile configuration
  (setq org-outline-path-complete-in-steps nil)
  (setq org-refile-use-outline-path 'file)

  (setq org-agenda-start-on-weekday 1
        org-agenda-include-diary t
        org-agenda-inhibit-startup t ;; ~50x speedup
        org-agenda-use-tag-inheritance nil ;; 3-4x speedup
        org-clock-in-switch-to-state "Proceeding"
        org-clock-into-drawer t ;; Save clock data and notes in the LOGBOOK drawer
        ;; Removes clocked tasks with 0:00 duration
        org-clock-out-remove-zero-time-clocks t)

  ;; https://jeffbradberry.com/posts/2022/06/orgmode-multiple-files/
  ;; (setq org-agenda-files '("inbox.org" "work.org"))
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

  ;;;; capture templates from emacs-bedrock
  ;; (setq org-capture-templates
  ;;       '(("c" "Default Capture" entry (file "inbox.org")
  ;;          "* TODO %?\n%U\n%i")
  ;;         ;; Capture and keep an org-link to the thing we're currently working with
  ;;         ("r" "Capture with Reference" entry (file "inbox.org")
  ;;          "* TODO %?\n%U\n%i\n%a")
  ;;         ;; Define a section
  ;;         ("w" "Work")
  ;;         ("wm" "Work meeting" entry (file+headline "work.org" "Meetings")
  ;;          "** TODO %?\n%U\n%i\n%a")
  ;;         ("wr" "Work report" entry (file+headline "work.org" "Reports")
  ;;          "** TODO %?\n%U\n%i\n%a")))

  ;; An agenda view lets you see your TODO items filtered and
  ;; formatted in different ways. You can have multiple agenda views;
  ;; please see the org-mode documentation for more information.
  (setq org-agenda-custom-commands
        '(("n" "Agenda and All Todos"
           ((agenda)
            (todo)))
          ("w" "Work" agenda ""
           ((org-agenda-files '("work.org"))))))

  (setq org-reverse-note-order t)

  ;; Instead of just two states (TODO, DONE) we set up a few different states
  ;; that a task can be in. Run
  ;;     M-x describe-variable RET org-todo-keywords RET
  ;; for documentation on how these keywords work.
  ;; (setq org-todo-keywords from emacs-bedrock
  ;;       '((sequence "TODO(t)" "WAITING(w@/!)" "STARTED(s!)" "|" "DONE(d!)" "OBSOLETE(o@)")))
  (setq org-todo-keywords
        '((sequence "TODO(t!)" "Proceeding(p!)" "DONE(d!)")))

  (setq org-todo-keyword-faces
        '(("TODO" . "red")
          ("Proceeding" . (:foreground "#ffd700" :weight bold))
          ("DONE" . "green")))

  (setq org-tag-alist '(("work" . ?w) ("study" . ?s) ("coding" . ?c)))

  ;; Default tags from emacs-bedrock
  ;; (setq org-tag-alist '(
  ;;                       ;; locale
  ;;                       (:startgroup)
  ;;                       ("home" . ?h)
  ;;                       ("work" . ?w)
  ;;                       ("school" . ?s)
  ;;                       (:endgroup)
  ;;                       (:newline)
  ;;                       ;; scale
  ;;                       (:startgroup)
  ;;                       ("one-shot" . ?o)
  ;;                       ("project" . ?j)
  ;;                       ("tiny" . ?t)
  ;;                       (:endgroup)
  ;;                       ;; misc
  ;;                       ("meta")
  ;;                       ("review")
  ;;                       ("reading")))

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
  "Timer for current mode-line blink notification.")
(defvar my-notifier-blink-state nil
  "Blink state toggle marker.")
(defvar my-notifier-blink-elem nil
  "Save the element inserted into global-mode-string for precise deletion.")

(defun my-notifier-blink-start (text &optional blink-interval timeout)
  "Mode-line blink notification.
TEXT: Notification text
BLINK-INTERVAL: Blink interval (default 0.4s)
TIMEOUT: Total duration, automatically clear when timeout (default 3s)"
  (interactive "sBlink text: \nnBlink interval: \nnTimeout seconds: ")
  ;; First clean up previous residues to prevent multiple notifications from stacking
  (my-notifier-blink-stop)

  (setq blink-interval (or blink-interval 0.4)
        timeout (or timeout 3)
        my-notifier-blink-state nil
        my-notifier-blink-elem
        `(:eval (if my-notifier-blink-state
                    (propertize ,text 'face '(:foreground "#ff4444" :weight bold))
                  (propertize ,text 'face '(:foreground "#ffdd00" :weight bold)))))

  ;; Insert at the end of global-mode-string
  (add-to-list 'global-mode-string my-notifier-blink-elem t)

  ;; Blink timer
  (setq my-notifier-blink-timer
        (run-with-timer 0 blink-interval
                        (lambda ()
                          (setq my-notifier-blink-state (not my-notifier-blink-state))
                          (force-mode-line-update t))))

  ;; Timeout timer: automatically turn off when time is up
  (run-with-timer timeout nil #'my-notifier-blink-stop))

(defun my-notifier-blink-stop ()
  "Stop blinking, remove notification element, restore mode-line."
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
  :defer t
  :init
  (setq org-html-htmlize-output-type 'inline-css))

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
        org-export-with-smart-quotes t ;; Make exporting quotes better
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


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; LLM Agents
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(use-package eca
  :ensure t
  :bind (("C-c e" . eca-transient-menu)
         ("C-c E" . eca))
  :custom
  (eca-custom-command '("~/.emacs.d/eca/eca" "server")) ;; Optional if you download eca manually
  (eca-settings-tab-line t))

(use-package ai-code
  :config
  (ai-code-set-backend 'opencode)
  ;; Optional: use a narrower transient menu on smaller frames
  ;; (setq ai-code-menu-layout 'two-columns)
  (global-set-key (kbd "C-c a") #'ai-code-menu))

;; The configurations ends here.
