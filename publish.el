;;; publish.el --- Build the blog with org-publish -*- lexical-binding: t; -*-

;;; Commentary:
;; Configuration for publishing this blog with Org's publishing system
;; (`ox-publish').
;;
;; From a shell:
;;   emacs -Q --batch -l publish.el --eval '(org-publish "blog" t)'
;; or simply:
;;   make publish
;;
;; From inside Emacs (with your own configuration loaded):
;;   M-x load-file RET /home/claudius/blog/publish.el RET
;;   M-x org-publish RET blog RET
;;
;; Layout:
;;   posts/   Org files to publish; index.org is the auto-generated sitemap
;;   static/  Files copied verbatim (CSS, images, ...)
;;   public/  Generated site; do not edit by hand

;;; Code:

(require 'ox-publish)
(require 'ox-html)

;; Source blocks are fontified only if htmlize is available.  Make it
;; visible even under `emacs -Q' when it is installed in the user's ELPA
;; directory, and otherwise fall back silently to plain text instead of
;; warning about every source block.
(unless (locate-library "htmlize")
  (let ((elpa (expand-file-name "~/.emacs.d/elpa")))
    (when (file-directory-p elpa)
      (dolist (dir (directory-files elpa t "\\`htmlize"))
        (add-to-list 'load-path dir)))))
(unless (locate-library "htmlize")
  (setq org-html-htmlize-output-type nil))

;;;; Site settings

(defvar blog-title "My articles"
  "Title shown in the site header.")

(defvar blog-author "Phi-Long Phan"
  "Author name written to each page's metadata.")

(defvar blog-root
  (file-name-as-directory
   (file-name-directory
    (or load-file-name buffer-file-name default-directory)))
  "Root directory of the blog sources.")

(defvar blog-html-head
  "<link rel=\"stylesheet\" href=\"/style.css\" type=\"text/css\">\n"
  "Extra tags inserted into the HTML <head> of every page.")

;;;; Page chrome

(defun blog-preamble (_info)
  "Return the site header inserted before every page's content."
  (concat
   "<header class=\"site-header\">\n"
   (format "  <a class=\"site-title\" href=\"/\">%s</a>\n" blog-title)
   "  <nav class=\"site-nav\"><a href=\"/\">Posts</a></nav>\n"
   "</header>\n"))

(defun blog-postamble (info)
  "Return the footer inserted after every page's content.
INFO is the export communication plist."
  (let* ((timestamp-format (plist-get info :html-metadata-timestamp-format))
         (date (org-export-data (org-export-get-date info timestamp-format)
                                info)))
    (concat
     "<footer class=\"site-footer\">\n"
     (when (org-string-nw-p date)
       (format "  <p class=\"date\">%s</p>\n" date))
     "  <p class=\"colophon\">Made with GNU Emacs and Org mode.</p>\n"
     "</footer>")))

;;;; Sitemap (the home page listing all posts)

(defun blog-sitemap-entry (entry style project)
  "Format sitemap ENTRY for PROJECT as a title plus publication date."
  (pcase style
    ('tree (file-name-nondirectory (directory-file-name entry)))
    (_
     (let ((title (org-publish-find-title entry project))
           (date (org-publish-find-date entry project)))
       (format "[[file:%s][%s]]%s"
               entry
               title
               (if date
                   (format " — %s" (format-time-string "%Y-%m-%d" date))
                 ""))))))

;;;; Publishing projects

;; Republish everything on each run.  The blog is small, and together with
;; `make publish' wiping public/ first this keeps the output in sync with
;; posts/ even when a post is renamed or deleted.
(setq org-publish-use-timestamps-flag nil)

(setq org-publish-project-alist
      `(("posts"
         :base-directory ,(expand-file-name "posts/" blog-root)
         :base-extension "org"
         :publishing-directory ,(expand-file-name "public/" blog-root)
         :recursive t
         :publishing-function org-html-publish-to-html
         :author ,blog-author
         :section-numbers nil
         ;; HTML5 with semantic elements (<header>, <main>, <footer>, ...).
         :html-doctype "html5"
         :html-html5-fancy t
         ;; No default Org styles/scripts; we ship our own stylesheet.
         :html-head-include-default-style nil
         :html-head-include-scripts nil
         :html-head ,blog-html-head
         :html-preamble blog-preamble
         :html-postamble blog-postamble
         :html-validation-link nil
         :html-metadata-timestamp-format "%Y-%m-%d"
         :time-stamp-file nil
         ;; Home page: generated index.org listing posts, newest first.
         :auto-sitemap t
         :sitemap-filename "index.org"
         :sitemap-title "Posts"
         :sitemap-style list
         :sitemap-sort-files anti-chronologically
         :sitemap-format-entry blog-sitemap-entry)
        ("static"
         :base-directory ,(expand-file-name "static/" blog-root)
         :base-extension "css\\|js\\|png\\|jpe?g\\|gif\\|svg\\|ico\\|webp\\|woff2?\\|ttf\\|otf\\|pdf\\|txt"
         :publishing-directory ,(expand-file-name "public/" blog-root)
         :recursive t
         :publishing-function org-publish-attachment)
        ("blog" :components ("posts" "static"))))

(provide 'publish)
;;; publish.el ends here
