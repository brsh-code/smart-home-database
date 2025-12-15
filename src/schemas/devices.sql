-- Devices table schema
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

-- Indexes for devices table
CREATE INDEX idx_devices_user_id ON devices(user_id);
CREATE INDEX idx_devices_room_id ON devices(room_id);
CREATE INDEX idx_devices_status ON devices(status);
CREATE INDEX idx_devices_type ON devices(type);
CREATE INDEX idx_devices_last_updated ON devices(last_updated DESC);

-- Trigger to log status changes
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

CREATE TRIGGER trigger_device_status_change
AFTER UPDATE OF status ON devices
FOR EACH ROW
EXECUTE FUNCTION log_device_status_change();