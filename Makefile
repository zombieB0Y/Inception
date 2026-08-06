NAME		= inception
COMPOSE_FILE	= srcs/docker-compose.yml
DATA_PATH	= $(HOME)/data

GREEN		= \033[1;32m
YELLOW		= \033[1;33m
RED			= \033[1;31m
RESET		= \033[0m

all: prepare up

prepare:
	@echo "$(YELLOW)Creating volume directories on host...$(RESET)"
	@mkdir -p $(DATA_PATH)/mariadb
	@mkdir -p $(DATA_PATH)/wordpress

up: prepare
	@echo "$(GREEN)Starting $(NAME) containers...$(RESET)"
	@docker compose -f $(COMPOSE_FILE) up -d --build

down:
	@echo "$(YELLOW)Stopping $(NAME) containers...$(RESET)"
	@docker compose -f $(COMPOSE_FILE) down --remove-orphans

start:
	@docker compose -f $(COMPOSE_FILE) start

stop:
	@docker compose -f $(COMPOSE_FILE) stop

status:
	@docker compose -f $(COMPOSE_FILE) ps

logs:
	@docker compose -f $(COMPOSE_FILE) logs -f

clean: down
	@echo "$(YELLOW)Removing $(NAME) images, volumes, and networks...$(RESET)"
	@docker compose -f $(COMPOSE_FILE) down --rmi all --volumes --remove-orphans

fclean: clean
	@echo "$(RED)Wiping host volume data...$(RESET)"
	@sudo rm -rf $(DATA_PATH)/mariadb
	@sudo rm -rf $(DATA_PATH)/wordpress
	@echo "$(GREEN)Full clean complete.$(RESET)"

re: fclean all

.PHONY: all prepare up down start stop status logs clean fclean re