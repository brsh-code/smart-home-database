-- Smart Home Database - Sample Data
-- Comprehensive sample data for testing and demonstration

\c smart_home_db;

-- ==================== USERS ====================
INSERT INTO users (username, email, password_hash, role, created_at) VALUES
('admin_user', 'admin@smarthome.com', crypt('Admin@123', gen_salt('bf')), 'admin', '2024-01-01 09:00:00'),
('john_doe', 'john.doe@email.com', crypt('Password123!', gen_salt('bf')), 'user', '2024-01-05 14:30:00'),
('jane_smith', 'jane.smith@email.com', crypt('SecurePass456!', gen_salt('bf')), 'user', '2024-01-10 11:15:00'),
('mike_chen', 'mike.chen@email.com', crypt('MikePass789!', gen_salt('bf')), 'user', '2024-01-15 16:45:00'),
('sarah_jones', 'sarah.j@email.com', crypt('SarahPass000!', gen_salt('bf')), 'user', '2024-01-20 10:20:00'),
('demo_user', 'demo@smarthome.com', crypt('demo123', gen_salt('bf')), 'user', '2024-01-25 13:00:00');

-- ==================== ROOMS ====================
-- Rooms for john_doe
WITH user_john AS (SELECT id FROM users WHERE username = 'john_doe')
INSERT INTO rooms (name, type, floor, temperature, humidity, user_id, created_at) VALUES
('Living Room', 'living', 1, 22.5, 45.0, (SELECT id FROM user_john), '2024-01-05 15:00:00'),
('Master Bedroom', 'bedroom', 1, 20.0, 50.0, (SELECT id FROM user_john), '2024-01-05 15:05:00'),
('Kitchen', 'kitchen', 1, 23.0, 40.0, (SELECT id FROM user_john), '2024-01-05 15:10:00'),
('Home Office', 'office', 1, 21.0, 45.0, (SELECT id FROM user_john), '2024-01-10 09:00:00'),
('Guest Bedroom', 'bedroom', 1, 20.5, 48.0, (SELECT id FROM user_john), '2024-01-12 11:00:00');

-- Rooms for jane_smith
WITH user_jane AS (SELECT id FROM users WHERE username = 'jane_smith')
INSERT INTO rooms (name, type, floor, temperature, humidity, user_id, created_at) VALUES
('Family Room', 'living', 1, 23.0, 42.0, (SELECT id FROM user_jane), '2024-01-10 11:30:00'),
('Main Bedroom', 'bedroom', 2, 19.5, 52.0, (SELECT id FROM user_jane), '2024-01-10 11:35:00'),
('Modern Kitchen', 'kitchen', 1, 24.0, 38.0, (SELECT id FROM user_jane), '2024-01-10 11:40:00'),
('Studio', 'office', 2, 22.0, 46.0, (SELECT id FROM user_jane), '2024-01-15 14:00:00');

-- ==================== DEVICES ====================
-- Devices for john_doe's Living Room
WITH 
    john AS (SELECT id FROM users WHERE username = 'john_doe'),
    living_room AS (SELECT id FROM rooms WHERE name = 'Living Room' AND user_id = (SELECT id FROM john))
INSERT INTO devices (name, type, status, room_id, user_id, power_consumption_watts, settings, created_at) VALUES
('Smart Ceiling Light', 'light', 'on', (SELECT id FROM living_room), (SELECT id FROM john), 15, 
 '{"brightness": 85, "color": "#FFD700", "schedule": {"on": "18:00", "off": "23:00"}}', '2024-01-06 10:00:00'),
('Samsung Smart TV', 'tv', 'standby', (SELECT id FROM living_room), (SELECT id FROM john), 120, 
 '{"volume": 35, "channel": "HDMI1", "resolution": "4K"}', '2024-01-06 10:05:00'),
('Living Room AC', 'thermostat', 'on', (SELECT id FROM living_room), (SELECT id FROM john), 1800, 
 '{"temperature": 22, "mode": "cool", "fan_speed": "medium"}', '2024-01-06 10:10:00'),
('Front Door Camera', 'camera', 'on', (SELECT id FROM living_room), (SELECT id FROM john), 25, 
 '{"motion_detection": true, "recording": true, "night_vision": true}', '2024-01-07 09:00:00'),
('Sonos Soundbar', 'speaker', 'off', (SELECT id FROM living_room), (SELECT id FROM john), 45, 
 '{"volume": 60, "source": "TV", "equalizer": {"bass": 5, "treble": 3}}', '2024-01-08 14:00:00');

