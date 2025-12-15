-- Database Schema Documentation
-- Smart Home Automation System

/*
📊 DATABASE SCHEMA DIAGRAM

users
-----
id (PK)
username (UNIQUE)
email (UNIQUE)
password_hash
role
created_at
updated_at
is_active

      |
      | (1:N)
      |
      V

rooms
-----
id (PK)
name
type
floor
temperature
humidity
user_id (FK → users.id)
created_at

      |
      | (1:N)
      |
      V

devices
-------
id (PK)
name
type
status
room_id (FK → rooms.id)
user_id (FK → users.id)
ip_address
mac_address (UNIQUE)
power_consumption_watts
last_updated
settings (JSONB)
created_at

      |\
      | \ (1:N)
      |  \
      |   \
      |    V
      |   automations
      |   -----------
      |   id (PK)
      |   name
      |   description
      |   trigger_type
      |   trigger_condition (JSONB)
      |   actions (JSONB)
      |   user_id (FK → users.id)
      |   is_active
      |   last_triggered
      |   created_at
      |   updated_at
      |
      | (1:N)
      |
      V

energy_logs
-----------
id (PK)
device_id (FK → devices.id)
power_consumed_kwh
voltage
current_amps
cost_usd
log_time
duration_minutes

      |
      | (1:N)
      |
      V

security_logs
-------------
id (PK)
event_type
severity
description
device_id (FK → devices.id)
user_id (FK → users.id)
acknowledged
resolved_at
created_at

📊 RELATIONSHIPS:
• One User → Many Rooms
• One Room → Many Devices
• One Device → Many Energy Logs
• One Device → Many Security Logs
• One User → Many Automations
• Automations can control Many Devices

🔑 INDEXES:
• users(email), users(username) - UNIQUE
• devices(mac_address) - UNIQUE
• rooms(user_id, name) - UNIQUE constraint
• devices(user_id), devices(room_id), devices(status)
• energy_logs(device_id, log_time)
• security_logs(created_at DESC)
• automations(user_id, is_active)

👁️ VIEWS:
1. device_summary - Devices with room and user info
2. daily_energy_consumption - Daily energy usage
3. active_security_alerts - Unacknowledged security events
4. user_activity - User statistics

⚡ FUNCTIONS:
1. calculate_daily_energy_cost(user_id) → Returns daily cost
2. toggle_device_status(device_id, new_status) → Updates device
3. create_user(username, email, password, role) → Creates new user

🔔 TRIGGERS:
1. update_updated_at_column - Auto-updates timestamp
2. log_device_status_change - Logs status changes to security logs
3. device_turn_on_energy_log - Creates energy log when device turns on

📊 SAMPLE DATA:
• 4 users (admin, john_doe, jane_smith, demo_user)
• 4 rooms per user
• 10+ devices with different types
• 3+ automations per user
• 7 days of energy logs
• Recent security logs
*/

-- To generate visual diagram, use:
-- 1. pgAdmin: Right-click database → Generate ERD
-- 2. Command line: pg_dump --schema-only -f schema.sql
-- 3. Online tools: dbdiagram.io, draw.io