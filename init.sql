-- Smart Home Automation Database Initialization
-- ==============================================

-- Create database if not exists
CREATE DATABASE smart_home_db;
\c smart_home_db;

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ========== TABLES ==========

-- Users table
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

-- Rooms table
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

-- Devices table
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

-- Automations table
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

-- Energy logs table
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

-- Security logs table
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

-- ========== INDEXES ==========
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_devices_user_id ON devices(user_id);
CREATE INDEX idx_devices_room_id ON devices(room_id);
CREATE INDEX idx_devices_status ON devices(status);
CREATE INDEX idx_energy_logs_device_time ON energy_logs(device_id, log_time);
CREATE INDEX idx_security_logs_created ON security_logs(created_at DESC);
CREATE INDEX idx_security_logs_severity ON security_logs(severity, acknowledged);
CREATE INDEX idx_automations_user_active ON automations(user_id, is_active);

-- ========== VIEWS ==========

-- Device summary view
CREATE VIEW device_summary AS
SELECT 
    d.id,
    d.name,
    d.type,
    d.status,
    r.name as room_name,
    u.username,
    d.power_consumption_watts,
    d.last_updated
FROM devices d
JOIN rooms r ON d.room_id = r.id
JOIN users u ON d.user_id = u.id;

-- Energy consumption view
CREATE VIEW daily_energy_consumption AS
SELECT 
    DATE(log_time) as date,
    d.name as device_name,
    d.type as device_type,
    SUM(power_consumed_kwh) as total_kwh,
    SUM(cost_usd) as total_cost
FROM energy_logs e
JOIN devices d ON e.device_id = d.id
GROUP BY DATE(log_time), d.name, d.type
ORDER BY date DESC;

-- Active security alerts view
CREATE VIEW active_security_alerts AS
SELECT 
    s.*,
    d.name as device_name,
    u.username as triggered_by
FROM security_logs s
LEFT JOIN devices d ON s.device_id = d.id
LEFT JOIN users u ON s.user_id = u.id
WHERE s.acknowledged = FALSE
ORDER BY s.created_at DESC;

-- ========== FUNCTIONS ==========

-- Function to calculate daily energy cost
CREATE OR REPLACE FUNCTION calculate_daily_energy_cost(user_uuid UUID)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    total_cost DECIMAL(10,2);
BEGIN
    SELECT COALESCE(SUM(el.cost_usd), 0)
    INTO total_cost
    FROM energy_logs el
    JOIN devices d ON el.device_id = d.id
    WHERE d.user_id = user_uuid
    AND DATE(el.log_time) = CURRENT_DATE;
    
    RETURN total_cost;
END;
$$ LANGUAGE plpgsql;

-- Function to toggle device status
CREATE OR REPLACE FUNCTION toggle_device_status(device_uuid UUID, new_status VARCHAR)
RETURNS VOID AS $$
BEGIN
    UPDATE devices 
    SET status = new_status, 
        last_updated = CURRENT_TIMESTAMP
    WHERE id = device_uuid;
END;
$$ LANGUAGE plpgsql;

-- ========== TRIGGERS ==========

-- Update timestamp trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_users_updated_at 
BEFORE UPDATE ON users 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_automations_updated_at 
BEFORE UPDATE ON automations 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Log device status changes
CREATE OR REPLACE FUNCTION log_device_status_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO security_logs (event_type, description, device_id, severity)
        VALUES ('device_tamper', 
                CONCAT('Device ', NEW.name, ' changed status from ', OLD.status, ' to ', NEW.status),
                NEW.id,
                'low');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER device_status_change_trigger
AFTER UPDATE OF status ON devices
FOR EACH ROW EXECUTE FUNCTION log_device_status_change();

-- ========== SAMPLE DATA ==========
INSERT INTO users (username, email, password_hash) VALUES
('admin', 'admin@smarthome.com', crypt('admin123', gen_salt('bf'))),
('john_doe', 'john@example.com', crypt('password123', gen_salt('bf'))),
('jane_smith', 'jane@example.com', crypt('password123', gen_salt('bf')));

INSERT INTO rooms (name, type, floor, user_id) VALUES
('Living Room', 'living', 1, (SELECT id FROM users WHERE username = 'john_doe')),
('Master Bedroom', 'bedroom', 1, (SELECT id FROM users WHERE username = 'john_doe')),
('Kitchen', 'kitchen', 1, (SELECT id FROM users WHERE username = 'john_doe'));

INSERT INTO devices (name, type, status, room_id, user_id, power_consumption_watts) VALUES
('Smart Light 1', 'light', 'off', (SELECT id FROM rooms WHERE name = 'Living Room'), (SELECT id FROM users WHERE username = 'john_doe'), 15),
('Living Room AC', 'thermostat', 'on', (SELECT id FROM rooms WHERE name = 'Living Room'), (SELECT id FROM users WHERE username = 'john_doe'), 1500),
('Front Door Camera', 'camera', 'on', (SELECT id FROM rooms WHERE name = 'Living Room'), (SELECT id FROM users WHERE username = 'john_doe'), 25),
('Smart Lock', 'lock', 'off', (SELECT id FROM rooms WHERE name = 'Living Room'), (SELECT id FROM users WHERE username = 'john_doe'), 5);

INSERT INTO automations (name, trigger_type, trigger_condition, actions, user_id) VALUES
('Morning Routine', 'time', '{"time": "07:00", "days": [1,2,3,4,5]}', 
 '[{"device_id": (SELECT id FROM devices WHERE name = "Smart Light 1"), "action": "turn_on", "value": {"brightness": 80}}]',
 (SELECT id FROM users WHERE username = 'john_doe')),
('Away Mode', 'manual', '{"mode": "away"}',
 '[{"device_id": (SELECT id FROM devices WHERE name = "Front Door Camera"), "action": "start_recording"},
   {"device_id": (SELECT id FROM devices WHERE name = "Smart Lock"), "action": "lock"}]',
 (SELECT id FROM users WHERE username = 'john_doe'));

-- Print success message
DO $$
BEGIN
    RAISE NOTICE '✅ Smart Home Database initialized successfully!';
    RAISE NOTICE '📊 Tables created: users, rooms, devices, automations, energy_logs, security_logs';
    RAISE NOTICE '👤 Sample users: admin/admin123, john_doe/password123';
    RAISE NOTICE '🔌 Connect using: psql -h localhost -p 5432 -U admin -d smart_home_db';
END $$;