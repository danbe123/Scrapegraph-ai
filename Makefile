# Makefile for ScrapeGraphAI Development

.PHONY: help install install-dev lint format type-check test test-fast test-coverage \
        test-unit test-integration pre-commit build clean docs serve-docs check all

# Variables
PACKAGE_NAME = scrapegraphai
TEST_DIR = tests
PYTHON = uv run python
PYTEST = uv run pytest
COVERAGE = uv run coverage

# Default target - show help
.DEFAULT_GOAL := help

# Colors for output
COLOR_RESET = \033[0m
COLOR_BOLD = \033[1m
COLOR_GREEN = \033[32m
COLOR_YELLOW = \033[33m
COLOR_BLUE = \033[34m

##@ General

help: ## Display this help message
	@echo "$(COLOR_BOLD)ScrapeGraphAI Development Commands$(COLOR_RESET)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"; printf ""} /^[a-zA-Z_-]+:.*?##/ { printf "  $(COLOR_GREEN)%-20s$(COLOR_RESET) %s\n", $$1, $$2 } /^##@/ { printf "\n$(COLOR_BOLD)%s$(COLOR_RESET)\n", substr($$0, 5) } ' $(MAKEFILE_LIST)
	@echo ""

##@ Installation

install: ## Install project dependencies
	@echo "$(COLOR_BLUE)Installing dependencies...$(COLOR_RESET)"
	uv sync
	uv run pre-commit install
	playwright install
	@echo "$(COLOR_GREEN)✓ Installation complete!$(COLOR_RESET)"

install-dev: ## Install project with all dev dependencies
	@echo "$(COLOR_BLUE)Installing with dev dependencies...$(COLOR_RESET)"
	uv sync --all-extras
	uv run pre-commit install
	playwright install
	@echo "$(COLOR_GREEN)✓ Dev installation complete!$(COLOR_RESET)"

##@ Code Quality

lint: ## Run linting checks (ruff, black, isort)
	@echo "$(COLOR_BLUE)Running linting checks...$(COLOR_RESET)"
	uv run ruff check $(PACKAGE_NAME) $(TEST_DIR)
	uv run black --check $(PACKAGE_NAME) $(TEST_DIR)
	uv run isort --check-only $(PACKAGE_NAME) $(TEST_DIR)
	@echo "$(COLOR_GREEN)✓ Linting passed!$(COLOR_RESET)"

format: ## Auto-format code with black and isort
	@echo "$(COLOR_BLUE)Formatting code...$(COLOR_RESET)"
	uv run black $(PACKAGE_NAME) $(TEST_DIR)
	uv run isort $(PACKAGE_NAME) $(TEST_DIR)
	uv run ruff check --fix $(PACKAGE_NAME) $(TEST_DIR)
	@echo "$(COLOR_GREEN)✓ Code formatted!$(COLOR_RESET)"

type-check: ## Run type checking with mypy
	@echo "$(COLOR_BLUE)Running type checks...$(COLOR_RESET)"
	uv run mypy $(PACKAGE_NAME)
	@echo "$(COLOR_GREEN)✓ Type checking passed!$(COLOR_RESET)"

pre-commit: ## Run all pre-commit hooks
	@echo "$(COLOR_BLUE)Running pre-commit hooks...$(COLOR_RESET)"
	uv run pre-commit run --all-files
	@echo "$(COLOR_GREEN)✓ Pre-commit checks passed!$(COLOR_RESET)"

check: lint type-check ## Run all code quality checks (lint + type-check)
	@echo "$(COLOR_GREEN)✓ All quality checks passed!$(COLOR_RESET)"

##@ Testing

test: ## Run all tests with coverage
	@echo "$(COLOR_BLUE)Running tests with coverage...$(COLOR_RESET)"
	$(PYTEST) --cov=$(PACKAGE_NAME) --cov-report=html --cov-report=term-missing $(TEST_DIR)/
	@echo "$(COLOR_GREEN)✓ Tests complete! Coverage report: htmlcov/index.html$(COLOR_RESET)"

test-fast: ## Run tests without coverage (faster)
	@echo "$(COLOR_BLUE)Running fast tests...$(COLOR_RESET)"
	$(PYTEST) -v $(TEST_DIR)/
	@echo "$(COLOR_GREEN)✓ Fast tests complete!$(COLOR_RESET)"

test-unit: ## Run only unit tests
	@echo "$(COLOR_BLUE)Running unit tests...$(COLOR_RESET)"
	$(PYTEST) -v -m "unit or not integration" $(TEST_DIR)/
	@echo "$(COLOR_GREEN)✓ Unit tests complete!$(COLOR_RESET)"

test-integration: ## Run only integration tests
	@echo "$(COLOR_BLUE)Running integration tests...$(COLOR_RESET)"
	$(PYTEST) -v -m integration $(TEST_DIR)/
	@echo "$(COLOR_GREEN)✓ Integration tests complete!$(COLOR_RESET)"

test-coverage: ## Generate detailed coverage report
	@echo "$(COLOR_BLUE)Generating coverage report...$(COLOR_RESET)"
	$(PYTEST) --cov=$(PACKAGE_NAME) --cov-report=html --cov-report=term --cov-report=xml $(TEST_DIR)/
	@echo "$(COLOR_GREEN)✓ Coverage report generated!$(COLOR_RESET)"
	@echo "$(COLOR_YELLOW)  HTML: htmlcov/index.html$(COLOR_RESET)"
	@echo "$(COLOR_YELLOW)  XML: coverage.xml$(COLOR_RESET)"

test-watch: ## Run tests in watch mode (requires pytest-watch)
	@echo "$(COLOR_BLUE)Running tests in watch mode...$(COLOR_RESET)"
	$(PYTEST) -f $(TEST_DIR)/

##@ Building

build: clean ## Build distribution packages
	@echo "$(COLOR_BLUE)Building package...$(COLOR_RESET)"
	uv build
	@echo "$(COLOR_GREEN)✓ Build complete! Check dist/ directory$(COLOR_RESET)"

build-check: build ## Build and verify package
	@echo "$(COLOR_BLUE)Verifying package...$(COLOR_RESET)"
	uv run twine check dist/*
	@echo "$(COLOR_GREEN)✓ Package verified!$(COLOR_RESET)"

##@ Documentation

docs: ## Build documentation
	@echo "$(COLOR_BLUE)Building documentation...$(COLOR_RESET)"
	cd docs && make html
	@echo "$(COLOR_GREEN)✓ Docs built! Open docs/build/html/index.html$(COLOR_RESET)"

serve-docs: docs ## Build and serve documentation locally
	@echo "$(COLOR_BLUE)Serving documentation at http://localhost:8000$(COLOR_RESET)"
	$(PYTHON) -m http.server -d docs/build/html 8000

##@ Maintenance

clean: ## Clean up generated files and caches
	@echo "$(COLOR_BLUE)Cleaning up...$(COLOR_RESET)"
	rm -rf dist/
	rm -rf build/
	rm -rf *.egg-info
	rm -rf htmlcov/
	rm -rf .coverage
	rm -rf coverage.xml
	rm -rf .mypy_cache/
	rm -rf .pytest_cache/
	rm -rf .ruff_cache/
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete
	@echo "$(COLOR_GREEN)✓ Cleanup complete!$(COLOR_RESET)"

clean-all: clean ## Clean everything including virtual environment
	@echo "$(COLOR_BLUE)Deep cleaning...$(COLOR_RESET)"
	rm -rf .venv/
	rm -rf .uv/
	@echo "$(COLOR_GREEN)✓ Deep cleanup complete!$(COLOR_RESET)"

update-deps: ## Update dependencies to latest versions
	@echo "$(COLOR_BLUE)Updating dependencies...$(COLOR_RESET)"
	uv lock --upgrade
	@echo "$(COLOR_GREEN)✓ Dependencies updated!$(COLOR_RESET)"

##@ Git Hooks

install-hooks: ## Install git hooks
	@echo "$(COLOR_BLUE)Installing git hooks...$(COLOR_RESET)"
	uv run pre-commit install --install-hooks
	@echo "$(COLOR_GREEN)✓ Git hooks installed!$(COLOR_RESET)"

update-hooks: ## Update pre-commit hooks
	@echo "$(COLOR_BLUE)Updating pre-commit hooks...$(COLOR_RESET)"
	uv run pre-commit autoupdate
	@echo "$(COLOR_GREEN)✓ Hooks updated!$(COLOR_RESET)"

##@ Complete Workflows

all: check test ## Run all checks and tests
	@echo "$(COLOR_GREEN)✓ All checks passed! Ready to commit.$(COLOR_RESET)"

ci: ## Simulate CI pipeline locally
	@echo "$(COLOR_BLUE)Running CI pipeline...$(COLOR_RESET)"
	@$(MAKE) clean
	@$(MAKE) install
	@$(MAKE) lint
	@$(MAKE) type-check
	@$(MAKE) test-coverage
	@echo "$(COLOR_GREEN)✓ CI pipeline passed!$(COLOR_RESET)"

release-check: ## Verify project is ready for release
	@echo "$(COLOR_BLUE)Checking release readiness...$(COLOR_RESET)"
	@$(MAKE) clean
	@$(MAKE) lint
	@$(MAKE) type-check
	@$(MAKE) test
	@$(MAKE) build-check
	@echo "$(COLOR_GREEN)✓ Ready for release!$(COLOR_RESET)"
