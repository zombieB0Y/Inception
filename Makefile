NAME		= inception
COMPOSE_FILE	= srcs/docker-compose.yml
DATA_PATH	= /home/zoentifi/data

# Colors for terminal output
GREEN		= \033[1;32m
YELLOW		= \033[1;33m
RED		= \033[1;31m
RESET		= \033[0m

all: prepare up

# Ensure physical host volume directories exist before running compose
prepare:
	@echo "$(YELLOW)Creating volume directories on host...$(RESET)"
	@mkdir -p $(DATA_PATH)/mariadb
	@mkdir -p $(DATA_PATH)/wordpress

# Build images and start containers in detached mode
up: prepare
	@echo "$(GREEN)Starting $(NAME) containers...$(RESET)"
	@docker compose -f $(COMPOSE_FILE) up -d --build

# Stop and remove containers and internal networks
down:
	@echo "$(YELLOW)Stopping $(NAME) containers...$(RESET)"
	@docker compose -f $(COMPOSE_FILE) down

# Start existing stopped containers
start:
	@docker compose -f $(COMPOSE_FILE) start

# Stop running containers without removing them
stop:
	@docker compose -f $(COMPOSE_FILE) stop

# Show running container status
status:
	@docker compose -f $(COMPOSE_FILE) ps

# Display live logs from all containers
logs:
	@docker compose -f $(COMPOSE_FILE) logs -f

# Clean up stopped containers, unused networks, and dangling images
clean: down
	@echo "$(YELLOW)Pruning dangling Docker system resources...$(RESET)"
	@docker system prune -f

# Complete wipe: removes containers, networks, images, volumes, and host data
fclean: down
	@echo "$(RED)Wiping all Docker resources and volume data...$(RESET)"
	@docker system prune -a --force --volumes
	@docker volume rm $$(docker volume ls -q) 2>/dev/null || true
	@sudo rm -rf $(DATA_PATH)/mariadb/*
	@sudo rm -rf $(DATA_PATH)/wordpress/*
	@echo "$(GREEN)Full clean complete.$(RESET)"

# Rebuild everything from scratch
re: fclean all

.PHONY: all prepare up down start stop status logs clean fclean re