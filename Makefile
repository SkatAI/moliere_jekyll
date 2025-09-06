
DOCKER_USERNAME ?= alexis
IMAGE_NAME = moliere_jekyll

define find.functions
	@fgrep -h "##" $(MAKEFILE_LIST) | fgrep -v fgrep | sed -e 's/\\$$//' | sed -e 's/##//'
endef

help:
	@echo 'The following commands can be used.'
	@echo ''
	$(call find.functions)
.PHONY: help

.PHONY: jekyll_build_prod
jekyll_build_prod:
	JEKYLL_ENV=production bundle exec jekyll build

.PHONY: jekyll_clean_serve
jekyll_clean_serve: ## rebuilds the site from scratch and serves with canonical localhost
	bundle exec jekyll clean
	rm -rf _site .jekyll-cache
	bundle exec jekyll serve --trace

.PHONY: jekyll_build_watch
jekyll_build_watch: ## builds the site for production and watches for changes
	JEKYLL_ENV=production bundle exec jekyll build --watch

.PHONY: serve_local
jekyll_serve_local: ## serves the site, canonical production + incremental + livereload
	JEKYLL_ENV=production bundle exec jekyll serve --livereload --incremental --port 4000
	@echo 'go to:   http://0.0.0.0:4000'


.PHONY: build
build:
	docker build --tag $(DOCKER_USERNAME)/$(IMAGE_NAME):latest  .

.PHONY: run
run:
	@echo 'go to:   http://0.0.0.0'
	docker run --rm -it -p 80:80 -v ${PWD}/_site:/usr/share/nginx/html/ --name ubiquitus-haragon $(DOCKER_USERNAME)/$(IMAGE_NAME):latest

.PHONY: clean
clean:
	docker rmi $(DOCKER_USERNAME)/$(IMAGE_NAME):latest

.PHONY: lint
lint: ## Lint HTML files for errors and best practices
	npm run lint

.PHONY: pretty
pretty: ## Format HTML, CSS, JS, and config files with Prettier
	npm run format:html

.SILENT: clean