-- Devices for john_doe's Bedroom
WITH 
    john AS (SELECT id FROM users WHERE username = 'john_doe'),
    bedroom AS (SELECT id FROM rooms WHERE name = 'Master Bedroom' AND user_id = (SELECT id FROM john))
INSERT INTO devices (name, type, status, room_id, user_id, power_consumption_watts, settings, created_at) VALUES
('Bedside Lamp', 'light', 'off', (SELECT id FROM bedroom), (SELECT id FROM john), 10, 
 '{"brightness": 70, "color": "#FFA500", "dimmable": true}', '2024-01-06 11:00:00'),
('Smart Alarm Clock', 'sensor', 'on', (SELECT id FROM bedroom), (SELECT id FROM john), 5, 
 '{"alarm_time": "07:00", "weather_display": true}', '2024-01-06 11:05:00'),
('Bedroom AC', 'thermostat', 'on', (SELECT id FROM bedroom), (SELECT id FROM john), 1600, 
 '{"temperature": 20, "mode": "cool", "sleep_mode": true}', '2024-01-06 11:10:00'),
('Smart Lock', 'lock', 'on', (SELECT id FROM bedroom), (SELECT id FROM john), 8, 
 '{"locked": true, "auto_lock": true, "users": ["john", "family"]}', '2024-01-07 10:00:00');

-- Devices for jane_smith's Kitchen
WITH 
    jane AS (SELECT id FROM users WHERE username = 'jane_smith'),
    kitchen AS (SELECT id FROM rooms WHERE name = 'Modern Kitchen' AND user_id = (SELECT id FROM jane))
INSERT INTO devices (name, type, status, room_id, user_id, power_consumption_watts, settings, created_at) VALUES
('Under Cabinet Lights', 'light', 'on', (SELECT id FROM kitchen), (SELECT id FROM jane), 30, 
 '{"brightness": 90, "color": "#FFFFFF", "motion_activated": true}', '2024-01-11 09:00:00'),
('Smart Refrigerator', 'sensor', 'on', (SELECT id FROM kitchen), (SELECT id FROM jane), 350, 
 '{"temperature": 4, "inventory_tracking": true, "door_open_alert": true}', '2024-01-11 09:05:00'),
('Coffee Maker', 'plug', 'off', (SELECT id FROM kitchen), (SELECT id FROM jane), 1200, 
 '{"schedule": "07:30", "strength": "medium", "keep_warm": true}', '2024-01-11 09:10:00'),
('Security Camera', 'camera', 'on', (SELECT id FROM kitchen), (SELECT id FROM jane), 20, 
 '{"motion_detection": true, "privacy_mode": false}', '2024-01-12 08:00:00');

-- More devices for other rooms
WITH 
    john AS (SELECT id FROM users WHERE username = 'john_doe'),
    jane AS (SELECT id FROM users WHERE username = 'jane_smith'),
    john_office AS (SELECT id FROM rooms WHERE name = 'Home Office' AND user_id = (SELECT id FROM john)),
    john_kitchen AS (SELECT id FROM rooms WHERE name = 'Kitchen' AND user_id = (SELECT id FROM john)),
    jane_studio AS (SELECT id FROM rooms WHERE name = 'Studio' AND user_id = (SELECT id FROM jane))
INSERT INTO devices (name, type, status, room_id, user_id, power_consumption_watts, settings, created_at) VALUES
-- John's Office
('Desk Lamp', 'light', 'on', (SELECT id FROM john_office), (SELECT id FROM john), 12, 
 '{"brightness": 95, "color": "#FFFFFF"}', '2024-01-10 10:00:00'),
('Computer', 'plug', 'on', (SELECT id FROM john_office), (SELECT id FROM john), 400, 
 '{"sleep_mode": false, "performance": "high"}', '2024-01-10 10:05:00'),
('Smart Plug', 'plug', 'off', (SELECT id FROM john_office), (SELECT id FROM john), 0, 
 '{"schedule": {"on": "09:00", "off": "17:00"}, "energy_monitoring": true}', '2024-01-12 15:00:00'),
-- John's Kitchen
('Kitchen Light', 'light', 'off', (SELECT id FROM john_kitchen), (SELECT id FROM john), 20, 
 '{"brightness": 100, "color": "#FFFFE0"}', '2024-01-07 12:00:00'),
('Smart Oven', 'sensor', 'off', (SELECT id FROM john_kitchen), (SELECT id FROM john), 2400, 
 '{"temperature": 0, "preheat": false}', '2024-01-07 12:05:00'),
