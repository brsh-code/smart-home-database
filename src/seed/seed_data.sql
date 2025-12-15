-- Smart Home Database Seed Data
-- Run this after creating all tables

-- Insert admin user
INSERT INTO users (username, email, password_hash, role) VALUES
('admin', 'admin@smarthome.com', crypt('admin123', gen_salt('bf')), 'admin');

-- Insert regular users
INSERT INTO users (username, email, password_hash) VALUES
('john_doe', 'john@example.com', crypt('password123', gen_salt('bf'))),
('jane_smith', 'jane@example.com', crypt('password123', gen_salt('bf')));

-- Insert rooms for john_doe
WITH user_john AS (SELECT id FROM users WHERE username = 'john_doe')
INSERT INTO rooms (name, type, floor, user_id) VALUES
('Living Room', 'living', 1, (SELECT id FROM user_john)),
('Bedroom', 'bedroom', 1, (SELECT id FROM user_john)),
('Kitchen', 'kitchen', 1, (SELECT id FROM user_john));

-- Insert devices
WITH 
    user_john AS (SELECT id FROM users WHERE username = 'john_doe'),
    living_room AS (SELECT id FROM rooms WHERE name = 'Living Room'),
    bedroom AS (SELECT id FROM rooms WHERE name = 'Bedroom'),
    kitchen AS (SELECT id FROM rooms WHERE name = 'Kitchen')
INSERT INTO devices (name, type, status, room_id, user_id, power_consumption_watts) VALUES
-- Living Room
('Smart Light', 'light', 'off', (SELECT id FROM living_room), (SELECT id FROM user_john), 15),
('Smart TV', 'tv', 'standby', (SELECT id FROM living_room), (SELECT id FROM user_john), 100),
-- Bedroom
('Bedside Lamp', 'light', 'off', (SELECT id FROM bedroom), (SELECT id FROM user_john), 10),
('AC Unit', 'thermostat', 'on', (SELECT id FROM bedroom), (SELECT id FROM user_john), 1500),
-- Kitchen
('Refrigerator', 'sensor', 'on', (SELECT id FROM kitchen), (SELECT id FROM user_john), 200),
('Smart Oven', 'sensor', 'off', (SELECT id FROM kitchen), (SELECT id FROM user_john), 2200);

-- Insert automations
WITH 
    user_john AS (SELECT id FROM users WHERE username = 'john_doe'),
    smart_light AS (SELECT id FROM devices WHERE name = 'Smart Light'),
    bedside_lamp AS (SELECT id FROM devices WHERE name = 'Bedside Lamp')
INSERT INTO automations (name, trigger_type, trigger_condition, actions, user_id) VALUES
('Morning Lights', 'time', '{"time": "07:00"}', 
 '[{"device_id": "' || (SELECT id FROM smart_light) || '", "action": "turn_on"}]',
 (SELECT id FROM user_john)),
('Night Mode', 'time', '{"time": "23:00"}',
 '[{"device_id": "' || (SELECT id FROM smart_light) || '", "action": "turn_off"},
   {"device_id": "' || (SELECT id FROM bedside_lamp) || '", "action": "turn_off"}]',
 (SELECT id FROM user_john));

-- Verify data
SELECT '✅ Seed data inserted successfully!' as message;
SELECT COUNT(*) as user_count FROM users;
SELECT COUNT(*) as room_count FROM rooms;
SELECT COUNT(*) as device_count FROM devices;
SELECT COUNT(*) as automation_count FROM automations;