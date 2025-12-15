-- Stored Procedure: Get User Devices
CREATE OR REPLACE PROCEDURE sp_get_user_devices(
    p_user_id UUID,
    p_device_type VARCHAR DEFAULT NULL,
    p_status VARCHAR DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    device_record RECORD;
BEGIN
    -- Create temporary table for results
    CREATE TEMP TABLE temp_user_devices AS
    SELECT 
        d.id,
        d.name,
        d.type,
        d.status,
        d.power_consumption_watts,
        d.last_updated,
        r.name as room_name,
        r.type as room_type,
        (SELECT COUNT(*) FROM energy_logs el WHERE el.device_id = d.id AND DATE(el.log_time) = CURRENT_DATE) as today_logs,
        (SELECT COALESCE(SUM(el.power_consumed_kwh), 0) FROM energy_logs el WHERE el.device_id = d.id AND DATE(el.log_time) = CURRENT_DATE) as today_energy_kwh
    FROM devices d
    JOIN rooms r ON d.room_id = r.id
    WHERE d.user_id = p_user_id
    AND (p_device_type IS NULL OR d.type = p_device_type)
    AND (p_status IS NULL OR d.status = p_status)
    ORDER BY d.last_updated DESC;
    
    -- Return the results
    FOR device_record IN SELECT * FROM temp_user_devices LOOP
        RAISE NOTICE 'Device: %, Type: %, Status: %, Room: %, Last Updated: %', 
            device_record.name, 
            device_record.type, 
            device_record.status, 
            device_record.room_name,
            device_record.last_updated;
    END LOOP;
    
    -- Drop temporary table
    DROP TABLE temp_user_devices;
END;
$$;

-- Example usage:
-- CALL sp_get_user_devices('user-uuid-here');
-- CALL sp_get_user_devices('user-uuid-here', 'light', 'on');