-- Jane's Studio
('Studio Lights', 'light', 'on', (SELECT id FROM jane_studio), (SELECT id FROM jane), 50, 
 '{"brightness": 80, "color_temp": "warm"}', '2024-01-15 15:00:00'),
('Air Purifier', 'sensor', 'on', (SELECT id FROM jane_studio), (SELECT id FROM jane), 60, 
 '{"fan_speed": "medium", "filter_life": 85}', '2024-01-16 11:00:00');

-- ==================== AUTOMATIONS ====================
-- Automations for john_doe
WITH 
    john AS (SELECT id FROM users WHERE username = 'john_doe'),
    ceiling_light AS (SELECT id FROM devices WHERE name = 'Smart Ceiling Light' AND user_id = (SELECT id FROM john)),
    bedside_lamp AS (SELECT id FROM devices WHERE name = 'Bedside Lamp' AND user_id = (SELECT id FROM john)),
    desk_lamp AS (SELECT id FROM devices WHERE name = 'Desk Lamp' AND user_id = (SELECT id FROM john)),
    smart_lock AS (SELECT id FROM devices WHERE name = 'Smart Lock' AND user_id = (SELECT id FROM john)),
    front_camera AS (SELECT id FROM devices WHERE name = 'Front Door Camera' AND user_id = (SELECT id FROM john))
INSERT INTO automations (name, description, trigger_type, trigger_condition, actions, user_id, is_active, last_triggered, created_at) VALUES
('Morning Routine', 'Turn on lights and start coffee maker at 7 AM on weekdays', 'time',
 '{"time": "07:00", "days": [1,2,3,4,5], "enabled": true}',
 jsonb_build_array(
     jsonb_build_object('device_id', (SELECT id FROM ceiling_light), 'action', 'turn_on', 'value', jsonb_build_object('brightness', 70)),
     jsonb_build_object('device_id', (SELECT id FROM desk_lamp), 'action', 'turn_on', 'value', jsonb_build_object('brightness', 90))
 ),
 (SELECT id FROM john), true, '2024-01-28 07:00:00', '2024-01-08 16:00:00'),

('Night Mode', 'Turn off all lights and lock doors at 11 PM', 'time',
 '{"time": "23:00", "days": [0,1,2,3,4,5,6], "enabled": true}',
 jsonb_build_array(
     jsonb_build_object('device_id', (SELECT id FROM ceiling_light), 'action', 'turn_off'),
     jsonb_build_object('device_id', (SELECT id FROM bedside_lamp), 'action', 'turn_off'),
     jsonb_build_object('device_id', (SELECT id FROM desk_lamp), 'action', 'turn_off'),
     jsonb_build_object('device_id', (SELECT id FROM smart_lock), 'action', 'lock')
 ),
 (SELECT id FROM john), true, '2024-01-27 23:00:00', '2024-01-08 16:05:00'),

('Away Security', 'Enable security when no one is home', 'manual',
 '{"mode": "away", "require_confirmation": true}',
 jsonb_build_array(
     jsonb_build_object('device_id', (SELECT id FROM front_camera), 'action', 'start_recording'),
     jsonb_build_object('device_id', (SELECT id FROM smart_lock), 'action', 'lock'),
     jsonb_build_object('device_id', (SELECT id FROM ceiling_light), 'action', 'turn_off')
 ),
 (SELECT id FROM john), true, '2024-01-26 09:00:00', '2024-01-09 10:00:00'),

('Movie Night', 'Dim lights and prepare entertainment system', 'manual',
 '{"mode": "entertainment", "scene": "movie"}',
 jsonb_build_array(
     jsonb_build_object('device_id', (SELECT id FROM ceiling_light), 'action', 'dim', 'value', jsonb_build_object('brightness', 30)),
     jsonb_build_object('device_id', (SELECT id FROM devices WHERE name = 'Sonos Soundbar' AND user_id = (SELECT id FROM john)), 'action', 'turn_on')
 ),
 (SELECT id FROM john), true, '2024-01-25 20:30:00', '2024-01-10 19:00:00');

-- Automations for jane_smith
WITH 
    jane AS (SELECT id FROM users WHERE username = 'jane_smith'),
    kitchen_lights AS (SELECT id FROM devices WHERE name = 'Under Cabinet Lights' AND user_id = (SELECT id FROM jane)),
    studio_lights AS (SELECT id FROM devices WHERE name = 'Studio Lights' AND user_id = (SELECT id FROM jane))
