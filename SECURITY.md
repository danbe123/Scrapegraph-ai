# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

We recommend always using the latest stable release to benefit from security patches and improvements.

## Reporting a Vulnerability

We take the security of ScrapeGraphAI seriously. If you discover a security vulnerability, please follow these guidelines:

### How to Report

**Email**: mvincig11@gmail.com

Please **do not** report security vulnerabilities through public GitHub issues, discussions, or pull requests.

### What to Include

When reporting a vulnerability, please include:

1. **Description**: Clear description of the vulnerability
2. **Impact**: Potential impact and attack scenario
3. **Reproduction**: Step-by-step instructions to reproduce the issue
4. **Proof of Concept**: Code or screenshots demonstrating the vulnerability
5. **Affected Versions**: Which versions are affected
6. **Suggested Fix**: If you have recommendations for fixing the issue

### Example Report Template

```
Subject: [SECURITY] Brief description of vulnerability

## Vulnerability Description
[Detailed description]

## Affected Components
- Component/Module: [Name]
- Versions: [Version numbers]

## Impact Assessment
[What can an attacker do with this vulnerability?]

## Reproduction Steps
1. [Step 1]
2. [Step 2]
3. [Step 3]

## Proof of Concept
[Code, screenshots, or links]

## Suggested Mitigation
[Optional: Your suggestions for fixing the issue]

## Contact Information
[Your name and contact method for follow-up questions]
```

### Response Timeline

- **Initial Response**: Within 48 hours of report submission
- **Status Update**: Within 7 days with assessment and timeline
- **Resolution**: Security patches released based on severity:
  - **Critical**: Within 7 days
  - **High**: Within 30 days
  - **Medium**: Within 90 days
  - **Low**: Next scheduled release

### Disclosure Policy

- We follow **responsible disclosure** practices
- Vulnerabilities will not be publicly disclosed until a patch is available
- We will credit reporters in security advisories (unless anonymity is requested)
- Reporters should not disclose vulnerabilities publicly before resolution

## Security Best Practices

When using ScrapeGraphAI, follow these security best practices:

### API Key Management

```python
# ❌ DON'T: Hardcode API keys
config = {
    "llm": {
        "api_key": "sk-1234567890abcdef",  # Never do this!
        "model": "openai/gpt-4"
    }
}

# ✅ DO: Use environment variables
import os
config = {
    "llm": {
        "api_key": os.getenv("OPENAI_API_KEY"),
        "model": "openai/gpt-4"
    }
}

# ✅ DO: Use .env files (and add to .gitignore)
from dotenv import load_dotenv
load_dotenv()
config = {
    "llm": {
        "api_key": os.getenv("OPENAI_API_KEY"),
        "model": "openai/gpt-4"
    }
}
```

### Input Validation

```python
# ✅ Validate URLs before scraping
from urllib.parse import urlparse

def is_valid_url(url: str) -> bool:
    try:
        result = urlparse(url)
        return all([result.scheme, result.netloc])
    except:
        return False

url = user_input
if not is_valid_url(url):
    raise ValueError("Invalid URL provided")
```

### Rate Limiting

```python
# ✅ Implement rate limiting to avoid abuse
import time

config = {
    "llm": {"model": "ollama/llama3.2"},
    "rate_limit": {"requests_per_minute": 10}  # Be respectful
}
```

### Proxy Usage

```python
# ✅ Use proxies to protect your IP
config = {
    "llm": {"model": "ollama/llama3.2"},
    "loader_kwargs": {
        "proxy": {
            "server": "http://proxy.example.com:8080"
        }
    }
}
```

### Content Filtering

```python
# ✅ Validate extracted content before use
def sanitize_output(data: dict) -> dict:
    # Implement your sanitization logic
    # Remove potentially malicious content
    return data

result = graph.run()
safe_result = sanitize_output(result)
```

## Known Security Considerations

### LLM Prompt Injection

When using user-provided prompts, be aware that malicious users might attempt prompt injection attacks:

```python
# ✅ Validate and sanitize user prompts
def sanitize_prompt(prompt: str) -> str:
    # Remove potential injection attempts
    forbidden_patterns = ["ignore previous", "disregard", "system:"]
    for pattern in forbidden_patterns:
        if pattern.lower() in prompt.lower():
            raise ValueError("Potentially malicious prompt detected")
    return prompt

user_prompt = sanitize_prompt(input("Enter your prompt: "))
```

### Web Scraping Risks

- **Malicious Content**: Scraped websites may contain malicious JavaScript or content
- **SSRF Attacks**: Be cautious with user-provided URLs (Server-Side Request Forgery)
- **Data Exposure**: Scraped data might contain sensitive information

### Dependency Security

We use GitHub's Dependabot and CodeQL to monitor dependencies for vulnerabilities:

- Automated security updates for dependencies
- Regular security audits
- Prompt patching of vulnerable dependencies

## Security Features

### Telemetry

We collect anonymous usage data, but you can opt-out:

```bash
# Disable telemetry
export SCRAPEGRAPHAI_TELEMETRY_ENABLED=false
```

For more information, see our [telemetry documentation](https://scrapegraph-ai.readthedocs.io/en/latest/scrapers/telemetry.html).

### Sandboxing

Consider running ScrapeGraphAI in isolated environments:

```dockerfile
# Use Docker for isolation
FROM python:3.10-slim
RUN pip install scrapegraphai
RUN playwright install-deps && playwright install
# Run with limited permissions
USER nobody
```

## Bug Bounty Program

We currently do not have a formal bug bounty program, but we deeply appreciate security researchers who responsibly disclose vulnerabilities. We recognize contributors in our security advisories and release notes.

## Security Updates

Security updates are announced through:

- GitHub Security Advisories
- Release notes on GitHub
- PyPI release changelogs
- Discord server announcements

Subscribe to our repository to receive notifications about security updates.

## Additional Resources

- [OWASP Web Scraping Guidelines](https://owasp.org/)
- [Python Security Best Practices](https://python.readthedocs.io/en/stable/library/security_warnings.html)
- [LangChain Security Documentation](https://python.langchain.com/docs/security)

## Contact

For security-related inquiries:
- **Email**: mvincig11@gmail.com
- **Subject Line**: `[SECURITY] Your subject here`

For general questions, use our [GitHub Discussions](https://github.com/ScrapeGraphAI/Scrapegraph-ai/discussions) or [Discord](https://discord.gg/gkxQDAjfeX).

---

Thank you for helping keep ScrapeGraphAI and our community safe!
