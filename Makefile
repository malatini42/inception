COMPOSE_FILE := ./srcs/docker-compose.yml
PROJECT_DIR ?= $(CURDIR)/srcs
DOCKER_COMPOSE ?= docker compose -f $(COMPOSE_FILE) --project-directory $(PROJECT_DIR)

.PHONY: all build up down pause unpause ps re clean fclean config

all: up

build:
	$(DOCKER_COMPOSE) build

up:
	$(DOCKER_COMPOSE) up -d

down:
	$(DOCKER_COMPOSE) down

pause:
	$(DOCKER_COMPOSE) pause

unpause:
	$(DOCKER_COMPOSE) unpause

ps:
	$(DOCKER_COMPOSE) ps -a

config:
	$(DOCKER_COMPOSE) config

# Stops containers and removes the network; named data volumes are preserved.
clean: down

# Compatibility alias for clean; does not prune Docker resources globally.
fclean: clean

re: down up