INSERT INTO automations (name, description, trigger_type, trigger_condition, actions, user_id, is_active, created_at) VALUES
('Morning Coffee', 'Start coffee maker at 7:30 AM', 'time',
 '{"time": "07:30", "days": [1,2,3,4,5], "enabled": true}',
 jsonb_build_array(
     jsonb_build_object('device_id', (SELECT id FROM devices WHERE name = 'Coffee Maker' AND user_id = (SELECT id FROM jane)), 'action', 'turn_on')
 ),
 (SELECT id FROM jane), true, '2024-01-12 09:00:00'),

('Work Hours', 'Turn on studio lights during work hours', 'time',
 '{"start_time": "09:00", "end_time": "17:00", "days": [1,2,3,4,5], "enabled": true}',
 jsonb_build_array(
     jsonb_build_object('device_id', (SELECT id FROM studio_lights), 'action', 'turn_on', 'value', jsonb_build_object('brightness', 90))
 ),
 (SELECT id FROM jane), true, '2024-01-16 10:00:00'),

('Energy Saving', 'Turn off non-essential devices at midnight', 'time',
 '{"time": "00:00", "days": [0,1,2,3,4,5,6], "enabled": true}',
 jsonb_build_array(
     jsonb_build_object('device_id', (SELECT id FROM kitchen_lights), 'action', 'turn_off'),
     jsonb_build_object('device_id', (SELECT id FROM studio_lights), 'action', 'turn_off')
 ),
 (SELECT id FROM jane), true, '2024-01-18 14:00:00');

-- ==================== ENERGY LOGS ====================
-- Generate energy logs for the past 7 days
WITH device_list AS (
    SELECT id, power_consumption_watts, user_id FROM devices 
    WHERE status = 'on' 
    AND power_consumption_watts > 0
    LIMIT 10
)
INSERT INTO energy_logs (device_id, power_consumed_kwh, voltage, current_amps, cost_usd, log_time, duration_minutes)
SELECT 
    d.id,
    -- Varying power consumption (70-130% of rated power)
    (d.power_consumption_watts * (0.7 + random() * 0.6) * hours * 0.001) as power_consumed_kwh,
    220.0 as voltage,
    (d.power_consumption_watts * (0.7 + random() * 0.6) / 220.0) as current_amps,
    -- Cost at $0.15 per kWh
    (d.power_consumption_watts * (0.7 + random() * 0.6) * hours * 0.001 * 0.15) as cost_usd,
    CURRENT_TIMESTAMP - (day_offset || ' days ' || hour_offset || ' hours')::INTERVAL as log_time,
    hours * 60 as duration_minutes
FROM device_list d
CROSS JOIN generate_series(0, 6) as day_offset  -- Last 7 days
CROSS JOIN generate_series(0, 23, 3) as hour_offset  -- Every 3 hours
CROSS JOIN (VALUES (1), (2), (3)) as hours(hours)  -- 1-3 hour durations
WHERE random() < 0.6  -- 60% chance to create a log entry
ORDER BY log_time;

-- ==================== SECURITY LOGS ====================
-- Generate security logs for various events
INSERT INTO security_logs (event_type, severity, description, device_id, user_id, acknowledged, resolved_at, created_at) VALUES
-- Motion detection events
('motion', 'medium', 'Motion detected in Living Room', 
 (SELECT id FROM devices WHERE name = 'Front Door Camera' LIMIT 1),
 (SELECT id FROM users WHERE username = 'john_doe'), 
 false, NULL, CURRENT_TIMESTAMP - INTERVAL '30 minutes'),

('motion', 'low', 'Movement in Kitchen', 
 (SELECT id FROM devices WHERE name = 'Security Camera' AND type = 'camera' LIMIT 1),
 (SELECT id FROM users WHERE username = 'jane_smith'), 
 true, CURRENT_TIMESTAMP - INTERVAL '25 minutes', CURRENT_TIMESTAMP - INTERVAL '35 minutes'),

-- Door/window events
('door_open', 'low', 'Front door opened', 
 (SELECT id FROM devices WHERE name = 'Smart Lock' LIMIT 1),
 (SELECT id FROM users WHERE username = 'john_doe'), 
 true, CURRENT_TIMESTAMP - INTERVAL '2 hours', CURRENT_TIMESTAMP - INTERVAL '2 hours 5 minutes'),

('window_open', 'medium', 'Bedroom window opened', 
 NULL,
 (SELECT id FROM users WHERE username = 'jane_smith'), 
 false, NULL, CURRENT_TIMESTAMP - INTERVAL '1 hour'),

