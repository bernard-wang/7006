.PHONY: check format init-env lint runserver typecheck

# Centralized make variables for virtualenv and tools (inlined from make/common.mk)
VENV_DIR := venv
VENV_BIN := $(VENV_DIR)/bin
VENV_PY := $(VENV_BIN)/python
# Use venv python if present, otherwise system python
PY := $(if $(wildcard $(VENV_PY)),$(VENV_PY),python3.11)
REQUIREMENTS := $(if $(wildcard requirements-$(ENV).txt),requirements-$(ENV).txt,requirements.txt)

BLACK := $(if $(wildcard $(VENV_BIN)/black),$(VENV_BIN)/black,black)
DAPHNE := $(if $(wildcard $(VENV_BIN)/daphne),$(VENV_BIN)/daphne,daphne)
ISORT := $(if $(wildcard $(VENV_BIN)/isort),$(VENV_BIN)/isort,isort)
MBAKE := $(if $(wildcard $(VENV_BIN)/mbake),$(VENV_BIN)/mbake,mbake)
MYPY := $(if $(wildcard $(VENV_BIN)/mypy),$(VENV_BIN)/mypy,mypy)
PIP := $(if $(wildcard $(VENV_BIN)/pip),$(VENV_BIN)/pip,pip)
PRE_COMMIT := $(if $(wildcard $(VENV_BIN)/pre-commit),$(VENV_BIN)/pre-commit,pre-commit)
RUFF := $(if $(wildcard $(VENV_BIN)/ruff),$(VENV_BIN)/ruff,ruff)

check:
	@printf "Running mbake (format)...\n"; $(MBAKE) format --check Makefile; \
	printf "Running ruff (check)...\n"; $(RUFF) check .; \
	printf "Running isort (check)...\n"; $(ISORT) --check-only .; \
	printf "Running black (check)...\n"; $(BLACK) --check .; \
	printf "All checks passed!\n"

format:
	@printf "Running mbake (format)...\n"; $(MBAKE) format Makefile; \
	printf "Running ruff (fix)...\n"; $(RUFF) check --fix .; \
	printf "Running isort (format)...\n"; $(ISORT) .; \
	printf "Running black (format)...\n"; $(BLACK) .; \
	printf "All formatting done!\n"

init-env:
	$(PY) -m venv $(VENV_DIR)
	$(VENV_PY) -m pip install --upgrade pip setuptools wheel
	@echo "Install dependencies $(REQUIREMENTS)..."
	$(PIP) install -r $(REQUIREMENTS);
	@echo "Migrate Django..."
	$(PY) manage.py migrate
	@if [ "$(ENV)" != "prod" ]; then \
		$(PRE_COMMIT) install; \
		echo "Pre-commit hooks installed."; \
	fi
	@echo "Activate the venv with: source venv/bin/activate"

lint: check typecheck

runserver:
	@if [ "$(ENV)" = "prod" ]; then \
		$(PY) manage.py check --deploy; \
		$(DAPHNE) sign_language_site.asgi:application; \
	else \
		$(PY) manage.py runserver; \
	fi

typecheck:
	@printf "Running mypy (type check)...\n"; $(MYPY) .
