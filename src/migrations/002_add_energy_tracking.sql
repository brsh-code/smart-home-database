-- Migration 002: Add Energy Tracking Features
-- Adds views, functions, and enhanced tracking for energy usage

-- Create energy views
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

-- Create energy functions
CREATE OR REPLACE FUNCTION calculate_daily_energy_cost(user_uuid UUID)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    total_cost DECIMAL(10,2);
BEGIN
    SELECT COALESCE(SUM(el.cost_usd), 0)
    INTO total_cost
    FROM energy_logs el
    JOIN devices d ON el.device_id = d.id
    WHERE d.user_id = user_uuid
    AND DATE(el.log_time) = CURRENT_DATE;
    
    RETURN total_cost;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION calculate_device_energy_usage(
    device_uuid UUID,
    start_date DATE,
    end_date DATE
)
RETURNS TABLE (
    date DATE,
    total_kwh DECIMAL,
    total_cost DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        DATE(e.log_time) as date,
        SUM(e.power_consumed_kwh) as total_kwh,
        SUM(e.cost_usd) as total_cost
    FROM energy_logs e
    WHERE e.device_id = device_uuid
    AND e.log_time BETWEEN start_date AND end_date
    GROUP BY DATE(e.log_time)
    ORDER BY date;
END;
$$ LANGUAGE plpgsql;

-- Add cost calculation trigger
CREATE OR REPLACE FUNCTION trg_calculate_energy_cost()
RETURNS TRIGGER AS $$
BEGIN
    -- Calculate cost based on power consumption and duration
    -- Assuming electricity rate of $0.12 per kWh
    IF NEW.power_consumed_kwh IS NOT NULL AND NEW.duration_minutes IS NOT NULL THEN
        NEW.cost_usd := (NEW.power_consumed_kwh * 0.12);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_calculate_energy_cost
BEFORE INSERT OR UPDATE ON energy_logs
FOR EACH ROW
EXECUTE FUNCTION trg_calculate_energy_cost();

-- Log migration
INSERT INTO _migrations (version, description, applied_at) 
VALUES ('002', 'Added energy tracking views and functions', CURRENT_TIMESTAMP);

COMMENT ON VIEW device_summary IS 'Shows comprehensive device information including room and user details';
COMMENT ON VIEW daily_energy_consumption IS 'Shows daily energy consumption by device for the last 30 days';
COMMENT ON FUNCTION calculate_daily_energy_cost IS 'Calculates daily energy cost for a user';
COMMENT ON FUNCTION calculate_device_energy_usage IS 'Calculates energy usage for a device over a date range';