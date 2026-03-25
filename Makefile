include .env
export

export PROJECT_ROOT=$(shell pwd)

env-up:
	docker compose up -d todoapp-postgres

env-down:
	docker compose down todoapp-postgres

env-cleanup:
	@read -p "Вы уверены, что хотите очистить все файлы окружения? (y/n) " answer; \
	if [ "$$answer" = "y" ]; then \
		docker compose down todoapp-postgres; \
		sudo rm -rf out/pgdata && \
		echo "Окружение очищено."; \
	else \
		echo "Очистка окружения отменена."; \
	fi; \


migrate-create:
	@if [ -z "$(seq)" ]; then \
		echo "Ошибка: Не указано имя миграции. Используйте 'make migrate-create seq=имя_миграции'."; \
		exit 1; \
	fi; \

	docker compose run --rm todoapp-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "Ошибка: Не указано действие миграции. Используйте 'make migrate-action action=up'."; \
		exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
		-path /migrations \
		-database "postgresql://$(POSTGRES_USER):$(POSTGRES_PASSWORD)@todoapp-postgres:5432/$(POSTGRES_DB)?sslmode=disable" \
		$(action)

env-port-forward:
	@docker compose up -d port-forwarder
env-port-close:
	@docker compose down port-forwarder
