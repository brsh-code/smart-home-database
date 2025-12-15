-- Stored Procedure: Calculate Energy Usage
CREATE OR REPLACE PROCEDURE sp_calculate_energy_usage(
    p_user_id UUID,
    p_start_date DATE DEFAULT CURRENT_DATE - INTERVAL '7 days',
    p_end_date DATE DEFAULT CURRENT_DATE,
    OUT total_kwh DECIMAL,
    OUT total_cost DECIMAL,
    OUT avg_daily_kwh DECIMAL,
    OUT message VARCHAR
)
LANGUAGE plpgsql
AS $$
DECLARE
    days_count INTEGER;
BEGIN
    -- Calculate number of days
    days_count := (p_end_date - p_start_date) + 1;
    
    -- Calculate totals
    SELECT 
        COALESCE(SUM(el.power_consumed_kwh), 0),
        COALESCE(SUM(el.cost_usd), 0)
    INTO total_kwh, total_cost
    FROM energy_logs el
    JOIN devices d ON el.device_id = d.id
    WHERE d.user_id = p_user_id
    AND DATE(el.log_time) BETWEEN p_start_date AND p_end_date;
    
    -- Calculate daily average
    IF days_count > 0 THEN
        avg_daily_kwh := total_kwh / days_count;
    ELSE
        avg_daily_kwh := 0;
    END IF;
    
    -- Set success message
    message := 'Energy usage calculated for period ' || p_start_date || ' to ' || p_end_date;
    
    EXCEPTION
        WHEN others THEN
            total_kwh := 0;
            total_cost := 0;
            avg_daily_kwh := 0;
            message := 'Error calculating energy usage: ' || SQLERRM;
END;
$$;

-- Example usage:
-- CALL sp_calculate_energy_usage('user-uuid-here', '2024-01-01', '2024-01-07', NULL, NULL, NULL, NULL);