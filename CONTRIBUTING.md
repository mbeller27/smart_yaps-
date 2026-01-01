# Contributing to SmartYaps

First off, thank you for considering contributing to SmartYaps! 🎉

## 🤝 Code of Conduct

This project and everyone participating in it is governed by our commitment to fostering an open and welcoming environment. Be respectful, constructive, and kind.

## 🐛 How to Report Bugs

**Before submitting a bug report:**
- Check existing [GitHub Issues](https://github.com/yourusername/smart_yaps/issues)
- Ensure you're using the latest version
- Verify it's reproducible

**When submitting a bug report, include:**
- **Title**: Clear, descriptive summary
- **Description**: Detailed steps to reproduce
- **Environment**:
  - OS (Windows/Linux/Mac)
  - Docker version
  - GPU model (if applicable)
  - Flutter version
- **Logs**: Relevant error messages or logs
- **Expected vs Actual**: What should happen vs what actually happens

**Example:**
```markdown
## Bug: Whisper transcription fails on audio > 60s

**Environment:**
- OS: Windows 11  
- Docker: 24.0.5
- GPU: NVIDIA RTX 3050 6GB
- Flutter: 3.16.0

**Steps to Reproduce:**
1. Record audio longer than 60 seconds
2. Tap Analyze in Mode 1
3. Error appears: "Transcription failed"

**Expected:** Transcription completes successfully
**Actual:** Error after ~30 seconds

**Logs:**
```
psc_backend | Error in transcribe: timeout
```
```

## 💡 Feature Requests

We welcome feature suggestions! Please:

1. Check if it's already requested in [Issues](https://github.com/yourusername/smart_yaps/issues)
2. Open a new issue with:
   - Clear title
   - Use case / problem it solves
   - Proposed solution (optional)
   - Alternative solutions considered

## 🔧 Contributing Code

### Getting Started

1. **Fork the repository**
   ```bash
   # Click "Fork" on GitHub
   git clone https://github.com/YOUR_USERNAME/smart_yaps
   cd smart_yaps
   ```

2. **Create a branch**
   ```bash
   git checkout -b feature/amazing-feature
   # or
   git checkout -b fix/bug-description
   ```

3. **Make your changes**
   - Write clean, readable code
   - Follow existing code style
   - Add comments for complex logic

4. **Test your changes**
   ```bash
   # Test backend
   docker-compose up -d
   docker-compose logs backend
   
   # Test Flutter app
   flutter test
   flutter run
   ```

5. **Commit your changes**
   ```bash
   git add .
   git commit -m "feat: Add amazing feature"
   ```

6. **Push to your fork**
   ```bash
   git push origin feature/amazing-feature
   ```

7. **Open a Pull Request**
   - Go to original repository on GitHub
   - Click "New Pull Request"
   - Select your fork and branch
   - Describe your changes

### Commit Message Guidelines

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: Add new feature
fix: Fix bug description
docs: Update documentation
style: Format code, no logic change
refactor: Refactor code structure
test: Add or update tests
chore: Update dependencies, configs
```

**Examples:**
```
feat: Add export to PDF functionality
fix: Resolve GPU memory leak in Whisper
docs: Update README with troubleshooting section
refactor: Extract LLM logic into service class
```

### Code Style

**Python (Backend):**
- Follow [PEP 8](https://peps.python.org/pep-0008/)
- Use type hints
- Maximum line length: 100 characters
- Use meaningful variable names

**Dart (Flutter):**
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Use `flutter format` before committing
- Prefer `final` over `var` when possible

**General:**
- Write self-documenting code
- Add comments for "why", not "what"
- Keep functions small and focused
- Use descriptive names

### Testing

**Before submitting PR:**
- [ ] Code builds successfully
- [ ] No linting errors
- [ ] Manually tested feature/fix
- [ ] Existing features still work
- [ ]Docker containers start correctly

**Optional (appreciated):**
- Unit tests for new functions
- Integration tests for API endpoints

## 📝 Documentation

**When to update docs:**
- New features → Update README
- Configuration changes → Update docs/CONFIGURATION.md
- Bug fixes → Update CHANGELOG.md
- API changes → Update docs/API.md

**Documentation style:**
- Clear, concise language
- Include code examples
- Add screenshots if helpful

## 🔍 Code Review Process

1. **Automated checks**: CI/CD runs linting, tests
2. **Manual review**: Maintainer reviews code
3. **Feedback**: Address comments, make changes
4. **Approval**: Once approved, PR will be merged
5. **Thank you!**: You're now a contributor! 🎉

**Review timeline:**
- Simple fixes: 1-3 days
- New features: 3-7 days
- Complex changes: Case by case

## 🎯 Areas to Contribute

**Good first issues:**
- Documentation improvements
- UI/UX enhancements
- Bug fixes
- Test coverage

**Advanced contributions:**
- Performance optimizations
- New AI models integration
- Mode 3 (Face Mode) implementation
- Multi-language support

**Check:** [Issues labeled "good first issue"](https://github.com/yourusername/smart_yaps/labels/good%20first%20issue)

## ❓ Questions?

- **General questions**: [GitHub Discussions](https://github.com/yourusername/smart_yaps/discussions)
- **Bug reports**: [GitHub Issues](https://github.com/yourusername/smart_yaps/issues)
- **Security issues**: Email maintainers privately

## 🙏 Recognition

Contributors will be:
- Listed in README.md Contributors section
- Mentioned in release notes
- Appreciated by the community!

---

**Thank you for making SmartYaps better!** 🚀
