# Contributing to ScrapeGraphAI

Thank you for your interest in contributing to ScrapeGraphAI! This document provides comprehensive guidelines for contributing to the project.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Making Changes](#making-changes)
- [Coding Standards](#coding-standards)
- [Testing Guidelines](#testing-guidelines)
- [Documentation](#documentation)
- [Commit Messages](#commit-messages)
- [Pull Request Process](#pull-request-process)
- [Community](#community)

## Code of Conduct

We are committed to providing a welcoming and inclusive environment. Please be respectful and professional in all interactions.

## Getting Started

### Prerequisites

- Python 3.10 or higher
- Git
- UV package manager (recommended)
- Playwright (for browser automation)

### Finding Ways to Contribute

- **Bug Reports**: Check existing issues or create a new one
- **Feature Requests**: Propose new features or enhancements
- **Documentation**: Improve docs, add examples, or fix typos
- **Code**: Implement features, fix bugs, or improve performance
- **Tests**: Add test coverage or improve existing tests

## Development Setup

1. **Fork the repository** from the `pre/beta` branch (for development) or `main` (for hotfixes)

2. **Clone your fork**:
   ```bash
   git clone https://github.com/YOUR_USERNAME/Scrapegraph-ai.git
   cd Scrapegraph-ai
   ```

3. **Install UV** (if not already installed):
   ```bash
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ```

4. **Set up development environment**:
   ```bash
   # Install dependencies and create virtual environment
   uv sync

   # Install pre-commit hooks
   uv run pre-commit install

   # Install Playwright browsers
   playwright install
   ```

5. **Verify your setup**:
   ```bash
   # Run linting
   uv run ruff check scrapegraphai/

   # Run tests
   uv run pytest tests/
   ```

## Making Changes

### Branch Strategy

- `main` - Stable production releases
- `pre/beta` - Development branch for new features
- Feature branches - Branch from `pre/beta` for new work

### Creating a Feature Branch

```bash
# Update your fork
git checkout pre/beta
git pull upstream pre/beta

# Create feature branch
git checkout -b feature/your-feature-name
```

## Coding Standards

### Style Guidelines

We follow **PEP 8** and **Google Python Style Guide**. Our automated tools enforce these standards:

- **Black**: Code formatting (88 character line length)
- **Ruff**: Fast Python linting
- **isort**: Import sorting
- **Pylint**: Additional code quality checks (minimum score: 8.0)
- **MyPy**: Static type checking (strict mode)

### Code Quality Checklist

- [ ] Code follows PEP 8 style guidelines
- [ ] All functions/classes have docstrings (Google style)
- [ ] Type hints are used for function signatures
- [ ] No wildcard imports (`from module import *`)
- [ ] Error handling is appropriate and specific
- [ ] Code is DRY (Don't Repeat Yourself)
- [ ] Complex logic includes inline comments
- [ ] No print statements (use logging instead)

### Docstring Example

```python
def extract_data(url: str, prompt: str, config: dict) -> dict:
    """Extract data from a webpage using LLM.

    Args:
        url: The URL to scrape
        prompt: Natural language description of data to extract
        config: Configuration dictionary with LLM settings

    Returns:
        Dictionary containing extracted data

    Raises:
        ValueError: If URL is invalid
        ConnectionError: If webpage cannot be accessed

    Example:
        >>> config = {"llm": {"model": "gpt-4"}}
        >>> extract_data("https://example.com", "Get title", config)
        {"title": "Example Domain"}
    """
    # Implementation
```

## Testing Guidelines

### Running Tests

```bash
# Run all tests
uv run pytest

# Run with coverage
uv run pytest --cov=scrapegraphai --cov-report=html

# Run specific test file
uv run pytest tests/graphs/test_smart_scraper_graph.py

# Run with verbose output
uv run pytest -v
```

### Writing Tests

- Place tests in `tests/` directory mirroring the source structure
- Use descriptive test names: `test_<function>_<scenario>_<expected>`
- Include docstrings explaining test purpose
- Use fixtures for common setup
- Test both success and failure cases
- Mock external dependencies (LLM APIs, web requests)

### Test Example

```python
import pytest
from scrapegraphai.graphs import SmartScraperGraph

def test_smart_scraper_graph_valid_url_returns_data():
    """Test that SmartScraperGraph extracts data from valid URL."""
    config = {
        "llm": {"model": "gpt-4", "api_key": "test-key"},
        "verbose": False
    }

    graph = SmartScraperGraph(
        prompt="Extract title",
        source="https://example.com",
        config=config
    )

    result = graph.run()
    assert isinstance(result, dict)
    assert "title" in result
```

## Documentation

### Code Documentation

- All public functions/classes must have docstrings
- Use Google-style docstrings
- Include usage examples where helpful
- Document parameter types and return values

### Project Documentation

- Update relevant docs in `docs/` directory
- Add examples for new features
- Update README.md if adding major features
- Keep changelog updated (handled automatically by semantic-release)

## Commit Messages

We use **Conventional Commits** for automated versioning and changelog generation.

### Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- `feat`: New feature (triggers minor version bump)
- `fix`: Bug fix (triggers patch version bump)
- `docs`: Documentation changes
- `style`: Code style changes (formatting, no code change)
- `refactor`: Code refactoring (no functional changes)
- `perf`: Performance improvements
- `test`: Adding or updating tests
- `build`: Build system changes
- `ci`: CI/CD changes
- `chore`: Other changes (dependencies, etc.)

### Examples

```bash
feat(graphs): add support for recursive depth scraping

Implement DepthSearchGraph for crawling websites recursively
up to a specified depth. Includes URL deduplication and
configurable max depth.

Closes #123

fix(fetch): handle timeout errors gracefully

Previously, timeout errors would crash the scraper.
Now they're caught and logged with proper error messages.

docs(readme): add examples for SearchGraph usage

refactor(nodes): extract common parsing logic to utility function

test(graphs): add integration tests for SmartScraperGraph
```

## Pull Request Process

### Before Submitting

1. **Update your branch** with the latest changes:
   ```bash
   git checkout pre/beta
   git pull upstream pre/beta
   git checkout your-feature-branch
   git merge pre/beta
   ```

2. **Run all checks**:
   ```bash
   # Linting
   uv run ruff check scrapegraphai/
   uv run black --check scrapegraphai/
   uv run isort --check-only scrapegraphai/
   uv run pylint scrapegraphai/**/*.py

   # Type checking
   uv run mypy scrapegraphai/

   # Tests
   uv run pytest
   ```

3. **Update documentation** if needed

4. **Write clear commit messages** following conventional commits

### Submitting Pull Request

1. **Push to your fork**:
   ```bash
   git push origin your-feature-branch
   ```

2. **Create PR** on GitHub targeting `pre/beta` branch

3. **Fill out PR template** completely:
   - Clear description of changes
   - Link to related issues
   - Screenshots/examples if applicable
   - Checklist completion

4. **Respond to reviews** promptly and professionally

### PR Review Process

- Maintainers will review within 3-5 business days
- Address all feedback and questions
- Keep PR focused and atomic (one feature/fix per PR)
- Be patient and respectful during review process
- CI checks must pass before merge

### PR Checklist

- [ ] Code follows project style guidelines
- [ ] All tests pass locally
- [ ] New tests added for new functionality
- [ ] Documentation updated
- [ ] Commit messages follow conventional commits
- [ ] PR targets correct branch (`pre/beta`)
- [ ] No merge conflicts with base branch
- [ ] Pre-commit hooks pass

## Community

### Getting Help

- **Discord**: [Join our server](https://discord.gg/gkxQDAjfeX)
- **GitHub Issues**: For bug reports and feature requests
- **Documentation**: [Read the Docs](https://scrapegraph-ai.readthedocs.io/)
- **Examples**: Check `examples/` directory and cookbook

### Communication Channels

- **GitHub Issues**: Technical discussions, bugs, features
- **Discord**: Quick questions, community chat, support
- **Pull Requests**: Code review and technical implementation

### Recognition

Contributors are recognized in:
- README.md contributors section
- GitHub insights
- Release notes for significant contributions

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to ScrapeGraphAI! Your efforts help make web scraping more accessible and intelligent for everyone.
