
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

.PHONY: build run clean
build:
	docker build --tag $(DOCKER_USERNAME)/$(IMAGE_NAME):latest  .

run:
	# docker run --rm -it -p 4000:4000 -v ${PWD}:/app/ --name ubiquitus-haragon $(DOCKER_USERNAME)/$(IMAGE_NAME):latest
	# docker run --rm -it -p 4000:4000 --name ubiquitus-haragon $(DOCKER_USERNAME)/$(IMAGE_NAME):latest
	  docker run --rm -it -p 80:80 -v ${PWD}/_site:/usr/share/nginx/html/ --name ubiquitus-haragon $(DOCKER_USERNAME)/$(IMAGE_NAME):latest

clean:
	docker rmi $(DOCKER_USERNAME)/$(IMAGE_NAME):latest

.SILENT: clean