-- System events
('login', 'low', 'User john_doe logged in successfully', 
 NULL,
 (SELECT id FROM users WHERE username = 'john_doe'), 
 true, CURRENT_TIMESTAMP - INTERVAL '10 minutes', CURRENT_TIMESTAMP - INTERVAL '15 minutes'),

('logout', 'low', 'User jane_smith logged out', 
 NULL,
 (SELECT id FROM users WHERE username = 'jane_smith'), 
 true, CURRENT_TIMESTAMP - INTERVAL '5 minutes', CURRENT_TIMESTAMP - INTERVAL '8 minutes'),

-- Device status changes
('device_tamper', 'high', 'Unexpected device restart: Living Room AC', 
 (SELECT id FROM devices WHERE name = 'Living Room AC' LIMIT 1),
 (SELECT id FROM users WHERE username = 'john_doe'), 
 false, NULL, CURRENT_TIMESTAMP - INTERVAL '45 minutes'),

('device_tamper', 'medium', 'Device disconnected: Smart Refrigerator', 
 (SELECT id FROM devices WHERE name = 'Smart Refrigerator' LIMIT 1),
 (SELECT id FROM users WHERE username = 'jane_smith'), 
 true, CURRENT_TIMESTAMP - INTERVAL '30 minutes', CURRENT_TIMESTAMP - INTERVAL '40 minutes'),

-- Environmental alerts
('smoke', 'critical', 'Smoke detected in Kitchen', 
 (SELECT id FROM devices WHERE type = 'sensor' AND room_id IN (SELECT id FROM rooms WHERE type = 'kitchen') LIMIT 1),
 (SELECT id FROM users WHERE username = 'john_doe'), 
 false, NULL, CURRENT_TIMESTAMP - INTERVAL '15 minutes'),

('water_leak', 'high', 'Possible water leak detected', 
 NULL,
 (SELECT id FROM users WHERE username = 'jane_smith'), 
 true, CURRENT_TIMESTAMP - INTERVAL '20 minutes', CURRENT_TIMESTAMP - INTERVAL '25 minutes');

-- ==================== FINAL STATISTICS ====================
DO $$
DECLARE
    user_count INTEGER;
    room_count INTEGER;
    device_count INTEGER;
    automation_count INTEGER;
    energy_log_count INTEGER;
    security_log_count INTEGER;
    total_energy_cost DECIMAL(10,2);
BEGIN
    -- Get counts
    SELECT COUNT(*) INTO user_count FROM users;
    SELECT COUNT(*) INTO room_count FROM rooms;
    SELECT COUNT(*) INTO device_count FROM devices;
    SELECT COUNT(*) INTO automation_count FROM automations;
    SELECT COUNT(*) INTO energy_log_count FROM energy_logs;
    SELECT COUNT(*) INTO security_log_count FROM security_logs;
    SELECT COALESCE(SUM(cost_usd), 0) INTO total_energy_cost FROM energy_logs;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ SAMPLE DATA GENERATED SUCCESSFULLY!';
    RAISE NOTICE '========================================';
    RAISE NOTICE '📊 DATABASE STATISTICS:';
    RAISE NOTICE '   👤 Users: %', user_count;
    RAISE NOTICE '   🚪 Rooms: %', room_count;
    RAISE NOTICE '   🔌 Devices: %', device_count;
    RAISE NOTICE '   🤖 Automations: %', automation_count;
    RAISE NOTICE '   ⚡ Energy Logs: %', energy_log_count;
    RAISE NOTICE '   🔒 Security Logs: %', security_log_count;
    RAISE NOTICE '   💰 Total Energy Cost: $%', total_energy_cost;
    RAISE NOTICE '';
    RAISE NOTICE '👥 SAMPLE USERS (for login):';
    RAISE NOTICE '   Username: john_doe, Password: Password123!';
    RAISE NOTICE '   Username: jane_smith, Password: SecurePass456!';
    RAISE NOTICE '   Username: demo_user, Password: demo123';
    RAISE NOTICE '';
    RAISE NOTICE '🔧 TEST QUERIES:';
    RAISE NOTICE '   SELECT * FROM device_summary LIMIT 5;';
    RAISE NOTICE '   SELECT * FROM daily_energy_consumption WHERE consumption_date = CURRENT_DATE;';
    RAISE NOTICE '   SELECT * FROM active_security_alerts;';
    RAISE NOTICE '========================================';
END $$;