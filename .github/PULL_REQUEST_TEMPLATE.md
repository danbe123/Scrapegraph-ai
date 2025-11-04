# Description

<!-- Provide a clear and concise description of your changes -->

## Type of Change

<!-- Mark the relevant option with an "x" -->

- [ ] Bug fix (non-breaking change which fixes an issue)
- [ ] New feature (non-breaking change which adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to not work as expected)
- [ ] Documentation update
- [ ] Code refactoring
- [ ] Performance improvement
- [ ] Test improvements
- [ ] CI/CD improvements
- [ ] Dependency updates

## Related Issues

<!-- Link to related issues using keywords: Fixes #123, Closes #456, Relates to #789 -->

Fixes #

## Changes Made

<!-- Provide a detailed list of changes -->

-
-
-

## Screenshots / Examples

<!-- If applicable, add screenshots or code examples to demonstrate your changes -->

```python
# Example usage (if applicable)

```

## Testing

### Test Environment

- **Python Version**:
- **Operating System**:
- **LLM Provider Used**:

### Testing Performed

<!-- Describe the tests you ran and their results -->

- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] Manual testing completed
- [ ] All existing tests pass locally
- [ ] Tested with different LLM providers (specify which ones)

### Test Coverage

<!-- If applicable, provide test coverage statistics -->

```
Coverage: XX%
New lines covered: XX/XX
```

## Checklist

<!-- Mark items with an "x" as you complete them -->

### Code Quality

- [ ] My code follows the project's style guidelines (PEP 8, Google Style)
- [ ] I have performed a self-review of my own code
- [ ] I have commented my code, particularly in hard-to-understand areas
- [ ] My code passes all linting checks (ruff, black, isort, pylint)
- [ ] My code passes type checking (mypy)
- [ ] I have removed any debug code, print statements, or commented-out code

### Documentation

- [ ] I have updated relevant documentation
- [ ] I have added/updated docstrings for new/modified functions and classes
- [ ] I have updated the README.md if necessary
- [ ] I have added examples for new features
- [ ] I have updated type hints

### Testing

- [ ] I have added tests that prove my fix is effective or that my feature works
- [ ] New and existing unit tests pass locally with my changes
- [ ] I have tested with at least one LLM provider
- [ ] I have tested edge cases and error handling

### Git Best Practices

- [ ] My commits follow conventional commit format
- [ ] I have rebased my branch on the latest `pre/beta` branch
- [ ] There are no merge conflicts
- [ ] I have squashed unnecessary commits

### Other

- [ ] This PR targets the correct branch (`pre/beta` for new features/fixes)
- [ ] I have checked that my changes don't introduce any security issues
- [ ] I have considered backward compatibility
- [ ] Breaking changes are clearly documented

## Performance Impact

<!-- If applicable, describe any performance implications -->

- [ ] No performance impact
- [ ] Performance improvement (describe below)
- [ ] Potential performance regression (describe and justify below)

<!-- Details: -->

## Breaking Changes

<!-- If this is a breaking change, describe what breaks and how users should migrate -->

N/A

<!-- OR describe breaking changes:
- Breaking change 1
- Migration guide: ...
-->

## Dependencies

<!-- List any new dependencies added or updated -->

- [ ] No new dependencies
- [ ] New dependencies added (list below with justification)

<!--
- dependency-name==version: Reason for adding
-->

## Deployment Notes

<!-- Any special instructions for deployment or configuration changes -->

N/A

<!-- OR describe deployment steps: -->

## Additional Context

<!-- Add any other context about the PR here -->

## Reviewer Notes

<!-- Any specific areas you'd like reviewers to focus on? -->

---

## For Maintainers

<!-- Maintainers will fill this section during review -->

### Review Checklist

- [ ] Code quality is acceptable
- [ ] Tests are comprehensive
- [ ] Documentation is clear and complete
- [ ] No security concerns
- [ ] Performance is acceptable
- [ ] Breaking changes are properly documented
- [ ] CI/CD passes

### Merge Strategy

- [ ] Squash and merge
- [ ] Merge commit
- [ ] Rebase and merge
