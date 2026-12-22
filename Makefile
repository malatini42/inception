COMPOSE_FILE := ./srcs/docker-compose.yml
PROJECT_DIR ?= $(CURDIR)/srcs
DOCKER_COMPOSE ?= docker compose -f $(COMPOSE_FILE) --project-directory "$(PROJECT_DIR)" --env-file "$(PROJECT_DIR)/.env"

.PHONY: all build up down pause unpause ps re clean fclean config setup test integration

all: up

setup:
	sh srcs/setup.sh

build: setup
	$(DOCKER_COMPOSE) build

up: setup
	$(DOCKER_COMPOSE) up -d --build --wait --wait-timeout 120

down:
	$(DOCKER_COMPOSE) down

pause:
	$(DOCKER_COMPOSE) pause

unpause:
	$(DOCKER_COMPOSE) unpause

ps:
	$(DOCKER_COMPOSE) ps -a

config: setup
	$(DOCKER_COMPOSE) config --quiet

# Stops containers and removes the network; named data volumes are preserved.
clean: down

# Compatibility alias for clean; does not prune Docker resources globally.
fclean: clean

re: down
	$(MAKE) up

test:
	sh tests/check.sh

integration:
	sh tests/integration.sh
