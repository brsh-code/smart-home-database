-- Active Security Alerts View
CREATE OR REPLACE VIEW active_security_alerts AS
SELECT 
    s.id,
    s.event_type,
    s.severity,
    s.description,
    s.created_at,
    d.name as device_name,
    d.type as device_type,
    r.name as room_name,
    u.username as device_owner,
    EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - s.created_at)) / 60 as minutes_ago
FROM security_logs s
LEFT JOIN devices d ON s.device_id = d.id
LEFT JOIN rooms r ON d.room_id = r.id
LEFT JOIN users u ON d.user_id = u.id
WHERE s.acknowledged = FALSE
AND s.created_at >= CURRENT_TIMESTAMP - INTERVAL '24 hours'
ORDER BY 
    CASE s.severity
        WHEN 'critical' THEN 1
        WHEN 'high' THEN 2
        WHEN 'medium' THEN 3
        WHEN 'low' THEN 4
    END,
    s.created_at DESC;

-- Comment for the view
COMMENT ON VIEW active_security_alerts IS 'Shows unacknowledged security alerts from the last 24 hours, sorted by severity';