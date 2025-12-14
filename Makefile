.PHONY: add run dev build clean logs console repl

run: dev

dev:
	@echo "🚀 Running Lapis server..."
	lapis server --config-module config development --trace

migration:
	lapis --config-module config generate migration --migrations-module app.db.migrations

migrate:
ifndef ENV
	@echo "Usage: make migrate ENV=<environment>"
	@exit 1
endif
	lapis --environment $(ENV) --config-module config migrate --migrations-module app.db.migrations

repl:
	@echo "🚀 Starting Lapis REPL..."
	@LAPIS_ENVIRONMENT=development \
	lua

build-image:
	docker build -t valdai3ndfl -f ../../dockerfiles/Dockerfile ../../

gendoc:
	jsight doc html api.jsight > static/api.html
