.DEFAULT_GOAL := up

COMPOSE := docker compose
EXEC := $(COMPOSE) exec rails-app
RAILS := $(EXEC) bin/rails
OVERMIND := $(EXEC) overmind

.PHONY: setup up u down d restart r build b \
        shell sh dev s logs l console c migrate m \
        test t lint bundle npm status st debug dbg \
        vite v stop web-restart vite-restart processes

# Docker management

setup:
	$(COMPOSE) up -d --build
	$(EXEC) bin/setup --skip-server

up u:
	$(COMPOSE) up -d

down d:
	$(COMPOSE) down

restart r:
	$(COMPOSE) restart

build b:
	$(COMPOSE) build

shell sh:
	$(EXEC) bash

logs l:
	$(COMPOSE) logs -f

status st:
	$(COMPOSE) ps

# Rails development

console c:
	$(RAILS) console

migrate m:
	$(RAILS) db:migrate

test t:
	$(COMPOSE) exec -e RAILS_ENV=test rails-app bin/rails test

lint:
	$(EXEC) bundle exec rubocop

bundle:
	$(EXEC) bundle install

npm:
	$(EXEC) npm install

# Overmind process management

dev s:
	$(EXEC) bin/dev

debug dbg:
	$(OVERMIND) connect web

vite v:
	$(OVERMIND) connect vite

stop:
	$(OVERMIND) quit

web-restart:
	$(OVERMIND) restart web

vite-restart:
	$(OVERMIND) restart vite

processes:
	$(OVERMIND) status
