# ScrapeGraphAI Architecture

This document provides a comprehensive overview of ScrapeGraphAI's architecture, design patterns, and core concepts.

## Table of Contents

- [Overview](#overview)
- [Core Concepts](#core-concepts)
- [Architecture Diagrams](#architecture-diagrams)
- [Component Details](#component-details)
- [Data Flow](#data-flow)
- [Design Patterns](#design-patterns)
- [Extension Points](#extension-points)

## Overview

ScrapeGraphAI is built on a **graph-based architecture** where web scraping pipelines are composed of interconnected nodes. Each node performs a specific task, and the graph orchestrates the flow of data between nodes.

### Key Principles

1. **Modularity**: Each component (node) has a single, well-defined responsibility
2. **Composability**: Nodes can be combined to create custom scraping pipelines
3. **Extensibility**: Easy to add new nodes and graphs without modifying core code
4. **LLM-Agnostic**: Works with multiple LLM providers through a unified interface
5. **State Management**: Explicit state flow between nodes ensures predictability

## Core Concepts

### 1. Graphs

**Graphs** define the scraping pipeline structure and orchestrate node execution.

```
┌─────────────────┐
│  Abstract Graph │  ← Base interface
└────────┬────────┘
         │
         ├──────────────┬──────────────┬──────────────┐
         │              │              │              │
   ┌────▼────┐   ┌─────▼─────┐  ┌────▼────┐   ┌────▼────┐
   │  Base   │   │  Smart    │  │ Search  │   │ Script  │
   │  Graph  │   │ Scraper   │  │  Graph  │   │ Creator │
   └─────────┘   └───────────┘  └─────────┘   └─────────┘
```

#### Graph Hierarchy

- **AbstractGraph**: Base interface defining graph contract
- **BaseGraph**: Core execution engine with state management
- **Specialized Graphs**: Domain-specific implementations (SmartScraperGraph, SearchGraph, etc.)

### 2. Nodes

**Nodes** are the building blocks of graphs. Each node performs a specific operation on the state.

```
Input State → [ Node Processing ] → Output State
```

#### Node Types

1. **Fetch Nodes**: Retrieve web content
2. **Parse Nodes**: Extract structured data from HTML
3. **Generate Nodes**: Use LLMs to interpret and extract data
4. **Transform Nodes**: Modify or enrich data
5. **Output Nodes**: Save or export results

### 3. State

The **state** is a dictionary passed between nodes containing:

```python
{
    "url": str,                    # Source URL
    "user_prompt": str,            # User's extraction request
    "document": List[str],         # Raw HTML/content
    "parsed_document": str,        # Cleaned content
    "answer": dict,                # Extracted data
    "llm_model": BaseLLM,         # LLM instance
    "schema": Optional[dict],      # Output schema
    # ... additional fields
}
```

### 4. Graph Builder

The **GraphBuilder** constructs executable graphs from node definitions.

```python
nodes = [
    ("fetch", FetchNode),
    ("parse", ParseNode),
    ("generate", GenerateAnswerNode)
]

graph = GraphBuilder(nodes, edges, entry_point, graph_name)
executable_graph = graph.build()
```

## Architecture Diagrams

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         User Layer                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Smart Scraper│  │Search Graph  │  │Script Creator│ ... │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘     │
└─────────┼──────────────────┼──────────────────┼─────────────┘
          │                  │                  │
┌─────────▼──────────────────▼──────────────────▼─────────────┐
│                      Graph Layer                             │
│  ┌────────────────────────────────────────────────────┐     │
│  │           BaseGraph (Execution Engine)             │     │
│  │  - State management                                │     │
│  │  - Node orchestration                              │     │
│  │  - Error handling                                  │     │
│  └────────────────────────────────────────────────────┘     │
└──────────────────────────┬───────────────────────────────────┘
                           │
┌──────────────────────────▼───────────────────────────────────┐
│                      Node Layer                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │  Fetch   │  │  Parse   │  │ Generate │  │Transform │   │
│  │  Node    │  │  Node    │  │  Node    │  │  Node    │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└──────────────────────────┬───────────────────────────────────┘
                           │
┌──────────────────────────▼───────────────────────────────────┐
│                   Infrastructure Layer                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ LLM Providers│  │ Doc Loaders  │  │   Utilities  │      │
│  │ (OpenAI,     │  │ (Playwright, │  │ (Logging,    │      │
│  │  Ollama...)  │  │  Chromium)   │  │  Proxies...) │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└──────────────────────────────────────────────────────────────┘
```

### SmartScraperGraph Pipeline

```
                    ┌──────────────┐
                    │ User Input   │
                    │ - URL        │
                    │ - Prompt     │
                    │ - Config     │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │  Initialize  │
                    │   Graph      │
                    └──────┬───────┘
                           │
                           ▼
┌──────────────────────────────────────────────────────────┐
│                    Execution Flow                         │
│                                                           │
│  Step 1: FETCH                                           │
│  ┌─────────────┐                                         │
│  │ FetchNode   │  ← Retrieve HTML from URL               │
│  └─────┬───────┘                                         │
│        │ state["document"] = [html_content]              │
│        ▼                                                  │
│  Step 2: PARSE                                           │
│  ┌─────────────┐                                         │
│  │  ParseNode  │  ← Clean and chunk HTML                 │
│  └─────┬───────┘                                         │
│        │ state["parsed_document"] = cleaned_html         │
│        ▼                                                  │
│  Step 3: GENERATE ANSWER                                 │
│  ┌─────────────────┐                                     │
│  │ GenerateAnswer  │  ← Use LLM to extract data          │
│  │     Node        │    based on user prompt             │
│  └─────┬───────────┘                                     │
│        │ state["answer"] = extracted_data                │
│        ▼                                                  │
│  ┌─────────────┐                                         │
│  │   Output    │  ← Return result to user                │
│  └─────────────┘                                         │
│                                                           │
└───────────────────────────────────────────────────────────┘
```

### SearchGraph Pipeline

```
                    ┌──────────────┐
                    │ Search Query │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ SearchNode   │  ← Get search results
                    │ (Top N URLs) │
                    └──────┬───────┘
                           │
                           ▼
        ┌──────────────────┴──────────────────┐
        │                                      │
        ▼                                      ▼
┌───────────────┐                    ┌───────────────┐
│  FetchNode    │  (Parallel)        │  FetchNode    │
│  URL 1        │                    │  URL N        │
└───────┬───────┘                    └───────┬───────┘
        │                                      │
        └──────────────────┬──────────────────┘
                           │
                           ▼
                    ┌──────────────┐
                    │  ParseNode   │  ← Parse all results
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Generate     │  ← Aggregate data
                    │ AnswerNode   │    from all sources
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │    Result    │
                    └──────────────┘
```

## Component Details

### Graphs

#### AbstractGraph (`scrapegraphai/graphs/abstract_graph.py`)

Base interface that all graphs must implement:

```python
class AbstractGraph:
    def __init__(self, prompt: str, config: dict, source: Optional[str] = None):
        """Initialize graph with prompt and configuration."""

    def run(self) -> dict:
        """Execute the graph and return results."""

    def _create_graph(self) -> BaseGraph:
        """Create the executable graph structure."""
```

#### BaseGraph (`scrapegraphai/graphs/base_graph.py`)

Core execution engine that:
- Manages state flow between nodes
- Handles node execution
- Provides error handling and logging
- Supports conditional branching

**Key Methods:**
- `append_node()`: Add a node to the graph
- `execute()`: Run the graph pipeline
- `get_state()`: Retrieve current state
- `set_entry_point()`: Define starting node

### Nodes

#### BaseNode (`scrapegraphai/nodes/base_node.py`)

Abstract base class for all nodes:

```python
class BaseNode:
    def __init__(self, node_name: str, node_type: str, kwargs: dict):
        """Initialize node with name and configuration."""

    def execute(self, state: dict) -> dict:
        """Process state and return updated state."""
        raise NotImplementedError
```

#### Key Node Implementations

**FetchNode** (`scrapegraphai/nodes/fetch_node.py`)
- Retrieves web content using Playwright or other loaders
- Handles different content types (HTML, JSON, XML)
- Supports proxy rotation
- Manages browser instances

**ParseNode** (`scrapegraphai/nodes/parse_node.py`)
- Cleans and structures HTML content
- Chunks large documents
- Removes irrelevant elements
- Prepares content for LLM processing

**GenerateAnswerNode** (`scrapegraphai/nodes/generate_answer_node.py`)
- Constructs LLM prompts
- Calls LLM with parsed content
- Validates and structures output
- Handles schema enforcement

**GenerateCodeNode** (`scrapegraphai/nodes/generate_code_node.py`)
- Generates Python scraping scripts
- Creates executable code from patterns
- Adds error handling to generated code

### Document Loaders

Document loaders handle content retrieval:

- **ChromiumLoader**: Uses Playwright with Chromium
- **BrowserBaseLoader**: Cloud-based browser service
- **ScrapeDoLoader**: Proxy service integration

### LLM Integration

Abstraction layer over LangChain for LLM providers:

```python
from langchain_openai import ChatOpenAI
from langchain_ollama import ChatOllama

# Initialize based on config
llm_model = ChatOpenAI(model="gpt-4") if provider == "openai" else ChatOllama()
```

## Data Flow

### State Lifecycle

```
1. INITIALIZATION
   ┌─────────────────────────┐
   │ Initial State           │
   │ - url                   │
   │ - user_prompt           │
   │ - config                │
   └────────┬────────────────┘
            │
2. FETCH    ▼
   ┌─────────────────────────┐
   │ + document: [html]      │
   └────────┬────────────────┘
            │
3. PARSE    ▼
   ┌─────────────────────────┐
   │ + parsed_document       │
   │ + chunks                │
   └────────┬────────────────┘
            │
4. GENERATE ▼
   ┌─────────────────────────┐
   │ + answer: {data}        │
   │ + metadata              │
   └────────┬────────────────┘
            │
5. OUTPUT   ▼
   ┌─────────────────────────┐
   │ Final Result            │
   └─────────────────────────┘
```

### Error Flow

```
┌──────────────┐
│ Node Execute │
└──────┬───────┘
       │
       ├─ Success ──────────────→ Continue to next node
       │
       └─ Error
          │
          ├─ Retry? ──────────→ Retry with backoff
          │
          └─ Fail ────────────→ Error state
                                 │
                                 ├─ Partial results? → Return partial
                                 └─ No results ──────→ Raise exception
```

## Design Patterns

### 1. Pipeline Pattern

Nodes are chained in a linear or branching pipeline:

```python
graph = BaseGraph()
graph.add_node("fetch", FetchNode())
graph.add_node("parse", ParseNode())
graph.add_node("generate", GenerateAnswerNode())
graph.add_edge("fetch", "parse")
graph.add_edge("parse", "generate")
```

### 2. Strategy Pattern

Different LLM providers implement the same interface:

```python
# All LLMs expose the same interface through LangChain
llm = create_llm(config)  # Returns appropriate LLM implementation
result = llm.invoke(prompt)  # Unified interface
```

### 3. Builder Pattern

GraphBuilder constructs complex graphs:

```python
builder = GraphBuilder(nodes, edges, entry_point)
graph = builder.build()
```

### 4. Template Method Pattern

AbstractGraph defines the template, subclasses implement specifics:

```python
class SmartScraperGraph(AbstractGraph):
    def _create_graph(self):
        # Specific graph construction
        pass
```

### 5. State Pattern

State object encapsulates all data flowing through the graph:

```python
state = {
    "url": "...",
    "document": [...],
    "answer": {...}
}
```

## Extension Points

### Creating Custom Nodes

```python
from scrapegraphai.nodes import BaseNode

class MyCustomNode(BaseNode):
    """Custom node for special processing."""

    def __init__(self, node_name: str = "CustomNode", **kwargs):
        super().__init__(node_name, "node", kwargs)

    def execute(self, state: dict) -> dict:
        """Execute custom logic."""
        # Access state
        document = state.get("document")

        # Process data
        result = self.custom_processing(document)

        # Update state
        state["custom_result"] = result

        return state

    def custom_processing(self, data):
        """Your custom logic here."""
        return processed_data
```

### Creating Custom Graphs

```python
from scrapegraphai.graphs import AbstractGraph, BaseGraph
from scrapegraphai.nodes import FetchNode, ParseNode

class MyCustomGraph(AbstractGraph):
    """Custom graph implementation."""

    def _create_graph(self):
        """Build custom graph structure."""
        fetch_node = FetchNode(input="url")
        parse_node = ParseNode(input="document")
        custom_node = MyCustomNode(input="parsed_document")

        graph = BaseGraph(
            nodes=[
                (fetch_node, "fetch"),
                (parse_node, "parse"),
                (custom_node, "custom")
            ],
            edges=[
                ("fetch", "parse"),
                ("parse", "custom")
            ],
            entry_point="fetch"
        )

        return graph
```

### Adding LLM Providers

Integrate new LLM providers through LangChain:

```python
from langchain_core.language_models import BaseLLM

class CustomLLM(BaseLLM):
    """Custom LLM provider implementation."""

    def _call(self, prompt: str, stop: List[str] = None):
        """Implement LLM call logic."""
        pass

    @property
    def _llm_type(self) -> str:
        return "custom"
```

## Performance Considerations

### Parallel Execution

Multi-graph variants execute nodes in parallel:

```python
# SmartScraperMultiGraph processes multiple URLs concurrently
graph = SmartScraperMultiGraph(
    prompt="Extract data",
    source=["url1", "url2", "url3"],  # Processed in parallel
    config=config
)
```

### Caching

- LLM responses can be cached
- Parsed documents can be reused
- Browser sessions can be maintained

### Token Management

- Content is chunked to fit LLM context windows
- Token counting prevents API errors
- Streaming for large responses

## Security Considerations

1. **Input Validation**: All URLs and prompts are validated
2. **Sandboxing**: Browser instances run in isolated contexts
3. **API Key Management**: Keys loaded from environment variables
4. **Rate Limiting**: Configurable rate limits prevent abuse
5. **Proxy Support**: Rotate proxies to avoid IP blocking

## Testing Architecture

```
tests/
├── graphs/          # Graph integration tests
├── nodes/           # Node unit tests
├── conftest.py      # Shared fixtures
└── ...
```

- Unit tests for individual nodes
- Integration tests for complete graphs
- Mock LLM responses for deterministic testing

## Future Architecture Considerations

- **Streaming**: Support for streaming LLM responses
- **Distributed**: Scale across multiple machines
- **Observability**: Enhanced logging and metrics
- **Plugin System**: Dynamic node/graph loading
- **Graph Optimization**: Automatic graph simplification

---

For more details, see:
- [Development Guide](DEVELOPMENT.md)
- [Contributing Guidelines](CONTRIBUTING.md)
- [API Documentation](https://scrapegraph-ai.readthedocs.io/)
