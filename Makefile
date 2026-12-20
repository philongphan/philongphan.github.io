EMACS ?= emacs

.PHONY: publish clean serve

publish:
	rm -rf public posts/index.org
	$(EMACS) -Q --batch -l publish.el --eval '(org-publish "blog" t)'

clean:
	rm -rf public posts/index.org

serve: publish
	python3 -m http.server --directory public 8000
