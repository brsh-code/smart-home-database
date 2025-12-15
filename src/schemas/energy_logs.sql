-- Energy logs table schema
CREATE TABLE energy_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    device_id UUID REFERENCES devices(id) ON DELETE CASCADE,
    power_consumed_kwh DECIMAL(10,4) NOT NULL,
    voltage DECIMAL(6,2),
    current_amps DECIMAL(6,2),
    cost_usd DECIMAL(8,4),
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    duration_minutes INTEGER DEFAULT 1
);

-- Indexes for energy logs
CREATE INDEX idx_energy_logs_device_id ON energy_logs(device_id);
CREATE INDEX idx_energy_logs_log_time ON energy_logs(log_time);
CREATE INDEX idx_energy_logs_device_time ON energy_logs(device_id, log_time);

-- Create time-series partition by month (for large datasets)
CREATE TABLE energy_logs_y2024m01 PARTITION OF energy_logs
FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');

-- Function to calculate device energy usage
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