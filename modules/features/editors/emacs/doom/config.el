;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Karlo Pušelj"
      user-mail-address "karlo.puselj@gmail.com")

(after! recentf
  ;; File checks can block while mounts or networking disappear during shutdown.
  (remove-hook 'kill-emacs-hook #'recentf-cleanup))

(after! mu4e
  (setq mu4e-change-filenames-when-moving t
        mu4e-update-interval (* 5 60)
        mu4e-get-mail-command "mbsync -a"
        mu4e-maildir "~/.mail")

  (setq mu4e-contexts
        (list
         (make-mu4e-context
          :name "Gmail"
          :match-func (lambda (msg)
                        (when msg
                          (string-match-p "^/gmail" (mu4e-message-field msg :maildir))))
          :vars '((user-mail-address . "karlo.puselj@gmail.com")
                  (user-full-name . "Karlo Pušelj")
                  (mu4e-drafts-folder . "/gmail/[Gmail]/Drafts")
                  (mu4e-sent-folder . "/gmail/[Gmail]/Sent Mail")
                  (mu4e-trash-folder . "/gmail/[Gmail]/Trash")
                  (mu4e-refile-folder . "/gmail/[Gmail]/All Mail")
                  (smtpmail-smtp-server . "smtp.gmail.com")
                  (smtpmail-smtp-service . 587)
                  (smtpmail-stream-type . starttls)
                  (message-send-mail-function . message-send-mail-with-sendmail)
                  (sendmail-program . "msmtp")
                  (message-sendmail-extra-arguments . ("--read-envelope-from" "-a" "gmail"))))
         (make-mu4e-context
          :name "Anarhizam"
          :match-func (lambda (msg)
                        (when msg
                          (string-match-p "^/anarhizam" (mu4e-message-field msg :maildir))))
          :vars '((user-mail-address . "carjin@anarhizam.org")
                  (user-full-name . "Karlo Pušelj")
                  (mu4e-drafts-folder . "/anarhizam/Drafts")
                  (mu4e-sent-folder . "/anarhizam/Sent")
                  (mu4e-trash-folder . "/anarhizam/Trash")
                  (mu4e-refile-folder . "/anarhizam/Archive")
                  (smtpmail-smtp-server . "mail.anarhizam.org")
                  (smtpmail-smtp-service . 587)
                  (smtpmail-stream-type . starttls)
                  (message-send-mail-function . message-send-mail-with-sendmail)
                  (sendmail-program . "msmtp")
                  (message-sendmail-extra-arguments . ("--read-envelope-from" "-a" "anarhizam")))))))

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!
;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'wheatgrass)

