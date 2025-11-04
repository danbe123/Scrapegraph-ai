# Development Guide

This guide provides detailed instructions for setting up a development environment and working on ScrapeGraphAI.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Initial Setup](#initial-setup)
- [Development Workflow](#development-workflow)
- [Project Structure](#project-structure)
- [Running Tests](#running-tests)
- [Code Quality Tools](#code-quality-tools)
- [Debugging](#debugging)
- [Common Tasks](#common-tasks)
- [Troubleshooting](#troubleshooting)

## Prerequisites

### Required

- **Python 3.10+** - ScrapeGraphAI requires Python 3.10 or higher
- **Git** - Version control
- **UV** - Modern Python package manager (recommended)
- **Playwright** - Browser automation

### Optional

- **Ollama** - For local LLM testing (recommended for development)
- **Docker** - For containerized development
- **VS Code** or **PyCharm** - Recommended IDEs

## Initial Setup

### 1. Install System Dependencies

#### macOS

```bash
# Install Homebrew if not already installed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Python 3.10+
brew install python@3.10

# Install UV
curl -LsSf https://astral.sh/uv/install.sh | sh
```

#### Linux

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install python3.10 python3.10-venv python3-pip

# Install UV
curl -LsSf https://astral.sh/uv/install.sh | sh
```

#### Windows

```powershell
# Install Python from python.org or Microsoft Store
# Then install UV
powershell -c "irm https://astral.sh/uv/install.ps1 | iex"
```

### 2. Fork and Clone Repository

```bash
# Fork the repository on GitHub first, then:
git clone https://github.com/YOUR_USERNAME/Scrapegraph-ai.git
cd Scrapegraph-ai

# Add upstream remote
git remote add upstream https://github.com/ScrapeGraphAI/Scrapegraph-ai.git
```

### 3. Set Up Development Environment

```bash
# Create virtual environment and install dependencies
uv sync

# Activate virtual environment
source .venv/bin/activate  # Linux/macOS
# or
.venv\Scripts\activate  # Windows

# Install pre-commit hooks
uv run pre-commit install

# Install Playwright browsers
playwright install

# Verify installation
python -c "import scrapegraphai; print(scrapegraphai.__version__)"
```

### 4. Install Ollama (Optional but Recommended)

```bash
# macOS/Linux
curl https://ollama.ai/install.sh | sh

# Start Ollama
ollama serve

# Pull a model for testing
ollama pull llama3.2
```

### 5. Configure Environment

Create a `.env` file in the project root:

```bash
# API Keys (optional, for testing with cloud LLMs)
OPENAI_API_KEY=your_openai_key_here
GROQ_API_KEY=your_groq_key_here

# Telemetry (disable during development)
SCRAPEGRAPHAI_TELEMETRY_ENABLED=false

# Development settings
PYTHONPATH=.
```

## Development Workflow

### Daily Development Routine

```bash
# 1. Start your day by updating from upstream
git checkout pre/beta
git pull upstream pre/beta

# 2. Create a feature branch
git checkout -b feature/your-feature-name

# 3. Make changes and test frequently
uv run pytest tests/

# 4. Run quality checks before committing
uv run pre-commit run --all-files

# 5. Commit with conventional commit messages
git add .
git commit -m "feat(nodes): add new parsing node"

# 6. Push to your fork
git push origin feature/your-feature-name
```

## Project Structure

```
scrapegraphai/
├── __init__.py              # Package initialization
├── graphs/                  # Scraping pipeline definitions
│   ├── abstract_graph.py    # Base graph class
│   ├── base_graph.py        # Graph execution logic
│   ├── smart_scraper_graph.py
│   └── ...
├── nodes/                   # Processing nodes
│   ├── base_node.py         # Abstract node base
│   ├── fetch_node.py        # URL fetching
│   ├── generate_answer_node.py
│   └── ...
├── builders/                # Graph construction
├── docloaders/              # Document loading utilities
├── integrations/            # Third-party integrations
├── models/                  # Custom LLM models
├── prompts/                 # LLM prompt templates
├── utils/                   # Utility functions
├── helpers/                 # Helper functions
└── telemetry/              # Usage analytics

tests/                       # Test suite
├── graphs/                  # Graph tests
├── nodes/                   # Node tests
└── ...

docs/                        # Documentation
├── source/                  # Sphinx documentation source
└── ...
```

### Key Files

- `pyproject.toml` - Project metadata and dependencies
- `uv.lock` - Locked dependencies for reproducibility
- `.pre-commit-config.yaml` - Pre-commit hook configuration
- `.github/workflows/` - CI/CD pipeline definitions

## Running Tests

### Basic Test Commands

```bash
# Run all tests
uv run pytest

# Run with verbose output
uv run pytest -v

# Run specific test file
uv run pytest tests/graphs/test_smart_scraper_graph.py

# Run specific test function
uv run pytest tests/graphs/test_smart_scraper_graph.py::test_run

# Run tests matching pattern
uv run pytest -k "smart_scraper"
```

### Test Coverage

```bash
# Run with coverage report
uv run pytest --cov=scrapegraphai --cov-report=html

# View coverage report
open htmlcov/index.html  # macOS
xdg-open htmlcov/index.html  # Linux
start htmlcov/index.html  # Windows
```

### Testing with Different LLMs

```python
# tests/conftest.py - Add test configurations

# Local Ollama
OLLAMA_CONFIG = {
    "llm": {"model": "ollama/llama3.2", "model_tokens": 8192},
    "verbose": False,
    "headless": True
}

# OpenAI (requires API key)
OPENAI_CONFIG = {
    "llm": {"api_key": "...", "model": "openai/gpt-4o-mini"},
    "verbose": False,
    "headless": True
}
```

## Code Quality Tools

### Linting

```bash
# Ruff (fast linter)
uv run ruff check scrapegraphai/

# Fix auto-fixable issues
uv run ruff check --fix scrapegraphai/

# Pylint (comprehensive checks)
uv run pylint scrapegraphai/**/*.py
```

### Formatting

```bash
# Black (code formatter)
uv run black scrapegraphai/

# Check without modifying
uv run black --check scrapegraphai/

# isort (import sorting)
uv run isort scrapegraphai/
```

### Type Checking

```bash
# MyPy (static type checker)
uv run mypy scrapegraphai/

# Check specific file
uv run mypy scrapegraphai/graphs/smart_scraper_graph.py
```

### Pre-commit (All checks)

```bash
# Run all pre-commit hooks
uv run pre-commit run --all-files

# Run on staged files only
git add .
uv run pre-commit run
```

## Debugging

### Using Python Debugger

```python
# Add breakpoint in code
def my_function():
    import pdb; pdb.set_trace()  # Debugger will stop here
    # Your code
```

### VS Code Configuration

Create `.vscode/launch.json`:

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Python: Current File",
            "type": "debugpy",
            "request": "launch",
            "program": "${file}",
            "console": "integratedTerminal",
            "justMyCode": false,
            "env": {
                "PYTHONPATH": "${workspaceFolder}"
            }
        },
        {
            "name": "Python: Pytest",
            "type": "debugpy",
            "request": "launch",
            "module": "pytest",
            "args": ["tests/", "-v"],
            "console": "integratedTerminal",
            "justMyCode": false
        }
    ]
}
```

### Verbose Logging

```python
# Enable verbose mode in graph config
config = {
    "llm": {"model": "ollama/llama3.2"},
    "verbose": True,  # Enable detailed logging
    "headless": False  # See browser in action
}
```

## Common Tasks

### Adding a New Node

1. Create node file in `scrapegraphai/nodes/`
2. Inherit from `BaseNode`
3. Implement `execute()` method
4. Add docstrings
5. Write tests in `tests/nodes/`

Example:

```python
# scrapegraphai/nodes/my_new_node.py
from .base_node import BaseNode

class MyNewNode(BaseNode):
    """
    Node for doing something awesome.

    Attributes:
        node_name (str): Name of the node
        node_type (str): Type of node
    """

    def __init__(self, node_name: str = "MyNewNode", **kwargs):
        super().__init__(node_name, "node", kwargs)

    def execute(self, state: dict) -> dict:
        """Execute the node's logic.

        Args:
            state: Current graph state

        Returns:
            Updated state dictionary
        """
        # Implementation
        return state
```

### Adding a New Graph

1. Create graph file in `scrapegraphai/graphs/`
2. Inherit from `AbstractGraph` or `BaseGraph`
3. Define graph structure
4. Add tests in `tests/graphs/`

### Running Examples

```bash
# Run example scripts
python examples/smart_scraper_example.py

# Create your own test script
python my_test_script.py
```

### Building Documentation

```bash
# Install docs dependencies
uv sync --extra docs

# Build Sphinx docs
cd docs
make html

# View docs
open build/html/index.html  # macOS
```

### Building Package

```bash
# Build distribution packages
uv build

# Output: dist/scrapegraphai-*.whl and dist/scrapegraphai-*.tar.gz
```

## Troubleshooting

### Common Issues

#### 1. Playwright Installation Issues

```bash
# Reinstall Playwright browsers
playwright install --force

# Install system dependencies (Linux)
playwright install-deps
```

#### 2. Import Errors

```bash
# Ensure PYTHONPATH is set
export PYTHONPATH=.

# Or use development mode install
pip install -e .
```

#### 3. Pre-commit Hook Failures

```bash
# Update pre-commit hooks
uv run pre-commit autoupdate

# Clear cache if needed
uv run pre-commit clean
```

#### 4. UV Sync Issues

```bash
# Clear UV cache
uv cache clean

# Force reinstall
uv sync --reinstall
```

#### 5. Test Failures with Ollama

```bash
# Ensure Ollama is running
ollama serve

# Check if model is downloaded
ollama list

# Pull required model
ollama pull llama3.2
```

### Getting Help

- **Documentation**: [Read the Docs](https://scrapegraph-ai.readthedocs.io/)
- **Discord**: [Join our community](https://discord.gg/gkxQDAjfeX)
- **GitHub Issues**: [Report bugs or ask questions](https://github.com/ScrapeGraphAI/Scrapegraph-ai/issues)

## Best Practices

1. **Always work on feature branches** - Never commit directly to main or pre/beta
2. **Write tests for new code** - Aim for >80% coverage
3. **Run pre-commit hooks** before pushing - Saves CI time
4. **Keep PRs focused** - One feature or fix per PR
5. **Update documentation** - Code without docs is incomplete
6. **Use type hints** - Helps catch bugs early
7. **Test with local LLMs** - Faster iteration than API calls
8. **Follow conventional commits** - Enables automatic versioning

## Additional Resources

- [Contributing Guidelines](CONTRIBUTING.md)
- [Architecture Documentation](docs/architecture.md)
- [API Documentation](https://scrapegraph-ai.readthedocs.io/)
- [Cookbook](ScrapegraphAI_cookbook.ipynb)

---

Happy coding! If you have questions or need help, don't hesitate to reach out to the community.
