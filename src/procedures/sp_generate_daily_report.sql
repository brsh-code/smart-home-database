-- Stored Procedure: Generate Daily Report
CREATE OR REPLACE PROCEDURE sp_generate_daily_report(
    p_user_id UUID,
    p_report_date DATE DEFAULT CURRENT_DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    report_data RECORD;
BEGIN
    -- Get user info
    SELECT username, email INTO report_data FROM users WHERE id = p_user_id;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'DAILY REPORT FOR %', p_report_date;
    RAISE NOTICE 'User: % (%)', report_data.username, report_data.email;
    RAISE NOTICE '========================================';
    
    -- Device Summary
    RAISE NOTICE '';
    RAISE NOTICE '📊 DEVICE SUMMARY:';
    RAISE NOTICE '------------------';
    
    FOR report_data IN
        SELECT 
            type,
            COUNT(*) as total,
            COUNT(CASE WHEN status = 'on' THEN 1 END) as active,
            COUNT(CASE WHEN status = 'off' THEN 1 END) as inactive
        FROM devices 
        WHERE user_id = p_user_id
        GROUP BY type
        ORDER BY type
    LOOP
        RAISE NOTICE '%-12s: %d total, %d active, %d inactive', 
            report_data.type, report_data.total, report_data.active, report_data.inactive;
    END LOOP;
    
    -- Energy Usage
    RAISE NOTICE '';
    RAISE NOTICE '⚡ ENERGY USAGE:';
    RAISE NOTICE '----------------';
    
    SELECT 
        COALESCE(SUM(power_consumed_kwh), 0),
        COALESCE(SUM(cost_usd), 0)
    INTO report_data
    FROM energy_logs el
    JOIN devices d ON el.device_id = d.id
    WHERE d.user_id = p_user_id
    AND DATE(el.log_time) = p_report_date;
    
    RAISE NOTICE 'Total kWh: %', report_data.sum;
    RAISE NOTICE 'Total Cost: $%', report_data.cost_usd;
    
    -- Security Alerts
    RAISE NOTICE '';
    RAISE NOTICE '🔒 SECURITY ALERTS:';
    RAISE NOTICE '------------------';
    
    FOR report_data IN
        SELECT 
            severity,
            COUNT(*) as count
        FROM security_logs s
        JOIN devices d ON s.device_id = d.id
        WHERE d.user_id = p_user_id
        AND DATE(s.created_at) = p_report_date
        GROUP BY severity
        ORDER BY 
            CASE severity
                WHEN 'critical' THEN 1
                WHEN 'high' THEN 2
                WHEN 'medium' THEN 3
                WHEN 'low' THEN 4
            END
    LOOP
        RAISE NOTICE '%-10s: %d alerts', report_data.severity, report_data.count;
    END LOOP;
    
    -- Automation Activity
    RAISE NOTICE '';
    RAISE NOTICE '🤖 AUTOMATION ACTIVITY:';
    RAISE NOTICE '----------------------';
    
    SELECT COUNT(*) INTO report_data.count
    FROM automations 
    WHERE user_id = p_user_id 
    AND is_active = TRUE;
    
    RAISE NOTICE 'Active Automations: %', report_data.count;
    
    SELECT COUNT(*) INTO report_data.count
    FROM automations 
    WHERE user_id = p_user_id 
    AND DATE(last_triggered) = p_report_date;
    
    RAISE NOTICE 'Triggered Today: %', report_data.count;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Report generated at: %', CURRENT_TIMESTAMP;
    RAISE NOTICE '========================================';
    
END;
$$;

-- Example usage:
-- CALL sp_generate_daily_report('user-uuid-here');