-- Trigger: Log Security Event
CREATE OR REPLACE FUNCTION trg_log_security_event()
RETURNS TRIGGER AS $$
BEGIN
    -- Check for suspicious patterns
    IF NEW.event_type IN ('motion', 'door_open', 'window_open') THEN
        -- Check for multiple similar events in short time
        IF EXISTS (
            SELECT 1 
            FROM security_logs 
            WHERE device_id = NEW.device_id 
            AND event_type = NEW.event_type 
            AND created_at > CURRENT_TIMESTAMP - INTERVAL '5 minutes'
            AND id != NEW.id
        ) THEN
            -- Increase severity for repeated events
            NEW.severity := 
                CASE 
                    WHEN NEW.severity = 'low' THEN 'medium'
                    WHEN NEW.severity = 'medium' THEN 'high'
                    ELSE NEW.severity
                END;
            
            -- Update description
            NEW.description := NEW.description || ' (REPEATED EVENT)';
        END IF;
    END IF;
    
    -- Auto-acknowledge certain low-severity events after 1 hour
    IF NEW.severity = 'low' THEN
        -- Schedule auto-acknowledgment
        PERFORM pg_sleep(1); -- Placeholder for async job
        -- In production, you'd use a job scheduler
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Attach trigger to security_logs table
CREATE TRIGGER trigger_log_security_event
BEFORE INSERT ON security_logs
FOR EACH ROW
EXECUTE FUNCTION trg_log_security_event();

-- Comment for the trigger
COMMENT ON TRIGGER trigger_log_security_event ON security_logs IS 'Enhances security events with pattern detection and auto-acknowledgment';