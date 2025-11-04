"""
Shared pytest fixtures and configuration for ScrapeGraphAI tests.

This module provides common fixtures, configurations, and utilities
used across the test suite.
"""

import os
import pytest
from typing import Dict, Any


# ============================================================================
# Test Configuration Constants
# ============================================================================

# Test URLs
TEST_URL = "https://scrapegrah-ai-website-for-tests.onrender.com"
TEST_URL_EXAMPLE = "https://example.com"

# LLM Configuration presets
OLLAMA_CONFIG = {
    "llm": {
        "model": "ollama/llama3.2",
        "model_tokens": 8192
    },
    "verbose": False,
    "headless": True
}

OPENAI_CONFIG = {
    "llm": {
        "api_key": os.getenv("OPENAI_API_KEY", ""),
        "model": "openai/gpt-4o-mini",
        "temperature": 0.0
    },
    "verbose": False,
    "headless": True
}

GROQ_CONFIG = {
    "llm": {
        "api_key": os.getenv("GROQ_API_KEY", ""),
        "model": "groq/llama3-8b-8192",
        "temperature": 0.0
    },
    "verbose": False,
    "headless": True
}


# ============================================================================
# Pytest Configuration
# ============================================================================

def pytest_configure(config):
    """Configure pytest with custom markers."""
    config.addinivalue_line(
        "markers", "integration: mark test as integration test (may be slow)"
    )
    config.addinivalue_line(
        "markers", "requires_api_key: mark test as requiring API key"
    )
    config.addinivalue_line(
        "markers", "requires_ollama: mark test as requiring Ollama"
    )
    config.addinivalue_line(
        "markers", "slow: mark test as slow running"
    )


def pytest_collection_modifyitems(config, items):
    """Modify test collection to add markers automatically."""
    for item in items:
        # Auto-mark integration tests
        if "integration" in item.nodeid:
            item.add_marker(pytest.mark.integration)

        # Auto-mark tests requiring API keys
        if "openai" in item.nodeid.lower() or "groq" in item.nodeid.lower():
            item.add_marker(pytest.mark.requires_api_key)

        # Auto-mark tests requiring Ollama
        if "ollama" in item.nodeid.lower():
            item.add_marker(pytest.mark.requires_ollama)


# ============================================================================
# Environment and Setup Fixtures
# ============================================================================

@pytest.fixture(scope="session", autouse=True)
def disable_telemetry():
    """Disable telemetry for all tests."""
    original_value = os.environ.get("SCRAPEGRAPHAI_TELEMETRY_ENABLED")
    os.environ["SCRAPEGRAPHAI_TELEMETRY_ENABLED"] = "false"
    yield
    # Restore original value after tests
    if original_value is not None:
        os.environ["SCRAPEGRAPHAI_TELEMETRY_ENABLED"] = original_value
    else:
        os.environ.pop("SCRAPEGRAPHAI_TELEMETRY_ENABLED", None)


@pytest.fixture(scope="session")
def check_ollama_available():
    """Check if Ollama is available for testing."""
    try:
        import httpx
        response = httpx.get("http://localhost:11434/api/tags", timeout=2.0)
        return response.status_code == 200
    except Exception:
        return False


@pytest.fixture(scope="session")
def check_openai_key_available():
    """Check if OpenAI API key is available."""
    return bool(os.getenv("OPENAI_API_KEY"))


@pytest.fixture(scope="session")
def check_groq_key_available():
    """Check if Groq API key is available."""
    return bool(os.getenv("GROQ_API_KEY"))


# ============================================================================
# Configuration Fixtures
# ============================================================================

@pytest.fixture
def ollama_config() -> Dict[str, Any]:
    """Provide Ollama configuration for tests."""
    return OLLAMA_CONFIG.copy()


@pytest.fixture
def openai_config() -> Dict[str, Any]:
    """Provide OpenAI configuration for tests."""
    return OPENAI_CONFIG.copy()


@pytest.fixture
def groq_config() -> Dict[str, Any]:
    """Provide Groq configuration for tests."""
    return GROQ_CONFIG.copy()


@pytest.fixture
def base_config() -> Dict[str, Any]:
    """Provide base configuration for tests."""
    return {
        "verbose": False,
        "headless": True
    }


# ============================================================================
# URL and Content Fixtures
# ============================================================================

@pytest.fixture
def test_url() -> str:
    """Provide standard test URL."""
    return TEST_URL


@pytest.fixture
def example_url() -> str:
    """Provide example.com URL for simple tests."""
    return TEST_URL_EXAMPLE


@pytest.fixture
def sample_html() -> str:
    """Provide sample HTML content for parsing tests."""
    return """
    <!DOCTYPE html>
    <html>
    <head>
        <title>Test Page</title>
    </head>
    <body>
        <h1>Test Heading</h1>
        <p class="content">This is test content.</p>
        <ul>
            <li>Item 1</li>
            <li>Item 2</li>
            <li>Item 3</li>
        </ul>
        <a href="https://example.com">Example Link</a>
    </body>
    </html>
    """


