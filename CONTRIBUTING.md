# Contributing to AirShip

Thank you for your interest in contributing to AirShip! We welcome contributions from the community.

## Code of Conduct

Please be respectful and professional in all interactions. We're building a welcoming community.

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/yourusername/airship/issues)
2. If not, create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - Flutter/Dart version
   - Platform (iOS/Android/Web)
   - Code samples if applicable

### Suggesting Features

1. Check existing feature requests
2. Create a new issue with the `enhancement` label
3. Clearly describe the feature and use case
4. Explain why this feature would be useful

### Pull Requests

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Make your changes
4. Write or update tests
5. Run tests: `melos test`
6. Format code: `melos format`
7. Commit with clear message: `git commit -m "feat: add amazing feature"`
8. Push to your fork: `git push origin feature/my-feature`
9. Open a Pull Request

### Commit Message Format

We follow conventional commits:

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `style:` Code style changes (formatting)
- `refactor:` Code refactoring
- `test:` Test additions or changes
- `chore:` Build process or auxiliary tool changes

### Development Setup

See the [README.md](README.md) for detailed setup instructions.

### Testing

- Write tests for new features
- Ensure all tests pass before submitting PR
- Aim for >80% code coverage

### Documentation

- Update README.md if needed
- Add inline code comments for complex logic
- Update API documentation
- Add examples for new features

## Project Structure

```
packages/airship_flutter/  - Client SDK
packages/airship_cli/      - CLI tool
backend/                   - Backend service
dashboard/                 - Web dashboard
examples/                  - Example apps
docs/                      - Documentation
```

## Questions?

Join our [Discord](https://discord.gg/airship) or open a discussion on GitHub.

Thank you for contributing! 🚀
