-- Daily Energy Consumption View
CREATE OR REPLACE VIEW daily_energy_consumption AS
SELECT 
    DATE(el.log_time) as consumption_date,
    d.name as device_name,
    d.type as device_type,
    r.name as room_name,
    u.username,
    SUM(el.power_consumed_kwh) as total_kwh,
    SUM(el.cost_usd) as total_cost,
    COUNT(*) as log_count,
    AVG(el.power_consumed_kwh) as avg_kwh_per_log
FROM energy_logs el
JOIN devices d ON el.device_id = d.id
JOIN rooms r ON d.room_id = r.id
JOIN users u ON d.user_id = u.id
WHERE el.log_time >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY DATE(el.log_time), d.name, d.type, r.name, u.username
ORDER BY consumption_date DESC, total_kwh DESC;

-- Comment for the view
COMMENT ON VIEW daily_energy_consumption IS 'Shows daily energy consumption by device for the last 30 days';