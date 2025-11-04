# AirShip Backend

**Ship updates through the air** 🚀

Backend API service for AirShip - provides update management, version control, and artifact hosting.

## Features

- RESTful API for version checking and updates
- Secure build artifact storage (S3 or local)
- PostgreSQL database for metadata
- JWT authentication
- Rate limiting and security
- Multi-tenancy support
- Analytics and telemetry

## Tech Stack

- **Runtime**: Node.js 18+
- **Framework**: Express.js
- **Database**: PostgreSQL 14+
- **Storage**: AWS S3 or local filesystem
- **Authentication**: JWT

## Quick Start

### 1. Prerequisites

- Node.js 18+
- PostgreSQL 14+
- npm or yarn

### 2. Installation

```bash
cd backend
npm install
```

### 3. Configuration

Copy `.env.example` to `.env` and configure:

```bash
cp .env.example .env
```

Edit `.env` with your settings.

### 4. Database Setup

Create database:

```bash
createdb airship
```

Run migrations:

```bash
npm run migrate
```

### 5. Start Server

Development mode:

```bash
npm run dev
```

Production mode:

```bash
npm start
```

Server will run on `http://localhost:3000`

## API Endpoints

### Authentication

#### POST /api/v1/auth/register
Register a new user account.

**Request:**
```json
{
  "email": "user@example.com",
  "password": "securepassword",
  "name": "John Doe"
}
```

**Response:**
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "John Doe"
  },
  "token": "jwt_token"
}
```

#### POST /api/v1/auth/login
Login to get JWT token.

**Request:**
```json
{
  "email": "user@example.com",
  "password": "securepassword"
}
```

**Response:**
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com"
  },
  "token": "jwt_token",
  "apiKey": "api_key"
}
```

### Apps

#### POST /api/v1/apps
Create a new app.

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Request:**
```json
{
  "name": "My Flutter App",
  "packageName": "com.example.app",
  "platform": "both"
}
```

**Response:**
```json
{
  "id": "uuid",
  "name": "My Flutter App",
  "packageName": "com.example.app",
  "platform": "both",
  "apiKey": "app_api_key"
}
```

#### GET /api/v1/apps
List all apps for authenticated user.

### Updates

#### GET /api/v1/updates/check
Check if update is available.

**Headers:**
```
Authorization: Bearer <api_key>
X-AirShip-App-Id: <app_id>
```

**Query Parameters:**
- `currentVersion` - Current app version
- `buildNumber` - Current build number
- `platform` - Platform (android/ios)
- `osVersion` - OS version
- `deviceId` - Device identifier (hashed)
- `environment` - Environment (staging/production)

**Response:**
```json
{
  "updateAvailable": true,
  "version": "1.0.1",
  "buildNumber": 123,
  "mandatory": false,
  "downloadUrl": "https://cdn.airship.dev/artifacts/...",
  "checksum": "sha256_hash",
  "size": 1024000,
  "releaseNotes": "Bug fixes and improvements"
}
```

### Builds

#### POST /api/v1/builds/upload
Upload a new build artifact.

**Headers:**
```
Authorization: Bearer <api_key>
Content-Type: multipart/form-data
```

**Form Data:**
- `appId` - App ID
- `version` - Version string
- `buildNumber` - Build number
- `platform` - Platform
- `releaseNotes` - Release notes
- `environment` - Environment
- `file` - Build artifact file

**Response:**
```json
{
  "releaseId": "uuid",
  "version": "1.0.1",
  "buildNumber": 123,
  "uploadUrl": "https://...",
  "status": "draft"
}
```

### Releases

#### GET /api/v1/releases
List releases for an app.

**Query Parameters:**
- `appId` - App ID
- `limit` - Number of releases (default: 10)
- `environment` - Environment filter

**Response:**
```json
[
  {
    "id": "uuid",
    "version": "1.0.1",
    "buildNumber": 123,
    "status": "active",
    "createdAt": "2025-01-01T00:00:00Z",
    "deployedAt": "2025-01-01T00:00:00Z"
  }
]
```

#### POST /api/v1/releases/:id/deploy
Deploy a release.

**Request:**
```json
{
  "environment": "production",
  "rollout": 100
}
```

#### POST /api/v1/releases/:id/rollback
Rollback to this release.

### Analytics

#### GET /api/v1/analytics
Get analytics data.

**Query Parameters:**
- `appId` - App ID
- `version` - Specific version (optional)
- `days` - Number of days (default: 7)

**Response:**
```json
{
  "totalDevices": 10000,
  "activeVersions": {
    "1.0.1": 8000,
    "1.0.0": 2000
  },
  "updateSuccessRate": 98.5,
  "downloads": 8500
}
```

## Database Schema

### users
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(255),
  created_at TIMESTAMP DEFAULT NOW()
);
```

### organizations
```sql
CREATE TABLE organizations (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);
```

### apps
```sql
CREATE TABLE apps (
  id UUID PRIMARY KEY,
  organization_id UUID REFERENCES organizations(id),
  name VARCHAR(255) NOT NULL,
  package_name VARCHAR(255) NOT NULL,
  platform VARCHAR(50),
  api_key VARCHAR(255) UNIQUE,
  created_at TIMESTAMP DEFAULT NOW()
);
```

### releases
```sql
CREATE TABLE releases (
  id UUID PRIMARY KEY,
  app_id UUID REFERENCES apps(id),
  version VARCHAR(50) NOT NULL,
  build_number INTEGER NOT NULL,
  platform VARCHAR(50),
  artifact_url TEXT,
  artifact_size BIGINT,
  checksum VARCHAR(255),
  release_notes TEXT,
  status VARCHAR(50),
  environment VARCHAR(50),
  rollout_percentage INTEGER DEFAULT 100,
  created_at TIMESTAMP DEFAULT NOW(),
  deployed_at TIMESTAMP,
  created_by UUID REFERENCES users(id)
);
```

### update_events
```sql
CREATE TABLE update_events (
  id UUID PRIMARY KEY,
  app_id UUID REFERENCES apps(id),
  release_id UUID REFERENCES releases(id),
  device_id VARCHAR(255),
  event_type VARCHAR(50),
  success BOOLEAN,
  error_message TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);
```

## Security

- All endpoints require authentication (JWT or API key)
- Rate limiting on all endpoints
- CORS configured
- Helmet for security headers
- Input validation and sanitization
- SQL injection prevention
- File upload validation

## Deployment

### Docker

```bash
docker build -t airship-backend .
docker run -p 3000:3000 --env-file .env airship-backend
```

### Docker Compose

```bash
docker-compose up -d
```

### Environment Variables

See `.env.example` for all configuration options.

## Testing

```bash
npm test
```

## License

MIT License - see [LICENSE](../LICENSE) file for details.

---

Made with ❤️ by the AirShip team
