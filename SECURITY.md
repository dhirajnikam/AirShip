# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

We take security seriously. If you discover a security vulnerability, please follow these steps:

### 1. Do Not Open a Public Issue

Please do not create a public GitHub issue for security vulnerabilities.

### 2. Email Us Directly

Send details to: security@airship.dev

Include:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

### 3. Response Timeline

- We'll acknowledge receipt within 24 hours
- We'll provide an initial assessment within 72 hours
- We'll work with you to understand and resolve the issue
- We'll credit you in the security advisory (unless you prefer to remain anonymous)

## Security Best Practices

### For Developers Using AirShip

1. **Keep API Keys Secret**
   - Never commit API keys to version control
   - Use environment variables
   - Rotate keys regularly

2. **Verify Updates**
   - The SDK automatically verifies update signatures
   - Don't disable signature verification

3. **Use HTTPS Only**
   - Always use HTTPS for API calls
   - Don't disable TLS verification

4. **Implement Proper Authentication**
   - Use strong authentication in your dashboard
   - Enable 2FA for production accounts

5. **Monitor Update Metrics**
   - Watch for unusual update patterns
   - Set up alerts for failed updates

### How AirShip Protects Your Apps

1. **Cryptographic Signing**
   - All updates are cryptographically signed
   - Client SDK verifies signatures before installation

2. **Secure Communication**
   - TLS 1.3 for all API communications
   - Certificate pinning available

3. **Data Encryption**
   - Data encrypted at rest and in transit
   - Keys managed securely

4. **Access Control**
   - Role-based access control (RBAC)
   - API key rotation support
   - Audit logging

5. **Rate Limiting**
   - Protection against DDoS attacks
   - Automatic IP blocking for suspicious activity

6. **Integrity Checks**
   - SHA-256 checksums for all artifacts
   - Verification before installation

## Known Security Considerations

### App Store Compliance

AirShip is designed to comply with app store policies:

- **Apple App Store**: Only updates assets and data, not executable code that changes app behavior significantly
- **Google Play**: Complies with policy on app updates

Users are responsible for ensuring their use of AirShip complies with current app store policies.

### Update Security

- Updates are verified cryptographically before installation
- Rollback mechanism available if issues detected
- Failed updates don't break the app

### Privacy

- Minimal data collection (device type, OS version for compatibility)
- No personal information collected by default
- GDPR and CCPA compliant
- Anonymous telemetry with opt-out option

## Security Updates

Security updates will be released as soon as possible after discovery and verification.

We'll notify users via:
- Email to registered users
- GitHub Security Advisory
- Discord announcement
- Twitter/X announcement

## Bug Bounty Program

We're planning to launch a bug bounty program. Stay tuned for details!

## Questions?

For security questions (non-vulnerabilities), contact: security@airship.dev

Thank you for helping keep AirShip secure! 🔒