@pytest.fixture
def sample_json() -> Dict[str, Any]:
    """Provide sample JSON data for tests."""
    return {
        "title": "Test Title",
        "description": "Test Description",
        "items": [
            {"id": 1, "name": "Item 1"},
            {"id": 2, "name": "Item 2"},
            {"id": 3, "name": "Item 3"}
        ],
        "metadata": {
            "author": "Test Author",
            "date": "2024-01-01"
        }
    }


# ============================================================================
# Prompt Fixtures
# ============================================================================

@pytest.fixture
def simple_prompt() -> str:
    """Provide simple extraction prompt."""
    return "Extract the main title from the page."


@pytest.fixture
def detailed_prompt() -> str:
    """Provide detailed extraction prompt."""
    return "Extract all information including title, description, and list items."


@pytest.fixture
def structured_prompt() -> str:
    """Provide structured extraction prompt with schema."""
    return """
    Extract the following information:
    - Title: Main page title
    - Description: Page description
    - Links: List of all links with their text and URLs
    """


# ============================================================================
# Mock Fixtures
# ============================================================================

@pytest.fixture
def mock_llm_response():
    """Provide mock LLM response for testing."""
    def _mock_response(prompt: str) -> str:
        """Generate mock response based on prompt."""
        if "title" in prompt.lower():
            return '{"title": "Mocked Title"}'
        elif "list" in prompt.lower():
            return '{"items": ["Item 1", "Item 2", "Item 3"]}'
        else:
            return '{"result": "Mocked result"}'
    return _mock_response


@pytest.fixture
def mock_fetch_response(sample_html):
    """Provide mock fetch response."""
    def _mock_fetch(url: str) -> str:
        """Return mock HTML content for any URL."""
        return sample_html
    return _mock_fetch


# ============================================================================
# State Fixtures
# ============================================================================

@pytest.fixture
def empty_state() -> Dict[str, Any]:
    """Provide empty graph state."""
    return {}


@pytest.fixture
def basic_state() -> Dict[str, Any]:
    """Provide basic graph state with common fields."""
    return {
        "url": TEST_URL,
        "user_prompt": "Extract data",
        "document": None,
        "parsed_document": None
    }


@pytest.fixture
def populated_state(sample_html) -> Dict[str, Any]:
    """Provide populated graph state with HTML content."""
    return {
        "url": TEST_URL,
        "user_prompt": "Extract data",
        "document": [sample_html],
        "parsed_document": sample_html
    }


# ============================================================================
# Utility Fixtures
# ============================================================================

@pytest.fixture
def temp_output_dir(tmp_path):
    """Provide temporary directory for test outputs."""
    output_dir = tmp_path / "test_outputs"
    output_dir.mkdir()
    return output_dir


@pytest.fixture
def sample_screenshot_path(temp_output_dir):
    """Provide path for test screenshot."""
    return temp_output_dir / "test_screenshot.png"


# ============================================================================
# Parametrization Helpers
# ============================================================================

# Common LLM models for parametrized tests
LLM_MODELS = [
    pytest.param("ollama/llama3.2", marks=pytest.mark.requires_ollama),
    pytest.param("openai/gpt-4o-mini", marks=pytest.mark.requires_api_key),
    pytest.param("groq/llama3-8b-8192", marks=pytest.mark.requires_api_key),
]

# Graph types for parametrized tests
GRAPH_TYPES = [
    "SmartScraperGraph",
    "SearchGraph",
    "ScriptCreatorGraph",
]


# ============================================================================
# Helper Functions
# ============================================================================

def skip_if_no_api_key(key_name: str):
    """Skip test if API key is not available."""
    return pytest.mark.skipif(
        not os.getenv(key_name),
        reason=f"{key_name} not available"
    )


def skip_if_no_ollama():
    """Skip test if Ollama is not available."""
    try:
        import httpx
        response = httpx.get("http://localhost:11434/api/tags", timeout=2.0)
        available = response.status_code == 200
    except Exception:
        available = False

    return pytest.mark.skipif(
        not available,
        reason="Ollama not available"
    )


# ============================================================================
# Async Fixtures
# ============================================================================

@pytest.fixture
async def async_client():
    """Provide async HTTP client for tests."""
    import httpx
    async with httpx.AsyncClient() as client:
        yield client


# ============================================================================
# Cleanup Fixtures
# ============================================================================

@pytest.fixture(autouse=True)
def cleanup_after_test():
    """Clean up any test artifacts after each test."""
    yield
    # Add cleanup logic here if needed
    # For example: close any open connections, delete temp files, etc.
