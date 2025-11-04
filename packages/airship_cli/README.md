# AirShip CLI

**Ship updates through the air** 🚀

Command-line tool for managing AirShip releases and deployments.

## Installation

Install globally using pub:

```bash
dart pub global activate airship_cli
```

Or from source:

```bash
git clone https://github.com/yourusername/airship.git
cd airship/packages/airship_cli
dart pub global activate --source path .
```

## Quick Start

### 1. Login

```bash
airship login
```

You'll be prompted for your API key from the [AirShip dashboard](https://dashboard.airship.dev).

### 2. Initialize Your Project

```bash
airship init
```

This creates a `.airship.yaml` configuration file in your project.

### 3. Build and Upload

```bash
airship build upload --version 1.0.1
```

### 4. Deploy

```bash
airship deploy --version 1.0.1 --env production
```

## Commands

### `airship login`

Authenticate with AirShip using your API key.

```bash
airship login
```

Options:
- `--api-key` - API key (optional, will prompt if not provided)

### `airship logout`

Remove stored credentials.

```bash
airship logout
```

### `airship init`

Initialize AirShip configuration in the current project.

```bash
airship init
```

Creates `.airship.yaml` with your project settings.

### `airship build upload`

Upload a new build to AirShip.

```bash
airship build upload --version 1.0.1 [options]
```

Options:
- `--version` - Version number (required)
- `--build-number` - Build number (auto-incremented if not provided)
- `--platform` - Platform (android, ios, or both) [default: both]
- `--release-notes` - Release notes
- `--env` - Environment (staging, production) [default: staging]

### `airship releases list`

List all releases for your app.

```bash
airship releases list [options]
```

Options:
- `--limit` - Number of releases to show [default: 10]
- `--env` - Environment filter (staging, production, all) [default: all]

### `airship releases info`

Get detailed information about a specific release.

```bash
airship releases info --version 1.0.1
```

### `airship deploy`

Deploy a release to users.

```bash
airship deploy --version 1.0.1 [options]
```

Options:
- `--version` - Version to deploy (required)
- `--env` - Environment (staging, production) [default: production]
- `--rollout` - Percentage of users (1-100) [default: 100]

### `airship rollback`

Rollback to a previous version.

```bash
airship rollback --version 1.0.0
```

Options:
- `--version` - Version to rollback to (required)
- `--env` - Environment [default: production]

### `airship apps list`

List all your registered apps.

```bash
airship apps list
```

### `airship apps create`

Register a new app.

```bash
airship apps create --name "My App" --package-name com.example.app
```

Options:
- `--name` - App name (required)
- `--package-name` - Package name (required)
- `--platform` - Platform (android, ios, both) [default: both]

### `airship analytics`

View analytics for your releases.

```bash
airship analytics --version 1.0.1 [options]
```

Options:
- `--version` - Specific version (optional)
- `--days` - Number of days to show [default: 7]

## Configuration File

The `.airship.yaml` file stores your project configuration:

```yaml
app_id: your-app-id
app_name: My Flutter App
package_name: com.example.myapp
platform: both

# Optional settings
environments:
  staging:
    api_endpoint: https://staging-api.airship.dev
  production:
    api_endpoint: https://api.airship.dev

# Build settings
build:
  android:
    build_command: flutter build apk --release
    artifact_path: build/app/outputs/flutter-apk/app-release.apk
  ios:
    build_command: flutter build ios --release
    artifact_path: build/ios/iphoneos/Runner.app
```

## Environment Variables

- `AIRSHIP_API_KEY` - API key (alternative to `airship login`)
- `AIRSHIP_API_ENDPOINT` - Custom API endpoint
- `AIRSHIP_DEBUG` - Enable debug logging

## Examples

### Deploy a Bug Fix

```bash
# Build and upload
airship build upload --version 1.0.1 --release-notes "Fixed critical bug"

# Deploy immediately to production
airship deploy --version 1.0.1 --env production
```

### Gradual Rollout

```bash
# Deploy to 10% of users first
airship deploy --version 1.0.1 --rollout 10

# If all looks good, increase to 50%
airship deploy --version 1.0.1 --rollout 50

# Finally, roll out to everyone
airship deploy --version 1.0.1 --rollout 100
```

### Rollback a Bad Release

```bash
# Rollback to previous stable version
airship rollback --version 1.0.0
```

### CI/CD Integration

```yaml
# GitHub Actions example
name: Deploy to AirShip

on:
  push:
    tags:
      - 'v*'

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - uses: subosito/flutter-action@v2

      - name: Install AirShip CLI
        run: dart pub global activate airship_cli

      - name: Build and Deploy
        env:
          AIRSHIP_API_KEY: ${{ secrets.AIRSHIP_API_KEY }}
        run: |
          VERSION=${GITHUB_REF#refs/tags/v}
          airship build upload --version $VERSION
          airship deploy --version $VERSION --env production
```

## Best Practices

1. **Test in Staging First**: Always deploy to staging before production
2. **Use Gradual Rollouts**: Start with small percentage for new features
3. **Write Clear Release Notes**: Help users understand what changed
4. **Version Naming**: Use semantic versioning (MAJOR.MINOR.PATCH)
5. **Monitor Analytics**: Watch success rates after deployment
6. **Keep Backups**: Always keep previous versions for quick rollback

## Troubleshooting

### Authentication Errors

```bash
# Re-login with new API key
airship logout
airship login
```

### Upload Failures

```bash
# Enable debug mode
export AIRSHIP_DEBUG=true
airship build upload --version 1.0.1
```

### Configuration Issues

```bash
# Reinitialize project
rm .airship.yaml
airship init
```

## Support

- 📧 Email: support@airship.dev
- 💬 Discord: [Join our community](https://discord.gg/airship)
- 📚 Docs: [docs.airship.dev](https://docs.airship.dev)
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/airship/issues)

## License

MIT License - see [LICENSE](../../LICENSE) file for details.

---

Made with ❤️ by the AirShip team
