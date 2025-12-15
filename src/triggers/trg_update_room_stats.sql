-- Trigger: Update Room Statistics
CREATE OR REPLACE FUNCTION trg_update_room_stats()
RETURNS TRIGGER AS $$
BEGIN
    -- When device status changes, update room temperature/humidity averages
    IF TG_OP = 'UPDATE' AND NEW.status != OLD.status THEN
        -- Update room's last activity timestamp
        UPDATE rooms 
        SET temperature = (
            SELECT AVG(
                CASE 
                    WHEN d.type = 'thermostat' AND d.settings->>'temperature' ~ '^\d+\.?\d*$' 
                    THEN (d.settings->>'temperature')::DECIMAL 
                    ELSE NULL 
                END
            )
            FROM devices d
            WHERE d.room_id = NEW.room_id
            AND d.status = 'on'
        )
        WHERE id = NEW.room_id
        AND (
            SELECT COUNT(*) 
            FROM devices 
            WHERE room_id = NEW.room_id 
            AND type = 'thermostat' 
            AND status = 'on'
        ) > 0;
    END IF;
    
    -- When device is added to a room
    IF TG_OP = 'INSERT' THEN
        -- Increment device count (virtual, for reporting)
        -- This would be handled by a materialized view in production
        NULL;
    END IF;
    
    -- When device is removed from a room
    IF TG_OP = 'DELETE' THEN
        -- Decrement device count
        NULL;
    END IF;
    
    RETURN NULL; -- AFTER trigger returns NULL
END;
$$ LANGUAGE plpgsql;

-- Attach trigger to devices table
CREATE TRIGGER trigger_update_room_stats
AFTER INSERT OR UPDATE OF status OR DELETE ON devices
FOR EACH ROW
EXECUTE FUNCTION trg_update_room_stats();

-- Comment for the trigger
COMMENT ON TRIGGER trigger_update_room_stats ON devices IS 'Maintains room statistics based on device changes';