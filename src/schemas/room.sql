-- Rooms table schema
CREATE TABLE rooms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('living', 'bedroom', 'kitchen', 'bathroom', 'office', 'garage', 'garden')),
    floor INTEGER DEFAULT 1,
    temperature DECIMAL(4,2) DEFAULT 22.0,
    humidity DECIMAL(4,2) DEFAULT 45.0,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, name)
);

-- Indexes for rooms table
CREATE INDEX idx_rooms_user_id ON rooms(user_id);
CREATE INDEX idx_rooms_type ON rooms(type);
CREATE INDEX idx_rooms_floor ON rooms(floor);

-- Function to get room statistics
CREATE OR REPLACE FUNCTION get_room_stats(room_uuid UUID)
RETURNS TABLE (
    room_name VARCHAR,
    room_type VARCHAR,
    device_count BIGINT,
    active_devices BIGINT,
    total_power DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        r.name,
        r.type,
        COUNT(d.id)::BIGINT as device_count,
        COUNT(CASE WHEN d.status = 'on' THEN 1 END)::BIGINT as active_devices,
        COALESCE(SUM(d.power_consumption_watts), 0) as total_power
    FROM rooms r
    LEFT JOIN devices d ON r.id = d.room_id
    WHERE r.id = room_uuid
    GROUP BY r.id, r.name, r.type;
END;
$$ LANGUAGE plpgsql;