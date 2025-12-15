-- Security logs table schema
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

-- Indexes for security logs
CREATE INDEX idx_security_logs_created_at ON security_logs(created_at DESC);
CREATE INDEX idx_security_logs_severity ON security_logs(severity, acknowledged);
CREATE INDEX idx_security_logs_device_id ON security_logs(device_id);
CREATE INDEX idx_security_logs_event_type ON security_logs(event_type);
CREATE INDEX idx_security_logs_user_id ON security_logs(user_id);

-- Function to acknowledge security alert
CREATE OR REPLACE FUNCTION acknowledge_security_alert(
    alert_uuid UUID,
    user_uuid UUID
)
RETURNS BOOLEAN AS $$
BEGIN
    UPDATE security_logs 
    SET acknowledged = TRUE,
        resolved_at = CURRENT_TIMESTAMP,
        user_id = user_uuid
    WHERE id = alert_uuid
    AND acknowledged = FALSE;
    
    RETURN FOUND;
END;
$$ LANGUAGE plpgsql;

-- Function to get active alerts count
CREATE OR REPLACE FUNCTION get_active_alerts_count(user_uuid UUID)
RETURNS INTEGER AS $$
DECLARE
    alert_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO alert_count
    FROM security_logs s
    JOIN devices d ON s.device_id = d.id
    WHERE d.user_id = user_uuid
    AND s.acknowledged = FALSE;
    
    RETURN alert_count;
END;
$$ LANGUAGE plpgsql;