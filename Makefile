# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: boschwie <boschwie@student.42nice.fr>      +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/09/03 12:02:14 by boschwie          #+#    #+#              #
#    Updated: 2026/09/25 14:11:17 by boschwie         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

SHELL := /bin/bash

all : up

populate:
	@./init.sh --force

secrets:
	@./init.sh

up : secrets
	@mkdir -p /home/boschwie/data/mariadb
	@mkdir -p /home/boschwie/data/wordpress
	@docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build

stop :
	@docker compose -f srcs/docker-compose.yml stop

down :
	@docker compose -f srcs/docker-compose.yml down

logs:
	@docker compose -f srcs/docker-compose.yml logs

fclean : stop down
	@sudo rm -rf /home/boschwie/data/
	@sudo rm -rf secrets/
	@docker system prune -af

re : fclean all
