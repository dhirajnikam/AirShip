# AirShip Demo App

A Flutter application demonstrating AirShip integration for over-the-air updates.

## Getting Started

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure AirShip

Edit `lib/main.dart` and replace the placeholder values:

```dart
await AirShip.initialize(
  apiKey: 'your_api_key_here',  // Get from dashboard
  appId: 'your_app_id_here',    // Get from dashboard
  updateStrategy: UpdateStrategy.onNextLaunch,
);
```

### 3. Run the App

```bash
flutter run
```

## Features Demonstrated

- ✅ AirShip initialization
- ✅ Manual update checking
- ✅ Update download with progress
- ✅ Update installation
- ✅ Version display
- ✅ Update dialogs
- ✅ Error handling

## Usage

1. Launch the app
2. The app will automatically check for updates on startup (based on strategy)
3. Click "Check for Updates" to manually check
4. If an update is available, a dialog will appear
5. Click "Update" to download and install
6. Restart the app to apply the update

## Testing Updates

To test the update flow:

1. Build and run version 1.0.0
2. Use the CLI to upload version 1.0.1:
   ```bash
   airship build upload --version 1.0.1
   airship deploy --version 1.0.1
   ```
3. In the app, click "Check for Updates"
4. Follow the prompts to download and install

## Update Strategies

### On Next Launch (Recommended)
```dart
updateStrategy: UpdateStrategy.onNextLaunch
```
Downloads in background, installs on next launch.

### Immediate
```dart
updateStrategy: UpdateStrategy.immediate
```
Downloads and installs immediately when detected.

### Manual
```dart
updateStrategy: UpdateStrategy.manual
```
Only checks/installs when user triggers it.

## Configuration Options

```dart
await AirShip.initialize(
  apiKey: 'your_api_key',
  appId: 'your_app_id',
  updateStrategy: UpdateStrategy.onNextLaunch,
  config: const AirShipConfig(
    debug: true,                          // Enable debug logging
    autoDownload: true,                   // Auto-download updates
    wifiOnly: false,                      // Only on WiFi
    checkFrequency: Duration(hours: 6),   // Check frequency
    environment: 'production',            // Environment
  ),
);
```

## Troubleshooting

### Updates not detected?
- Verify API key and App ID are correct
- Check that a newer version is deployed
- Enable debug mode to see logs

### App crashes after update?
- Use `AirShip.rollback()` to revert
- Check release logs in dashboard

## Learn More

- [AirShip Documentation](https://docs.airship.dev)
- [Flutter Documentation](https://flutter.dev/docs)
