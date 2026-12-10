;;; site-schemes-test.el --- tests for site-schemes -*- lexical-binding: t; -*-

;; Run with:
;;   emacs -Q --batch -L denden -L theme -L site -l ert \
;;     -l denden/denden.el -l theme/theme.el -l site/site-schemes-base16.el \
;;     -l site/site.el -l site/test/site-schemes-test.el -f ert-run-tests-batch-and-exit

;;; Code:

(require 'ert)
(require 'site)

(ert-deftest site-test-scheme-css-emits-dark-and-light-blocks ()
  "Readable variants emit blocks in the tokens layer; an unreadable one does not.
One Dark's body text is under 7:1.  A scheme of colour lists with the
empty name is the palette with no scheme, so its selectors weigh nothing."
  (let* ((colors (site--scheme-colors (car site-color-schemes) :dark))
         (schemes (list (list :name "gruvbox" :dark "gruvbox-dark-hard" :light "gruvbox-light-medium")
                        (list :name "one-dark" :dark "onedark")
                        (list :name "" :dark colors)))
         (css (site-scheme-css schemes)))
    (should (string-prefix-p "@layer tokens {" css))
    (should (string-match-p "\\[data-scheme=\"gruvbox\"\\]{[^}]*--base00:#1d2021;" css))
    (should (string-match-p "\\[data-scheme=\"gruvbox\"\\]\\[data-theme=\"light\"\\]{" css))
    (should-not (string-match-p "\"one-dark\"" css))
    (should (string-search (format ":where(:root){--base00:%s;" (car colors)) css))))

(ert-deftest site-test-contrast-ratio-matches-wcag ()
  "Black on white is 21:1, and a colour against itself is 1:1."
  (should (< (abs (- (site-contrast-ratio "#000000" "#ffffff") 21)) 0.01))
  (should (= (site-contrast-ratio "#777777" "#777777") 1)))

(ert-deftest site-test-light-scheme-names-read-colour-lists ()
  "Modus and Haki have light colours in Elisp, so both count as light schemes."
  (let ((names (site-light-scheme-names site-color-schemes)))
    (should (member "" names))
    (should (member "haki" names))
    (should-not (member "dracula" names))))

(ert-deftest site-test-schemes-json-is-valid-json-with-expected-shape ()
  "Families come first, keys are unique, every entry is readable with 16 colours."
  (let* ((parsed (append (json-parse-string (site-schemes-json)) nil))
         (keys (mapcar (lambda (scheme) (gethash "key" scheme)) parsed))
         (other (seq-find (lambda (s) (not (gethash "family" s))) parsed)))
    (should (gethash "family" (car parsed)))
    (should (equal keys (seq-uniq keys)))
    (should-not (member "tokyo-night-light" keys))
    (should (stringp (gethash "name" other)))
    (should (cl-every (lambda (scheme) (site-scheme-readable-p (append (gethash "colors" scheme) nil)))
                      parsed))))

(provide 'site-schemes-test)
;;; site-schemes-test.el ends here
