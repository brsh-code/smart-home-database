-- Migration 001: Initial Schema
-- Creates all tables, indexes, and basic constraints

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Create tables in correct order (considering dependencies)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'user' CHECK (role IN ('user', 'admin')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE rooms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('living', 'bedroom', 'kitchen', 'bathroom', 'office', 'garage')),
    floor INTEGER DEFAULT 1,
    temperature DECIMAL(4,2) DEFAULT 22.0,
    humidity DECIMAL(4,2) DEFAULT 45.0,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, name)
);

CREATE TABLE devices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    type VARCHAR(30) NOT NULL CHECK (type IN ('light', 'thermostat', 'camera', 'lock', 'sensor', 'plug', 'speaker', 'tv')),
    status VARCHAR(20) DEFAULT 'off' CHECK (status IN ('on', 'off', 'standby', 'error')),
    room_id UUID REFERENCES rooms(id) ON DELETE SET NULL,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    ip_address VARCHAR(45),
    mac_address VARCHAR(17) UNIQUE,
    power_consumption_watts DECIMAL(8,2) DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE automations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    trigger_type VARCHAR(50) NOT NULL CHECK (trigger_type IN ('time', 'device', 'sensor', 'weather', 'manual')),
    trigger_condition JSONB NOT NULL,
    actions JSONB NOT NULL,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    is_active BOOLEAN DEFAULT TRUE,
    last_triggered TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE energy_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    device_id UUID REFERENCES devices(id) ON DELETE CASCADE,
    power_consumed_kwh DECIMAL(10,4) NOT NULL,
    voltage DECIMAL(6,2),
    current_amps DECIMAL(6,2),
    cost_usd DECIMAL(8,4),
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    duration_minutes INTEGER DEFAULT 1
);

CREATE TABLE security_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_type VARCHAR(50) NOT NULL CHECK (event_type IN ('motion', 'door_open', 'window_open', 'glass_break', 'smoke', 'water_leak', 'login', 'logout', 'device_tamper')),
    severity VARCHAR(20) DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    description TEXT NOT NULL,
    device_id UUID REFERENCES devices(id) ON DELETE SET NULL,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    acknowledged BOOLEAN DEFAULT FALSE,
    resolved_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_active ON users(is_active) WHERE is_active = TRUE;

CREATE INDEX idx_rooms_user_id ON rooms(user_id);
CREATE INDEX idx_rooms_type ON rooms(type);

CREATE INDEX idx_devices_user_id ON devices(user_id);
CREATE INDEX idx_devices_room_id ON devices(room_id);
CREATE INDEX idx_devices_status ON devices(status);
CREATE INDEX idx_devices_type ON devices(type);

CREATE INDEX idx_automations_user_id ON automations(user_id);
CREATE INDEX idx_automations_active ON automations(is_active) WHERE is_active = TRUE;

CREATE INDEX idx_energy_logs_device_id ON energy_logs(device_id);
CREATE INDEX idx_energy_logs_log_time ON energy_logs(log_time);

CREATE INDEX idx_security_logs_created ON security_logs(created_at DESC);
CREATE INDEX idx_security_logs_severity ON security_logs(severity, acknowledged);

-- Log migration
INSERT INTO _migrations (version, description, applied_at) 
VALUES ('001', 'Initial schema creation', CURRENT_TIMESTAMP);

COMMENT ON TABLE users IS 'Stores user accounts and authentication information';
COMMENT ON TABLE rooms IS 'Stores room information and settings';
COMMENT ON TABLE devices IS 'Stores smart device configurations and status';
COMMENT ON TABLE automations IS 'Stores automation rules and triggers';
COMMENT ON TABLE energy_logs IS 'Stores energy consumption logs';
COMMENT ON TABLE security_logs IS 'Stores security event logs';