# AirShip Flutter SDK

**Ship updates through the air** 🚀

The official Flutter SDK for AirShip - an auto-update solution that enables you to push updates to your Flutter apps without going through app store review.

## Features

- ✅ Automatic update detection
- ✅ Background downloading
- ✅ Hot updates (no app restart required)
- ✅ Rollback support
- ✅ Configurable update strategies
- ✅ Progress tracking
- ✅ Offline support
- ✅ Integrity verification
- ✅ Secure (code signing & encryption)

## Installation

Add AirShip to your `pubspec.yaml`:

```yaml
dependencies:
  airship_flutter: ^1.0.0
```

Run:

```bash
flutter pub get
```

## Quick Start

### 1. Initialize AirShip

Initialize AirShip in your `main()` function before running the app:

```dart
import 'package:flutter/material.dart';
import 'package:airship_flutter/airship_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AirShip.initialize(
    apiKey: 'your_api_key',
    appId: 'your_app_id',
    updateStrategy: UpdateStrategy.onNextLaunch,
  );

  runApp(MyApp());
}
```

### 2. Check for Updates

#### Automatic Updates (Recommended)

With `UpdateStrategy.onNextLaunch` (default), AirShip automatically checks for updates when the app starts and installs them on the next launch.

#### Manual Updates

For more control, use `UpdateStrategy.manual`:

```dart
// Check if update is available
final updateInfo = await AirShip.checkForUpdate();

if (updateInfo.isAvailable) {
  print('New version available: ${updateInfo.version}');

  // Download and install
  await AirShip.downloadAndInstallUpdate(
    onProgress: (progress) {
      print('Download progress: $progress%');
    },
  );

  // Restart app to apply update
  await AirShip.restartApp();
}
```

#### Update on Next Launch

Check for updates but install on next app launch:

```dart
await AirShip.checkForUpdate();

// Update will be installed automatically on next launch
```

### 3. Update Strategies

```dart
// Install immediately when detected
UpdateStrategy.immediate

// Download now, install on next launch (recommended)
UpdateStrategy.onNextLaunch

// Only check when manually triggered
UpdateStrategy.manual
```

## Configuration

### Basic Configuration

```dart
await AirShip.initialize(
  apiKey: 'your_api_key',
  appId: 'your_app_id',
  updateStrategy: UpdateStrategy.onNextLaunch,
);
```

### Advanced Configuration

```dart
await AirShip.initialize(
  apiKey: 'your_api_key',
  appId: 'your_app_id',
  updateStrategy: UpdateStrategy.onNextLaunch,
  config: AirShipConfig(
    checkFrequency: Duration(hours: 6),
    autoDownload: true,
    wifiOnly: true,
    showProgressIndicator: true,
    environment: 'production',
  ),
);
```

## API Reference

### AirShip

Main class for interacting with AirShip.

#### `initialize()`

Initialize AirShip SDK.

```dart
await AirShip.initialize(
  apiKey: String,
  appId: String,
  updateStrategy: UpdateStrategy,
  config: AirShipConfig? // optional
);
```

#### `checkForUpdate()`

Check if an update is available.

```dart
UpdateInfo updateInfo = await AirShip.checkForUpdate();
```

Returns `UpdateInfo` with:
- `isAvailable: bool` - Whether update is available
- `version: String` - New version number
- `buildNumber: int` - New build number
- `size: int` - Update size in bytes
- `releaseNotes: String` - Release notes
- `mandatory: bool` - Whether update is required

#### `downloadAndInstallUpdate()`

Download and install an available update.

```dart
await AirShip.downloadAndInstallUpdate(
  onProgress: (double progress) {
    // progress: 0.0 to 100.0
  },
);
```

#### `restartApp()`

Restart the app to apply updates.

```dart
await AirShip.restartApp();
```

#### `getCurrentVersion()`

Get current app version.

```dart
String version = await AirShip.getCurrentVersion();
```

#### `rollback()`

Rollback to previous version.

```dart
await AirShip.rollback();
```

## Update Strategies

### Immediate

Updates are downloaded and installed immediately when detected.

```dart
UpdateStrategy.immediate
```

**Use case**: Critical bug fixes that need immediate deployment.

### On Next Launch

