-- User Activity View
CREATE OR REPLACE VIEW user_activity AS
SELECT 
    u.id as user_id,
    u.username,
    u.email,
    u.role,
    u.created_at as join_date,
    COUNT(DISTINCT r.id) as total_rooms,
    COUNT(DISTINCT d.id) as total_devices,
    COUNT(DISTINCT a.id) as total_automations,
    COUNT(DISTINCT CASE WHEN d.status = 'on' THEN d.id END) as active_devices,
    COUNT(DISTINCT s.id) as security_events,
    MAX(d.last_updated) as last_device_activity,
    (SELECT COALESCE(SUM(el.cost_usd), 0) 
     FROM energy_logs el 
     JOIN devices dev ON el.device_id = dev.id 
     WHERE dev.user_id = u.id 
     AND DATE(el.log_time) = CURRENT_DATE) as today_energy_cost
FROM users u
LEFT JOIN rooms r ON u.id = r.user_id
LEFT JOIN devices d ON u.id = d.user_id
LEFT JOIN automations a ON u.id = a.user_id
LEFT JOIN security_logs s ON u.id = s.user_id
GROUP BY u.id, u.username, u.email, u.role, u.created_at
ORDER BY u.created_at DESC;

-- Comment for the view
COMMENT ON VIEW user_activity IS 'Shows comprehensive user statistics and activity summary';