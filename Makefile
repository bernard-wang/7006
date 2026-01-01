.PHONY: init-env

.PHONY: lint format check typecheck

format:
	@VENV_BIN=./venv/bin; \
	if [ -d venv ]; then \
		ISORT="$${VENV_BIN}/isort"; BLACK="$${VENV_BIN}/black"; RUFF="$${VENV_BIN}/ruff"; \
	else \
		ISORT=isort; BLACK=black; RUFF=ruff; \
	fi; \
	printf "Running isort (format)...\n"; $${ISORT} .; \
	printf "Running black (format)...\n"; $${BLACK} .; \
	printf "Running ruff (fix)...\n"; $${RUFF} check --fix . || true

check:
	@VENV_BIN=./venv/bin; \
	if [ -d venv ]; then \
		ISORT="$${VENV_BIN}/isort"; BLACK="$${VENV_BIN}/black"; RUFF="$${VENV_BIN}/ruff"; \
	else \
		ISORT=isort; BLACK=black; RUFF=ruff; \
	fi; \
	printf "Running isort (check)...\n"; $${ISORT} --check-only .; \
	printf "Running black (check)...\n"; $${BLACK} --check .; \
	printf "Running ruff (check)...\n"; $${RUFF} check .

typecheck:
	@VENV_BIN=./venv/bin; \
	if [ -d venv ]; then \
		MYPY="$${VENV_BIN}/mypy"; \
	else \
		MYPY=mypy; \
	fi; \
	printf "Running mypy (type check)...\n"; $${MYPY} .

lint: check typecheck

init-env:
	python3 -m venv venv
	./venv/bin/python -m pip install --upgrade pip setuptools wheel
	@if [ "$(ENV)" = "prod" ]; then \
		if [ -f requirements-prod.txt ]; then \
			./venv/bin/pip install -r requirements-prod.txt; \
		else \
			echo "ENV=prod but requirements-prod.txt not found, skipping install."; \
		fi; \
	else \
		if [ -f requirements.txt ]; then \
			./venv/bin/pip install -r requirements.txt; \
		else \
			echo "No requirements.txt found, skipping install."; \
		fi; \
	fi
	@echo "Activate the venv with: source venv/bin/activate"
