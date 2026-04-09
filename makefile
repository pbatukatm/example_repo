.PHONY: setup format check scan test coverage check-all

# Initial Setup
setup:
	@chmod +x scripts/auth.sh
	# Source the auth script and run uv in the same shell session
	/bin/bash -c "source scripts/auth.sh && uv sync && uv run pre-commit install"

# Run everything
check-all: format check scan test coverage

# Format code (replaces black and isort)
format:
	uv run ruff format .
	uv run ruff check --fix .

# Linting & Typechecking
check:
	uv run ruff check
	uv run ty check .

# Smart Contract Logic Scan
scan:
	uv run semgrep scan --config semgrep.yaml --error

# Number of parallel workers for tests (nproc * 2)
PARALLEL_TEST_WORKERS := $(shell nproc 2>/dev/null || echo 1)
WORKERS := $(shell expr $(PARALLEL_TEST_WORKERS) \* 2)

# Run tests
test:
	uv run --env-file .env.test_config pytest -n $(WORKERS)
