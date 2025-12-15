-- Trigger: Update Device Status
CREATE OR REPLACE FUNCTION trg_update_device_status()
RETURNS TRIGGER AS $$
BEGIN
    -- Update last_updated timestamp
    NEW.last_updated = CURRENT_TIMESTAMP;
    
    -- If device is turning on, create initial energy log
    IF NEW.status = 'on' AND OLD.status != 'on' THEN
        INSERT INTO energy_logs (device_id, power_consumed_kwh, voltage, current_amps)
        VALUES (
            NEW.id,
            NEW.power_consumption_watts * 0.001, -- Convert to kWh for 1 hour
            220.0, -- Default voltage
            NEW.power_consumption_watts / 220.0 -- Calculate current
        );
    END IF;
    
    -- If device is turning off, update the latest energy log
    IF NEW.status = 'off' AND OLD.status != 'off' THEN
        UPDATE energy_logs 
        SET duration_minutes = EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - log_time)) / 60
        WHERE device_id = NEW.id
        AND id = (
            SELECT id 
            FROM energy_logs 
            WHERE device_id = NEW.id 
            ORDER BY log_time DESC 
            LIMIT 1
        );
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Attach trigger to devices table
CREATE TRIGGER trigger_update_device_status
BEFORE UPDATE OF status ON devices
FOR EACH ROW
EXECUTE FUNCTION trg_update_device_status();

-- Comment for the trigger
COMMENT ON TRIGGER trigger_update_device_status ON devices IS 'Updates device timestamp and manages energy logs when status changes';