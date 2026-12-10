.PHONY: setup up down restart build shell dev \
        logs console migrate test lint bundle npm status

setup:
	docker compose up -d --build
	docker compose exec rails-app bin/setup --skip-server

up:
	docker compose up -d

down:
	docker compose down

restart:
	docker compose restart

build:
	docker compose build

shell:
	docker compose exec rails-app bash

dev:
	docker compose exec rails-app bin/dev

logs:
	docker compose logs -f

console:
	docker compose exec rails-app bin/rails console

migrate:
	docker compose exec rails-app bin/rails db:migrate

test:
	docker compose exec rails-app bin/rails test

lint:
	docker compose exec rails-app bundle exec rubocop

bundle:
	docker compose exec rails-app bundle install

npm:
	docker compose exec rails-app npm install

status:
	docker compose ps
