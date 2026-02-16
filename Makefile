IMAGE ?= demo-plone:latest
CONTAINER_NAME ?= demo-plone
DATA_VOLUME ?= demo-plone-data
BACKEND_PORT ?= 8080
FRONTEND_PORT ?= 3000
SITE_ID ?= Plone
SITE_TYPE ?= volto
CREATE_SITE ?= 1

.PHONY: help build start run stop rm clean clean-image rebuild

help:
	@echo "Targets:"
	@echo "  make build        Build image ($(IMAGE))"
	@echo "  make start        Start container in foreground via start-demo.sh"
	@echo "  make stop         Stop running container ($(CONTAINER_NAME))"
	@echo "  make rm           Remove container if present ($(CONTAINER_NAME))"
	@echo "  make clean        Stop and remove container"
	@echo "  make clean-image  Remove local image ($(IMAGE))"
	@echo "  make rebuild      Clean container, remove image, rebuild"

build:
	docker build -t $(IMAGE) .

start run:
	IMAGE=$(IMAGE) \
	CONTAINER_NAME=$(CONTAINER_NAME) \
	DATA_VOLUME=$(DATA_VOLUME) \
	BACKEND_PORT=$(BACKEND_PORT) \
	FRONTEND_PORT=$(FRONTEND_PORT) \
	SITE_ID=$(SITE_ID) \
	SITE_TYPE=$(SITE_TYPE) \
	CREATE_SITE=$(CREATE_SITE) \
	./start-demo.sh

stop:
	-@docker stop $(CONTAINER_NAME) >/dev/null 2>&1 || true

rm:
	-@docker rm -f $(CONTAINER_NAME) >/dev/null 2>&1 || true

clean: stop rm

clean-image:
	-@docker image rm -f $(IMAGE) >/dev/null 2>&1 || true

rebuild: clean clean-image build
