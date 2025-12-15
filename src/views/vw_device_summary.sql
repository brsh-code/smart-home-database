-- Device Summary View
CREATE OR REPLACE VIEW device_summary AS
SELECT 
    d.id,
    d.name as device_name,
    d.type as device_type,
    d.status,
    d.power_consumption_watts,
    d.last_updated,
    r.name as room_name,
    r.type as room_type,
    u.username,
    u.email,
    (SELECT COUNT(*) FROM energy_logs el WHERE el.device_id = d.id AND DATE(el.log_time) = CURRENT_DATE) as today_logs,
    (SELECT COALESCE(SUM(el.power_consumed_kwh), 0) FROM energy_logs el WHERE el.device_id = d.id AND DATE(el.log_time) = CURRENT_DATE) as today_energy_kwh
FROM devices d
JOIN rooms r ON d.room_id = r.id
JOIN users u ON d.user_id = u.id
ORDER BY d.last_updated DESC;

-- Comment for the view
COMMENT ON VIEW device_summary IS 'Shows comprehensive device information including room and user details';