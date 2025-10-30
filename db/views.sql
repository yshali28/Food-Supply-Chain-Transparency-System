-- =======================================================
-- views.sql (Final version)
-- =======================================================

-- Provenance Tracking: Which farmer produced which product batch
CREATE OR REPLACE VIEW v_batch_provenance AS
SELECT 
    b.batch_id, 
    b.batch_code, 
    p.name AS product_name, 
    p.category, 
    f.name AS farmer_name,
    b.production_date, 
    b.expiry_date, 
    b.quantity, 
    b.status, 
    b.created_at
FROM batches b
JOIN products p ON b.product_id = p.product_id
JOIN farmers f ON b.farmer_id = f.farmer_id;

-- Latest Sensor Data: One latest log per batch
CREATE OR REPLACE VIEW v_latest_sensor AS
SELECT 
    s.batch_id, 
    s.log_time, 
    s.temperature_c, 
    s.humidity, 
    s.gps_location, 
    s.note
FROM sensor_logs s
WHERE (s.batch_id, s.log_time) IN (
  SELECT batch_id, MAX(log_time) 
  FROM sensor_logs 
  GROUP BY batch_id
);

-- Dashboard Summary: Simple stats for admin dashboard
CREATE OR REPLACE VIEW v_dashboard_summary AS
SELECT
  (SELECT COUNT(*) FROM batches) AS total_batches,
  (SELECT COUNT(*) FROM batches WHERE status = 'spoiled') AS spoiled_count,
  (SELECT COUNT(*) FROM batches WHERE status = 'recalled') AS recalled_count,
  (SELECT COUNT(*) FROM products WHERE category = 'vegetable') AS veg_count,
  (SELECT COUNT(*) FROM products WHERE category = 'fruit') AS fruit_count,
  (SELECT COUNT(*) FROM products WHERE category = 'dairy') AS dairy_count
FROM DUAL;

-- Active Recalls: Admin can monitor ongoing recalls
CREATE OR REPLACE VIEW v_active_recalls AS
SELECT 
    r.recall_id,
    r.batch_id,
    b.batch_code,
    p.name AS product_name,
    a.username AS issued_by,
    r.reason,
    r.recall_date,
    r.status
FROM recalls r
JOIN batches b ON r.batch_id = b.batch_id
JOIN products p ON b.product_id = p.product_id
JOIN admins a ON r.issued_by_admin = a.admin_id
WHERE r.status = 'active';

-- Batch Status + Latest Sensor Snapshot (for Farmer/Retailer dashboard)
CREATE OR REPLACE VIEW v_batch_status_summary AS
SELECT 
    b.batch_id,
    b.batch_code,
    p.name AS product_name,
    p.category,
    f.name AS farmer_name,
    b.production_date,
    b.expiry_date,
    b.quantity,
    b.status,
    s.log_time AS last_sensor_time,
    s.temperature_c AS last_temperature,
    s.humidity AS last_humidity
FROM batches b
JOIN products p ON b.product_id = p.product_id
JOIN farmers f ON b.farmer_id = f.farmer_id
LEFT JOIN v_latest_sensor s ON s.batch_id = b.batch_id;
/

