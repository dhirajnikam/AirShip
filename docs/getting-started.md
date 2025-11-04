# Getting Started with AirShip

This guide will help you integrate AirShip into your Flutter application and deploy your first over-the-air update.

## Prerequisites

- Flutter 3.0+
- Dart 3.0+
- An AirShip account (sign up at [dashboard.airship.dev](https://dashboard.airship.dev))

## Step 1: Install the SDK

Add AirShip to your Flutter project's `pubspec.yaml`:

```yaml
dependencies:
  airship_flutter: ^1.0.0
```

Run:

```bash
flutter pub get
```

## Step 2: Initialize AirShip

In your `main.dart`, initialize AirShip before running your app:

```dart
import 'package:flutter/material.dart';
import 'package:airship_flutter/airship_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize AirShip
  await AirShip.initialize(
    apiKey: 'your_api_key',
    appId: 'your_app_id',
    updateStrategy: UpdateStrategy.onNextLaunch,
  );

  runApp(MyApp());
}
```

To get your API key and App ID:

1. Go to [dashboard.airship.dev](https://dashboard.airship.dev)
2. Create a new app
3. Copy the API key and App ID

## Step 3: Install the CLI

Install the AirShip CLI globally:

```bash
dart pub global activate airship_cli
```

Verify installation:

```bash
airship --version
```

## Step 4: Login to AirShip

Login using your API key:

```bash
airship login
```

You'll be prompted to enter your API key.

## Step 5: Initialize Your Project

In your Flutter project directory:

```bash
airship init
```

This creates a `.airship.yaml` configuration file.

## Step 6: Build Your App

Build your Flutter app for release:

```bash
# For Android
flutter build apk --release

# For iOS
flutter build ios --release
```

## Step 7: Upload Your First Release

Upload your build to AirShip:

```bash
airship build upload --version 1.0.0 --release-notes "Initial release"
```

## Step 8: Deploy to Production

Deploy your release:

```bash
airship deploy --version 1.0.0 --env production
```

## Step 9: Test Updates

Now test the update flow:

1. Make a change to your app
2. Increment the version to 1.0.1 in `pubspec.yaml`
3. Build again: `flutter build apk --release`
4. Upload: `airship build upload --version 1.0.1 --release-notes "Bug fixes"`
5. Deploy: `airship deploy --version 1.0.1 --env production`
6. Open your app (running version 1.0.0)
7. The app will detect and download the update
8. Restart the app to apply the update

## Update Strategies

### On Next Launch (Recommended)

```dart
updateStrategy: UpdateStrategy.onNextLaunch
```

- Checks for updates on app launch
- Downloads in background
- Installs on next app restart
- Non-disruptive to users

### Immediate

```dart
updateStrategy: UpdateStrategy.immediate
```

- Checks and installs immediately
- May disrupt user experience
- Good for critical bug fixes

### Manual

```dart
updateStrategy: UpdateStrategy.manual
```

- Only checks when explicitly called
- Gives you full control
- Good for apps with update prompts

## Configuration Options

Customize AirShip behavior:

```dart
await AirShip.initialize(
  apiKey: 'your_api_key',
  appId: 'your_app_id',
  updateStrategy: UpdateStrategy.onNextLaunch,
  config: AirShipConfig(
    checkFrequency: Duration(hours: 6),   // How often to check
    autoDownload: true,                    // Auto-download updates
    wifiOnly: true,                        // Only on WiFi
    showProgressIndicator: true,           // Show download progress
    environment: 'production',             // Environment (staging/production)
    debug: true,                           // Enable debug logging
  ),
);
```

## Manual Update Checks

For more control, manually check for updates:

```dart
// Check for updates
final updateInfo = await AirShip.checkForUpdate();

if (updateInfo.isAvailable) {
  print('New version: ${updateInfo.version}');
  print('Size: ${updateInfo.size} bytes');
  print('Release notes: ${updateInfo.releaseNotes}');

  // Download and install
  await AirShip.downloadAndInstallUpdate(
    onProgress: (progress) {
      print('Download progress: $progress%');
    },
  );

  // Restart to apply
  await AirShip.restartApp();
}
```

## Best Practices

1. **Test in Staging First**
   ```bash
   airship build upload --version 1.0.1 --env staging
   airship deploy --version 1.0.1 --env staging
   ```

2. **Use Gradual Rollouts**
   ```bash
   airship deploy --version 1.0.1 --rollout 10  # 10% of users
   # Monitor, then increase
   airship deploy --version 1.0.1 --rollout 100
   ```

3. **Write Clear Release Notes**
   ```bash
   airship build upload --version 1.0.1 \
     --release-notes "Fixed login bug, improved performance"
   ```

4. **Monitor Analytics**
   ```bash
   airship analytics --version 1.0.1 --days 7
   ```

5. **Keep Rollback Option Ready**
   ```bash
   airship rollback --version 1.0.0
   ```

## Troubleshooting

### SDK not initializing?
- Check API key is correct
- Verify internet connection
- Enable debug mode: `config: AirShipConfig(debug: true)`

### Updates not detected?
- Verify version numbers are incrementing
- Check deployment status: `airship releases list`
- Review logs with debug enabled

### Build upload fails?
- Ensure build file exists
- Check file size (< 100MB)
- Verify network connection

## Next Steps

- Read the [SDK Documentation](../packages/airship_flutter/README.md)
- Learn about [CLI Commands](../packages/airship_cli/README.md)
- Set up [CI/CD Integration](#ci-cd-integration)
- Explore [Advanced Features](#advanced-features)

## CI/CD Integration

### GitHub Actions

```yaml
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

      - name: Build APK
        run: flutter build apk --release

      - name: Install AirShip CLI
        run: dart pub global activate airship_cli

      - name: Deploy
        env:
          AIRSHIP_API_KEY: ${{ secrets.AIRSHIP_API_KEY }}
        run: |
          VERSION=${GITHUB_REF#refs/tags/v}
          airship build upload --version $VERSION
          airship deploy --version $VERSION --env production
```

## Support

- 📧 Email: support@airship.dev
- 💬 Discord: [Join community](https://discord.gg/airship)
- 📚 Docs: [docs.airship.dev](https://docs.airship.dev)
- 🐛 Issues: [GitHub](https://github.com/yourusername/airship/issues)

---

**Happy shipping!** 🚀