;; Terminal tweaks: dimmer highlights + clipboard sync
(unless (display-graphic-p)
  (custom-set-faces!
    '(isearch :background "#005f5f" :foreground "#ffffff")
    ;; '(lazy-highlight :background "#003f3f" :foreground "#cccccc")
    '(isearch-fail :background "#5f0000" :foreground "#ffffff")
    ;; '(completions-highlight :background "#005f5f" :foreground "#ffffff")
    '(completions-first-difference :background "#5f5f00" :foreground "#ffffff")
    '(vertico-current :background "#003f5f" :foreground "#ffffff")
    '(whitespace-trailing :background "#5f0000" :foreground "#ffafaf")
    '(which-key-highlighted-command-face :foreground "#5fafd7")
    '(tty-menu-selected-face :background "#005f5f" :foreground "#ffffff")
    '(trailing-whitespace :background "#5f0000")
    '(pulse-highlight-face :background "#3a3a00")
    '(pulse-highlight-start-face :background "#3a3a00")
    '(popup-scroll-bar-background-face :background "#333333")
    '(popup-isearch-match :background "#005f5f")
    '(org-mode-line-clock-overrun :foreground "#d75f5f")
    ;; orderless match highlights (cycle of dim backgrounds)
    '(orderless-match-face-0 :background "#005f5f")
    '(orderless-match-face-1 :background "#5f005f")
    '(orderless-match-face-2 :background "#005f00")
    '(orderless-match-face-3 :background "#5f5f00")
    ;; magit diff
    '(magit-diff-added :background "#003300")
    '(magit-diff-added-highlight :background "#005500")
    '(magit-diff-base :background "#333300")
    '(magit-diff-base-highlight :background "#555500")
    '(magit-diff-hunk-heading-selection :background "#5f5f00")
    ;; line-numbers
    '(line-number-major-tick :foreground "#afafaf")
    ;; dired
    '(diredfl-deletion :foreground "#d75f5f")
    '(diredfl-deletion-file-name :foreground "#d75f5f")
    '(diredfl-flag-mark :foreground "#d7af00")
    '(diredfl-flag-mark-line :background "#5f5f00")
    ;; custom
    '(custom-state :foreground "#5faf5f")
    '(custom-saved :foreground "#afaf5f")
    '(custom-modified :foreground "#5f5faf")
    '(custom-invalid :foreground "#d75f5f")
    ;; vterm: standard colors
    '(vterm-color-yellow :foreground "#afaf00")
    '(vterm-color-red :foreground "#af0000")
    '(vterm-color-magenta :foreground "#af00af")
    '(vterm-color-green :foreground "#00af00")
    '(vterm-color-cyan :foreground "#00afaf")
    '(vterm-color-blue :foreground "#5f5faf")
    ;; vterm: bright variants
    '(vterm-color-bright-yellow :foreground "#d7d700")
    '(vterm-color-bright-white :foreground "#d0d0d0")
    '(vterm-color-bright-red :foreground "#d70000")
    '(vterm-color-bright-magenta :foreground "#d700d7")
    '(vterm-color-bright-green :foreground "#00d700")
    '(vterm-color-bright-cyan :foreground "#00d7d7")
    '(vterm-color-bright-blue :foreground "#5f5fd7")
    '(vterm-color-bright-black :foreground "#5f5f5f"))

  ;; Clipboard sync via wl-clipboard (Wayland)
  (setq select-enable-clipboard t
        interprogram-cut-function
        (lambda (text)
          (let ((coding-system-for-write 'utf-8-unix))
            (call-process-region text nil "wl-copy" nil nil nil "--type" "text/plain")))
        interprogram-paste-function
        (lambda ()
          (shell-command-to-string "wl-paste -n"))))

;; Explicit sizes prevent GUI frames from inheriting a terminal's tiny font height.
;; Float sizes are points; integer sizes are pixels.
(setq doom-font (font-spec :family "Iosevka" :size 13.0)
      doom-variable-pitch-font (font-spec :family "Iosevka" :size 13.0)
      doom-serif-font (font-spec :family "Iosevka" :size 13.0))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;; (add-hook! 'hook function)
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
(setq shell-file-name (executable-find
                       "bash"))

(setq-default vterm-shell
              "/run/current-system/sw/bin/nu") (setq-default)
explicit-shell-file-name "/run/current-system/sw/bin/nu"

;; Show documentation in a popup
(corfu-popupinfo-mode)

(add-hook!
 'nix-mode-hook
 (add-hook 'before-save-hook
           'nix-format-before-save))

(require 'f)
(after! gptel
  (setq gptel-model 'deepseek-flash

        gptel-backend (gptel-make-deepseek "DeepSeek"
                        :stream t
                        :key (f-read-text "~/Nextcloud/deepseek.key")
                        :stream t))

  (gptel-make-ollama "Ollama"
    :host "centaur:11434"
    :stream t
    :models '(qwen3-coder-next))

  (gptel-make-openai "Qwen4 35B-A3B"
    :host "127.0.0.1:8081"
    :protocol "http"
    :key nil
    :stream t
    :models '((qwen4-35b-a3b
               :capabilities (tool-use media)
               :mime-types ("image/jpeg" "image/png")
               :context-window 262.144))))

(use-package! gptel-agent
  :after gptel
  :demand t
  :config
  (require 'gptel-agent-tools-introspection)
  (define-advice gptel-agent-update (:after (&rest _) add-all-tools)
    (when-let* ((preset (gptel-get-preset 'gptel-agent)))
      (apply #'gptel-make-preset 'gptel-agent
             (plist-put (copy-sequence preset) :tools
                        '(:append ("gptel-agent" "introspection"))))))
  (gptel-agent-update)
  (gptel--apply-preset (gptel-get-preset 'gptel-agent) #'set-default)
  (setq-default gptel-use-tools t))

(defun +gptel/chat-with-region ()
  "Ask about the selected code in a new gptel chat."
  (interactive)
  (unless (use-region-p)
    (user-error "Select code to chat about first"))
  (let* ((code (buffer-substring-no-properties (region-beginning) (region-end)))
         (source-mode major-mode)
         (directory default-directory)
         (name (format "*gptel: %s*" (buffer-name)))
         (prompt (read-string "Ask about selected code: ")))
    (when (string-blank-p prompt)
      (user-error "Enter a prompt for the chat"))
    (require 'gptel)
    (let ((chat (gptel (generate-new-buffer-name name)))
          (language (gptel--strip-mode-suffix source-mode))
          ;; Doom uses this variable to decide whether to apply its popup rule.
          (gptel-display-buffer-action '(display-buffer-in-side-window
                                         (side . right)
                                         (window-width . 0.45))))
      (pop-to-buffer chat gptel-display-buffer-action)
      (setq-local default-directory directory)
      (goto-char (point-max))
      (insert prompt "\n\n")
      (if (derived-mode-p 'org-mode)
          (insert "#+begin_src " (if (string-empty-p language) "text" language) "\n"
                  (org-escape-code-in-string code) "\n#+end_src")
        (insert "```" language "\n" code "\n```"))
      (gptel-send))))

(when-let* ((llm-map (keymap-lookup doom-leader-map "o l"))
            ((keymapp llm-map)))
  (keymap-set doom-leader-map "l" (cons "llm" llm-map))
  (keymap-unset doom-leader-map "o l" t))

(map! :leader
      :desc "Chat about selected code" "l c" #'+gptel/chat-with-region)

(setq read-process-output-max (* 1024 1024)) ;; 1mb
(setq gc-cons-threshold (* 100 1024 1024))

;; Open .typ files in typst-ts-mode and start Eglot automatically.
(use-package! typst-ts-mode
  :mode "\\.typ\\'"
  :hook (typst-ts-mode . eglot-ensure))

(after! eglot
  (add-to-list 'eglot-server-programs
               '((elixir-mode elixir-ts-mode heex-mode phoenix-heex-mode) . ("expert" "--stdio")))

  (add-to-list 'eglot-server-programs
               '((sql-mode sql-ts-mode) . ("sqls")))

  ;; Prefer typst-ts-mode's downloaded Tinymist, then fall back to PATH.
  (after! typst-ts-mode
    (add-to-list
     'eglot-server-programs
     `((typst-ts-mode) .
       ,(eglot-alternatives
         `(,typst-ts-lsp-download-path
           "tinymist")))))

  ;; Disable expensive features that might cause freezes in large templates
  ;; (add-to-list 'eglot-ignored-server-capabilities :documentHighlightProvider)
  ;; (add-to-list 'eglot-ignored-server-capabilities :inlayHintProvider)
  ;; (add-to-list 'eglot-ignored-server-capabilities :semanticTokensProvider)

  ;; (setq eglot-events-buffer-size 0)
  (setq eglot-sync-timeout 10))

(add-hook 'sql-mode-hook #'eglot-ensure)
(when (fboundp 'sql-ts-mode)
  (add-hook 'sql-ts-mode-hook #'eglot-ensure))

;; Run an sqls executeCommand and show its text result in a buffer.
;; eglot's code-action path drops the command result; these surface it.
(defun +sqls/run-command (command &optional arguments)
  "Send sqls COMMAND (with ARGUMENTS) via workspace/executeCommand and pop result."
  (let* ((server (eglot-current-server))
         (res (eglot--request
               server :workspace/executeCommand
               `(:command ,command :arguments ,(or arguments []))
               :timeout nil)))
    (with-current-buffer (get-buffer-create "*sqls*")
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (if (stringp res) res (format "%S" res)))
        (goto-char (point-min))
        (special-mode)))
    (display-buffer "*sqls*")
    res))

(defun +sqls/execute-region (beg end)
  "Execute only the selected SQL region via sqls.
The Execute Query code action always runs the whole file because sqls drops
the selection range; this sends executeQuery with an explicit :range."
  (interactive "r")
  (let* ((server (eglot-current-server))
         (uri (eglot-path-to-uri (buffer-file-name)))
         (res (eglot--request
               server :workspace/executeCommand
               (list :command "executeQuery"
                     :arguments (vector uri)
                     :range (list :start (eglot--pos-to-lsp-position beg)
                                  :end (eglot--pos-to-lsp-position end)))
               :timeout nil)))
    (with-current-buffer (get-buffer-create "*sqls*")
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (if (stringp res) res (format "%S" res)))
        (goto-char (point-min))
        (special-mode)))
    (display-buffer "*sqls*")
    res))

(defun +sqls/show-databases ()   (interactive) (+sqls/run-command "showDatabases"))
(defun +sqls/show-connections () (interactive) (+sqls/run-command "showConnections"))
(defun +sqls/show-schemas ()     (interactive) (+sqls/run-command "showSchemas"))
(defun +sqls/show-tables ()      (interactive) (+sqls/run-command "showTables"))
(defun +sqls/switch-database (db) (interactive "sDatabase: ")
       (+sqls/run-command "switchDatabase" (vector db)))
(defun +sqls/switch-connection (n) (interactive "nConnection index: ")
       (+sqls/run-command "switchConnections" (vector (number-to-string n))))

(map! :after sql
      :localleader
      :map (sql-mode-map sql-ts-mode-map)
      :desc "Execute region"   "e" #'+sqls/execute-region
      :desc "Show databases"   "d" #'+sqls/show-databases
      :desc "Show connections" "c" #'+sqls/show-connections
      :desc "Show schemas"     "s" #'+sqls/show-schemas
      :desc "Show tables"      "t" #'+sqls/show-tables
      :desc "Switch database"   "D" #'+sqls/switch-database
      :desc "Switch connection" "C" #'+sqls/switch-connection)

;; Tinymist exports a PDF on save; sqls reads its connections from this plist.
;; The sqls settings are the Eglot equivalent of lsp-sqls-connections.
;; sqls reads the "sqls.connections" workspace config; switch active
;; connection with M-x +sqls/switch-connection (index, 1-based).
(setq-default eglot-workspace-configuration
              '(:tinymist (:exportPdf "onSave")
                :nil (:nix (:flake (:autoArchive t)))
                :sqls
                (:connections
                 [(:driver "postgresql"
                   :dataSourceName "host=/run/postgresql user=postgres dbname=postgres sslmode=disable")
                  (:driver "mysql"
                   :dataSourceName "root:root@tcp(127.0.0.1:3306)/world")])))
;; (setq eglot-send-changes-idle-time 1.0)


(after! consult
  ;; Automatically preview files with a 0.2-second delay while scrolling
  (setq consult-preview-key '(:debounce 0.2 any)))

(use-package! mcp
  :after gptel
  :init
  (setq mcp-hub-servers
        '(("nixos" . (:command "nix" :args ("run" "github:utensils/mcp-nixos" "--")))
          ("filesystem" . (:command "nix" :args ("run" "github:natsukium/mcp-servers-nix#mcp-server-filesystem" "--" "~/.config" "~/nixos"  "~/projects")))
          ("shell" . (:command "npx" :args ("-y" "mcp-shell")))
          ("emacs" . (:command "npx" :args ("-y" "@keegancsmith/emacs-mcp-server")))))
  ;; ("web" . (:command "npx" :args ("-y" "@modelcontextprotocol/server-brave-search")))))
  :config
  (require 'mcp-hub)
  (require 'gptel-integrations)

  ;; Start all defined servers automatically
  (mcp-hub-start-all-server)

  ;; Automatically connect gptel to the MCP servers
  (gptel-mcp-connect))

(use-package! nushell-mode)

(after! ess
  (setq ess-ask-for-ess-directory nil
        ess-local-process-name "R"))

(use-package! dired-preview
  :hook (dired-mode . dired-preview-mode)
  :config
  (setq dired-preview-delay 0.1)
  ;; keep previews from freezing emacs on massive files
  (setq dired-preview-max-size (expt 2 20)))

(after! dired
  (defadvice! carjin-dired-prune-empty-buffer-entries (&rest _)
    "Drop entries with no buffer before Dired looks up directory buffers."
    :before '(dired-buffers-for-dir
              dired-buffers-for-dir-or-subdir
              dired-find-buffer-nocreate)
    ;; `buffer-name' treats nil as the current buffer, so Dired keeps the entry.
    (setq dired-buffers (rassq-delete-all nil dired-buffers)))
  (map! :map dired-mode-map
        :n "J" #'dired-preview-page-down
        :n "K" #'dired-preview-page-up))

(setq evil-esc-delay 0)

(after! projectile
  (setq projectile-switch-project-action #'magit-status))

(use-package! org-fragtog
  :after org
  :hook (org-mode . org-fragtog-mode)
  :config
  (setq org-preview-latex-default-process 'dvisvgm)
  ;; Make LaTeX fragments a bit larger
  (setq org-format-latex-options (plist-put org-format-latex-options :scale 1.0)))

(use-package! citar
  :after org
  :custom
  (org-cite-insert-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-activate-processor 'citar))

(setq ess-R-font-lock-keywords
      '((ess-R-fl-keyword:modifiers . t)
        (ess-R-fl-keyword:fun-defs . t)
        (ess-R-fl-keyword:keywords . t)
        (ess-R-fl-keyword:assign-ops . t)
        (ess-R-fl-keyword:constants . t)
        (ess-R-fl-keyword:fun-calls . t)
        (ess-R-fl-keyword:numbers . t)
        (ess-R-fl-keyword:operators . t)
        (ess-R-fl-keyword:delimiters . t)
        (ess-R-fl-keyword:= . t)
        (ess-R-fl-keyword:F&T . t)))

(map! :n "j" #'evil-next-visual-line
      :n "k" #'evil-previous-visual-line)

;; (use-package! ai-code
;;   :config
;;   (ai-code-set-backend 'gemini)
;;   (setq ai-code-mcp-agent-enabled-backends '(claude-code codex github-copilot-cli gemini))
;;   (setq ai-code-mcp-debug-tools-enabled t)
;;   (setq ai-code-mcp-debug-tools-enable-eval-elisp t)
;;   (map! :leader
;;         :desc "AI Code Interface" "c a" #'ai-code-menu)
;;   (map! "C-c a" #'ai-code-menu))


;; Stop Doom and clojure-ts-mode from trying to download and compile tree-sitter
;; grammars, since we provide them via Nix and the target directory is read-only.
(setq treesit-auto-install-grammar nil)

(after! haskell-ts-mode
  ;; haskell-ts-mode 1.3.5 uses the old spelling; Nix's 0.24.1 grammar corrected it.
  (dolist (setting haskell-ts-font-lock)
    (when (eq (treesit-font-lock-setting-feature setting) 'constructors)
      (setcar setting
              (treesit-query-compile
               'haskell
               (cl-subst 'type_synonym 'type_synomym
                         (treesit-query-source
                          (treesit-font-lock-setting-query setting))))))))

(use-package! claude-code-ide
  :bind ("C-c C-'" . claude-code-ide-menu) ; Set your favorite keybinding
  :config
  (claude-code-ide-emacs-tools-setup)) ; Optionally enable Emacs MCP tools

(setq-default tab-width 2
              standard-indent 2
              indent-tabs-mode nil)

(after! cider
  (setq cider-enable-nrepl-jvmti-agent t))

(use-package! julia-workbench
  ;; ESS also claims Julia files when :lang julia is disabled.  Register its
  ;; case-insensitive extension here, after module config, to retain priority.
  :mode ("\\.[jJ][lL]\\'" . julia-workbench-mode)
  :interpreter ("julia" . julia-workbench-mode)
  :config
  (require 'julia-workbench-repl)
  (when (modulep! :editor evil)
    (evil-set-initial-state 'julia-workbench-plot-mode 'normal)
    ;; Images need viewport scrolling rather than buffer-line motions.
    (evil-define-key 'normal julia-workbench-plot-mode-map
      "h" #'image-backward-hscroll
      "j" #'image-next-line
      "k" #'image-previous-line
      "l" #'image-forward-hscroll
      (kbd "C-d") #'julia-workbench-plot-scroll-down
      (kbd "C-u") #'julia-workbench-plot-scroll-up
      (kbd "C-f") #'image-scroll-up
      (kbd "C-b") #'image-scroll-down
      "n" #'julia-workbench-plot-next
      "p" #'julia-workbench-plot-previous
      "+" #'image-increase-size
      "=" #'image-increase-size
      "-" #'image-decrease-size
      "f" #'julia-workbench-plot-fit
      "s" #'julia-workbench-plot-save
      "q" #'quit-window)
    ;; Keep pane controls ahead of extensions such as evil-snipe.
    (evil-make-intercept-map julia-workbench-plot-mode-map 'normal t))

  (defun +julia-workbench-open-repl ()
    "Open the project REPL and return its buffer for Doom's eval commands."
    (interactive)
    (julia-workbench-repl)
    (current-buffer))

  (defun +julia-workbench-lookup-h ()
    "Keep persistent Julia documentation first after Eglot connects."
    (when (derived-mode-p 'julia-workbench-mode)
      ;; `add-hook' leaves an existing entry in place, so move it explicitly.
      (remove-hook '+lookup-documentation-functions
                   #'julia-workbench-documentation-at-point t)
      (add-hook '+lookup-documentation-functions
                #'julia-workbench-documentation-at-point nil t)))

  (when (modulep! :tools lookup)
    (set-lookup-handlers! 'julia-workbench-mode
      :documentation '(julia-workbench-documentation-at-point :async t))
    ;; Eglot adds its own minor-mode handler after the major-mode hook.
    (add-hook 'eglot-managed-mode-hook #'+julia-workbench-lookup-h t))

  (when (modulep! :tools eval)
    (set-repl-handler! 'julia-workbench-mode #'+julia-workbench-open-repl
      :persist t
      :send-region #'julia-workbench-send-region
      :send-buffer #'julia-workbench-send-buffer)
    (set-eval-handler! 'julia-workbench-mode #'julia-workbench-send-region))

  (set-popup-rule! "^\\*Julia \\(?:Runtime \\)?Documentation\\*$"
    :size 0.35 :select t :quit t :ttl nil)
  (set-popup-rule! "^\\*Julia REPL "
    :size 0.35 :select t :quit nil :ttl nil)
  (set-popup-rule! "^\\*Julia Plots "
    :side 'right :size 0.45 :select nil :quit t :ttl nil)

  (map! :localleader
        :map julia-workbench-mode-map
        :desc "Start REPL / flip to REPL" "'" #'julia-workbench-repl
        :desc "Activate project"          "p" #'julia-workbench-repl-activate-project
        :desc "Doc lookup at point"        "d" #'julia-workbench-documentation-at-point
        :desc "Named documentation"        "D" #'julia-workbench-documentation
        :desc "Search documentation"       "s" #'julia-workbench-documentation-search
        :desc "Select documentation scope" "P" #'julia-workbench-documentation-select-packages
        :desc "Copy last eval result"      "y" #'julia-workbench-copy-last-eval-result
        :desc "Show plot history"          "v" #'julia-workbench-show-plots
        :desc "Send line"                  "l" #'julia-workbench-send-line
        :desc "Send region"                "r" #'julia-workbench-send-region
        :desc "Send DWIM"                  "e" #'julia-workbench-send-dwim
        :desc "Send top-level block"       "b" #'julia-workbench-send-top-level-form
        :desc "Send top-level block"       "x" #'julia-workbench-send-top-level-form
        :desc "Send buffer file"           "f" #'julia-workbench-send-buffer-file
        :desc "Send buffer"                "F" #'julia-workbench-send-buffer
        :desc "Runtime completion"         "u" #'julia-workbench-repl-complete
        :desc "Runtime documentation"      "R" #'julia-workbench-repl-documentation
        :desc "Connect language server"    "c" #'julia-workbench-connect
        :desc "Reconnect language server"  "C" #'julia-workbench-reconnect
        :desc "Shutdown language server"   "k" #'julia-workbench-shutdown
        :desc "Julia doctor"               "h" #'julia-workbench-doctor)
  (map! :localleader
        :map julia-workbench-repl-mode-map
        :desc "Back to source"  "'" #'julia-workbench-repl
        :desc "Interrupt"       "i" #'julia-workbench-repl-interrupt
        :desc "Restart"         "r" #'julia-workbench-repl-restart
        :desc "Activate project" "p" #'julia-workbench-repl-activate-project
        :desc "Documentation"   "d" #'julia-workbench-repl-documentation
        :desc "Show plot history" "v" #'julia-workbench-show-plots
        :desc "Copy last result" "y" #'julia-workbench-copy-last-eval-result))


(+global-word-wrap-mode +1)

(use-package evil-ghostel
  :after (ghostel evil)
  :hook (ghostel-mode . evil-ghostel-mode))
