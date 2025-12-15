-- Migration 003: Add Automation Features
-- Adds automation-related views, functions, and triggers

-- Create automation views
CREATE OR REPLACE VIEW automation_status AS
SELECT 
    a.id,
    a.name,
    a.description,
    a.trigger_type,
    a.is_active,
    a.last_triggered,
    u.username,
    COUNT(DISTINCT jsonb_array_elements_text(a.actions->>'device_id')) as affected_devices,
    CASE 
        WHEN a.last_triggered IS NULL THEN 'Never triggered'
        WHEN a.last_triggered > CURRENT_TIMESTAMP - INTERVAL '1 day' THEN 'Recently active'
        ELSE 'Inactive'
    END as activity_status
FROM automations a
JOIN users u ON a.user_id = u.id
GROUP BY a.id, a.name, a.description, a.trigger_type, a.is_active, a.last_triggered, u.username
ORDER BY a.last_triggered DESC NULLS LAST;

-- Create automation functions
CREATE OR REPLACE FUNCTION trigger_automation(automation_uuid UUID)
RETURNS BOOLEAN AS $$
DECLARE
    automation_record RECORD;
    action_record RECORD;
    device_count INTEGER := 0;
BEGIN
    -- Get automation details
    SELECT * INTO automation_record 
    FROM automations 
    WHERE id = automation_uuid 
    AND is_active = TRUE;
    
    IF NOT FOUND THEN
        RETURN FALSE;
    END IF;
    
    -- Parse and execute each action
    FOR action_record IN 
        SELECT * FROM jsonb_array_elements(automation_record.actions)
    LOOP
        -- Update device status based on action
        UPDATE devices 
        SET status = action_record->>'action',
            last_updated = CURRENT_TIMESTAMP
        WHERE id = (action_record->>'device_id')::UUID;
        
        device_count := device_count + 1;
    END LOOP;
    
    -- Update last_triggered timestamp
    UPDATE automations 
    SET last_triggered = CURRENT_TIMESTAMP,
        trigger_count = COALESCE(trigger_count, 0) + 1
    WHERE id = automation_uuid;
    
    RETURN device_count > 0;
    
    EXCEPTION
        WHEN others THEN
            RETURN FALSE;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION check_automation_triggers()
RETURNS VOID AS $$
DECLARE
    automation_record RECORD;
BEGIN
    -- Check time-based automations
    FOR automation_record IN
        SELECT * FROM automations 
        WHERE is_active = TRUE 
        AND trigger_type = 'time'
        AND (
            -- Check if it's time to trigger (simplified logic)
            (trigger_condition->>'time')::TIME = CURRENT_TIME
            OR (
                last_triggered IS NULL 
                AND (trigger_condition->>'on_create')::BOOLEAN = TRUE
            )
        )
    LOOP
        PERFORM trigger_automation(automation_record.id);
    END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Create automation triggers
CREATE OR REPLACE FUNCTION trg_after_device_update()
RETURNS TRIGGER AS $$
BEGIN
    -- Check for device-based automations
    PERFORM check_automation_triggers();
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_after_device_update
AFTER UPDATE OF status ON devices
FOR EACH STATEMENT
EXECUTE FUNCTION trg_after_device_update();

-- Create scheduled job table (simplified)
CREATE TABLE IF NOT EXISTS scheduled_jobs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    job_type VARCHAR(50) NOT NULL,
    cron_expression VARCHAR(50),
    last_run TIMESTAMP,
    next_run TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO scheduled_jobs (job_type, cron_expression, is_active) VALUES
('check_automations', '*/5 * * * *', TRUE),  -- Every 5 minutes
('cleanup_old_logs', '0 2 * * *', TRUE),     -- Daily at 2 AM
('generate_reports', '0 0 * * *', TRUE);     -- Daily at midnight

-- Log migration
INSERT INTO _migrations (version, description, applied_at) 
VALUES ('003', 'Added automation features and scheduled jobs', CURRENT_TIMESTAMP);

COMMENT ON VIEW automation_status IS 'Shows automation status and activity information';
COMMENT ON FUNCTION trigger_automation IS 'Triggers a specific automation by ID';
COMMENT ON FUNCTION check_automation_triggers IS 'Checks and triggers time-based automations';
COMMENT ON TABLE scheduled_jobs IS 'Stores scheduled job configurations';