# 🚀 AirShip

**Ship updates through the air**

AirShip is an auto-update solution for Flutter applications that enables developers to push updates to their users without going through app store review processes. Deploy bug fixes, features, and improvements instantly while maintaining app stability and security.

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## 🌟 Features

- **Instant Updates**: Push code updates without app store approval
- **Version Management**: Comprehensive release and rollback capabilities
- **Gradual Rollouts**: Deploy to a percentage of users progressively
- **Multiple Platforms**: Support for iOS and Android
- **Secure**: Code signing, encryption, and integrity verification
- **Analytics**: Track adoption rates and update success metrics
- **Easy Integration**: Simple SDK integration in minutes
- **CLI Tool**: Powerful command-line interface for deployments
- **Web Dashboard**: Manage releases and monitor analytics

## 📦 Components

AirShip consists of four main components:

1. **Flutter SDK** (`packages/airship_flutter`) - Client-side SDK for Flutter apps
2. **CLI Tool** (`packages/airship_cli`) - Command-line tool for build management
3. **Backend Service** (`backend`) - API and infrastructure for hosting updates
4. **Web Dashboard** (`dashboard`) - Web interface for managing releases

## 🚀 Quick Start

### For Flutter Developers

#### 1. Install the SDK

Add AirShip to your `pubspec.yaml`:

```yaml
dependencies:
  airship_flutter: ^1.0.0
```

#### 2. Initialize in Your App

```dart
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

#### 3. Check for Updates

```dart
// Manual update check
final updateInfo = await AirShip.checkForUpdate();

if (updateInfo.isAvailable) {
  await AirShip.downloadAndInstallUpdate(
    onProgress: (progress) => print('Download: $progress%'),
  );
}
```

### For Release Management

#### 1. Install the CLI

```bash
dart pub global activate airship_cli
```

#### 2. Login and Configure

```bash
airship login
airship init
```

#### 3. Deploy Updates

```bash
# Build and upload your release
airship build upload --version 1.0.1

# Deploy to production
airship deploy --version 1.0.1 --env production

# Rollback if needed
airship rollback --version 1.0.0
```

## 📖 Documentation

- [Getting Started Guide](docs/getting-started.md)
- [SDK Documentation](packages/airship_flutter/README.md)
- [CLI Documentation](packages/airship_cli/README.md)
- [Backend Setup](backend/README.md)
- [Dashboard Guide](dashboard/README.md)
- [API Reference](docs/api-reference.md)
- [Security Best Practices](docs/security.md)

## 🏗️ Architecture

```
┌─────────────────┐
│  Flutter App    │
│  (Client SDK)   │
└────────┬────────┘
         │
         │ HTTPS
         │
┌────────▼────────┐      ┌──────────────┐
│   API Gateway   │◄─────│  CDN (Static)│
│   (Load Balancer)│      │  (Artifacts) │
└────────┬────────┘      └──────────────┘
         │
    ┌────┴────┐
    │         │
┌───▼───┐ ┌──▼────┐
│App    │ │Build  │
│Service│ │Service│
└───┬───┘ └──┬────┘
    │        │
┌───▼────────▼───┐
│   Database     │
│  (PostgreSQL)  │
└────────────────┘
```

## 🛠️ Development Setup

### Prerequisites

- Flutter SDK 3.0+
- Dart SDK 3.0+
- Node.js 18+ (for backend)
- PostgreSQL 14+ (for backend)
- Docker (optional, for local development)

### Repository Structure

```
airship/
├── packages/
│   ├── airship_flutter/     # Flutter SDK package
│   ├── airship_cli/          # CLI tool
│   └── airship_common/       # Shared utilities
├── backend/                  # Backend service
│   ├── src/
│   ├── migrations/
│   └── tests/
├── dashboard/                # Web dashboard
│   ├── src/
│   ├── public/
│   └── components/
├── examples/                 # Example applications
│   └── flutter_app/
├── docs/                     # Documentation
└── scripts/                  # Build and deployment scripts
```

### Getting Started with Development

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/airship.git
   cd airship
   ```

2. **Set up Flutter SDK**
   ```bash
   cd packages/airship_flutter
   flutter pub get
   flutter test
   ```

3. **Set up CLI**
   ```bash
   cd packages/airship_cli
   dart pub get
   dart run bin/airship.dart --help
   ```

4. **Set up Backend**
   ```bash
   cd backend
   npm install
   cp .env.example .env
   npm run dev
   ```

5. **Set up Dashboard**
   ```bash
   cd dashboard
   npm install
   npm run dev
   ```

## 🧪 Testing

```bash
# Test Flutter SDK
cd packages/airship_flutter && flutter test

# Test CLI
cd packages/airship_cli && dart test

# Test Backend
cd backend && npm test

# Test Dashboard
cd dashboard && npm test
```

## 📊 Pricing

### Free Tier
- Up to 2 apps
- 1,000 active devices/month
- 7-day version history
- Community support

### Pro Tier - $49/month
- Up to 10 apps
- 10,000 active devices/month
- 30-day version history
- Email support
- Advanced analytics
- Gradual rollouts

### Business Tier - $199/month
- Unlimited apps
- 100,000 active devices/month
- Unlimited version history
- Priority support
- A/B testing
- Team collaboration
- SLA guarantee

### Enterprise - Custom Pricing
- Unlimited scale
- On-premise deployment
- Dedicated support
- Custom SLA
- SSO integration

## 🔒 Security

AirShip takes security seriously:

- All communications over HTTPS (TLS 1.3)
- Build artifacts cryptographically signed
- Client-side signature verification
- API key rotation support
- Rate limiting and DDoS protection
- GDPR and CCPA compliant

See our [Security Policy](SECURITY.md) for more details.

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🌐 Links

- [Website](https://airship.dev)
- [Documentation](https://docs.airship.dev)
- [Discord Community](https://discord.gg/airship)
- [Twitter](https://twitter.com/airship_dev)
- [Blog](https://airship.dev/blog)

## 💬 Support

- 📧 Email: support@airship.dev
- 💬 Discord: [Join our community](https://discord.gg/airship)
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/airship/issues)
- 📚 Docs: [Documentation](https://docs.airship.dev)

## 🙏 Acknowledgments

- Inspired by Shorebird and CodePush
- Built with love for the Flutter community
- Special thanks to all contributors

---

Made with ❤️ by the AirShip team

**Ship updates through the air** 🚀