Updates are downloaded in background and installed on next app launch.

```dart
UpdateStrategy.onNextLaunch
```

**Use case**: Most apps (recommended). Non-disruptive updates.

### Manual

Updates are only checked and installed when manually triggered.

```dart
UpdateStrategy.manual
```

**Use case**: Apps that need user consent before updating.

## Examples

### Show Update Dialog

```dart
final updateInfo = await AirShip.checkForUpdate();

if (updateInfo.isAvailable) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Update Available'),
      content: Text(
        'Version ${updateInfo.version} is available.\n\n'
        '${updateInfo.releaseNotes}'
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Later'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            await AirShip.downloadAndInstallUpdate();
            await AirShip.restartApp();
          },
          child: Text('Update'),
        ),
      ],
    ),
  );
}
```

### Progress Indicator

```dart
double _progress = 0.0;

await AirShip.downloadAndInstallUpdate(
  onProgress: (progress) {
    setState(() {
      _progress = progress;
    });
  },
);

// In your build method:
LinearProgressIndicator(value: _progress / 100)
```

### Mandatory Updates

```dart
final updateInfo = await AirShip.checkForUpdate();

if (updateInfo.isAvailable && updateInfo.mandatory) {
  // Block app usage until updated
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text('Required Update'),
      content: Text('Please update to continue using the app.'),
      actions: [
        ElevatedButton(
          onPressed: () async {
            await AirShip.downloadAndInstallUpdate();
            await AirShip.restartApp();
          },
          child: Text('Update Now'),
        ),
      ],
    ),
  );
}
```

## Error Handling

```dart
try {
  await AirShip.downloadAndInstallUpdate();
} on AirShipException catch (e) {
  switch (e.code) {
    case AirShipErrorCode.networkError:
      print('Network error: ${e.message}');
      break;
    case AirShipErrorCode.downloadFailed:
      print('Download failed: ${e.message}');
      break;
    case AirShipErrorCode.installationFailed:
      print('Installation failed: ${e.message}');
      break;
    case AirShipErrorCode.verificationFailed:
      print('Verification failed: ${e.message}');
      break;
    default:
      print('Error: ${e.message}');
  }
}
```

## Best Practices

1. **Initialize Early**: Call `AirShip.initialize()` in `main()` before `runApp()`
2. **Use OnNextLaunch**: Most apps should use `UpdateStrategy.onNextLaunch`
3. **Handle Errors**: Always wrap update calls in try-catch blocks
4. **Show Progress**: Keep users informed during downloads
5. **Test Thoroughly**: Test updates in staging before production
6. **Respect User Data**: Use `wifiOnly: true` for large updates
7. **Gradual Rollouts**: Use dashboard to roll out to small percentage first

## Platform-Specific Notes

### iOS

- Minimum iOS version: 12.0
- Complies with App Store guidelines
- Only updates assets and resources, not native code

### Android

- Minimum Android version: 5.0 (API 21)
- Requires INTERNET permission (automatically added)
- Works with Android App Bundle (AAB)

## Troubleshooting

### Updates not working?

1. Check API key is correct
2. Verify app ID matches dashboard
3. Ensure internet connection
4. Check version numbers are incremented
5. Review logs: `AirShip.setLogLevel(LogLevel.debug)`

### App crashes after update?

1. Rollback: `await AirShip.rollback()`
2. Check release logs in dashboard
3. Test updates in staging environment

## FAQ

**Q: Does AirShip work with TestFlight/Beta releases?**
A: Yes, you can use different environments for staging and production.

**Q: How large can updates be?**
A: Updates can be up to 50MB. Larger updates should go through app stores.

**Q: Does it work offline?**
A: The app works offline, but updates require internet connection.

**Q: Is it secure?**
A: Yes, all updates are cryptographically signed and verified.

**Q: Does it comply with app store policies?**
A: Yes, AirShip is designed to comply with Apple and Google policies.

## Support

- 📧 Email: support@airship.dev
- 💬 Discord: [Join our community](https://discord.gg/airship)
- 📚 Docs: [docs.airship.dev](https://docs.airship.dev)
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/airship/issues)

## License

MIT License - see [LICENSE](../../LICENSE) file for details.

---

Made with ❤️ by the AirShip team
