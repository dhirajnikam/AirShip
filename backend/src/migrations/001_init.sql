-- AirShip Database Schema
-- Version 1.0.0

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Users table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(255),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);

-- Organizations table
CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_organizations_user_id ON organizations(user_id);

-- Apps table
CREATE TABLE apps (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID REFERENCES organizations(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  package_name VARCHAR(255) NOT NULL,
  platform VARCHAR(50) NOT NULL DEFAULT 'both',
  api_key VARCHAR(255) UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_apps_organization_id ON apps(organization_id);
CREATE INDEX idx_apps_api_key ON apps(api_key);
CREATE INDEX idx_apps_package_name ON apps(package_name);

-- Releases table
CREATE TABLE releases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  app_id UUID REFERENCES apps(id) ON DELETE CASCADE,
  version VARCHAR(50) NOT NULL,
  build_number INTEGER NOT NULL,
  platform VARCHAR(50) NOT NULL,
  artifact_url TEXT,
  artifact_size BIGINT,
  checksum VARCHAR(255),
  release_notes TEXT,
  status VARCHAR(50) NOT NULL DEFAULT 'draft',
  environment VARCHAR(50) NOT NULL DEFAULT 'staging',
  rollout_percentage INTEGER DEFAULT 100,
  mandatory BOOLEAN DEFAULT false,
  created_at TIMESTAMP DEFAULT NOW(),
  deployed_at TIMESTAMP,
  created_by UUID REFERENCES users(id) ON DELETE SET NULL,
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_releases_app_id ON releases(app_id);
CREATE INDEX idx_releases_version ON releases(version);
CREATE INDEX idx_releases_status ON releases(status);
CREATE INDEX idx_releases_environment ON releases(environment);
CREATE INDEX idx_releases_build_number ON releases(build_number);
CREATE UNIQUE INDEX idx_releases_app_version ON releases(app_id, version, environment);

-- Update events table
CREATE TABLE update_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  app_id UUID REFERENCES apps(id) ON DELETE CASCADE,
  release_id UUID REFERENCES releases(id) ON DELETE CASCADE,
  device_id VARCHAR(255),
  event_type VARCHAR(50) NOT NULL,
  success BOOLEAN,
  error_message TEXT,
  os_version VARCHAR(100),
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_update_events_app_id ON update_events(app_id);
CREATE INDEX idx_update_events_release_id ON update_events(release_id);
CREATE INDEX idx_update_events_device_id ON update_events(device_id);
CREATE INDEX idx_update_events_event_type ON update_events(event_type);
CREATE INDEX idx_update_events_created_at ON update_events(created_at);

-- API keys table (for additional API key management)
CREATE TABLE api_keys (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  key VARCHAR(255) UNIQUE NOT NULL,
  name VARCHAR(255),
  last_used_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  expires_at TIMESTAMP
);

CREATE INDEX idx_api_keys_user_id ON api_keys(user_id);
CREATE INDEX idx_api_keys_key ON api_keys(key);

-- Comments on tables
COMMENT ON TABLE users IS 'User accounts for AirShip dashboard';
COMMENT ON TABLE organizations IS 'Organizations that own apps';
COMMENT ON TABLE apps IS 'Flutter applications registered with AirShip';
COMMENT ON TABLE releases IS 'App releases/versions with artifacts';
COMMENT ON TABLE update_events IS 'Telemetry events for update checks and installations';
COMMENT ON TABLE api_keys IS 'API keys for authentication';

-- Functions for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_organizations_updated_at BEFORE UPDATE ON organizations
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_apps_updated_at BEFORE UPDATE ON apps
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_releases_updated_at BEFORE UPDATE ON releases
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
