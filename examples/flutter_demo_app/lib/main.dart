import 'package:flutter/material.dart';
import 'package:airship_flutter/airship_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize AirShip
  // Replace with your actual API key and App ID
  await AirShip.initialize(
    apiKey: 'your_api_key_here',
    appId: 'your_app_id_here',
    updateStrategy: UpdateStrategy.onNextLaunch,
    config: const AirShipConfig(
      debug: true,
      autoDownload: true,
      checkFrequency: Duration(hours: 1),
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AirShip Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _currentVersion = 'Loading...';
  UpdateInfo? _updateInfo;
  bool _checkingForUpdates = false;
  double _downloadProgress = 0;

  @override
  void initState() {
    super.initState();
    _loadCurrentVersion();
  }

  Future<void> _loadCurrentVersion() async {
    try {
      final version = await AirShip.getCurrentVersion();
      final buildNumber = await AirShip.getCurrentBuildNumber();
      setState(() {
        _currentVersion = '$version ($buildNumber)';
      });
    } catch (e) {
      setState(() {
        _currentVersion = 'Error: $e';
      });
    }
  }

  Future<void> _checkForUpdates() async {
    setState(() {
      _checkingForUpdates = true;
      _updateInfo = null;
    });

    try {
      final updateInfo = await AirShip.checkForUpdate();

      setState(() {
        _updateInfo = updateInfo;
        _checkingForUpdates = false;
      });

      if (updateInfo.isAvailable) {
        _showUpdateDialog(updateInfo);
      } else {
        _showSnackBar('You are on the latest version!');
      }
    } catch (e) {
      setState(() {
        _checkingForUpdates = false;
      });
      _showSnackBar('Error checking for updates: $e');
    }
  }

  void _showUpdateDialog(UpdateInfo updateInfo) {
    showDialog(
      context: context,
      barrierDismissible: !updateInfo.mandatory,
      builder: (context) => AlertDialog(
        title: Text(updateInfo.mandatory ? 'Required Update' : 'Update Available'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version ${updateInfo.version} (${updateInfo.buildNumber})',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (updateInfo.releaseNotes != null)
              Text(updateInfo.releaseNotes!),
            const SizedBox(height: 8),
            Text(
              'Size: ${_formatBytes(updateInfo.size ?? 0)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (!updateInfo.mandatory)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _downloadAndInstallUpdate();
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadAndInstallUpdate() async {
    setState(() {
      _downloadProgress = 0;
    });

    try {
      await AirShip.downloadAndInstallUpdate(
        onProgress: (progress) {
          setState(() {
            _downloadProgress = progress;
          });
        },
      );

      _showSnackBar('Update downloaded! Restart app to apply.');

      // Show restart dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Update Ready'),
          content: const Text('The update has been downloaded. Restart the app to apply it.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
            ElevatedButton(
              onPressed: () async {
                await AirShip.restartApp();
              },
              child: const Text('Restart Now'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showSnackBar('Update failed: $e');
    } finally {
      setState(() {
        _downloadProgress = 0;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('AirShip Demo'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.flight_takeoff,
                size: 100,
                color: Colors.blue,
              ),
              const SizedBox(height: 32),
              const Text(
                'AirShip Updates',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ship updates through the air',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Current Version',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentVersion,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_downloadProgress > 0)
                Column(
                  children: [
                    LinearProgressIndicator(
                      value: _downloadProgress / 100,
                    ),
                    const SizedBox(height: 8),
                    Text('Downloading: ${_downloadProgress.toStringAsFixed(0)}%'),
                    const SizedBox(height: 24),
                  ],
                ),
              ElevatedButton.icon(
                onPressed: _checkingForUpdates ? null : _checkForUpdates,
                icon: _checkingForUpdates
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                label: Text(_checkingForUpdates
                    ? 'Checking...'
                    : 'Check for Updates'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
              if (_updateInfo != null && _updateInfo!.isAvailable)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.info, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Update ${_updateInfo!.version} is available!',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
