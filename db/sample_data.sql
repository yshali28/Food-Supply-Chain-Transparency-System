-- sample_data.sql

-- Farmers
INSERT INTO farmers (name, contact, location) VALUES ('GreenFarm Co', 'greenfarm@example.com', 'Village A');
INSERT INTO farmers (name, contact, location) VALUES ('Valley Orchards', 'valley@example.com', 'Valley B');

-- Retailers
INSERT INTO retailers (name, contact, location) VALUES ('FreshMart', 'fresh@example.com', 'City Center');
INSERT INTO retailers (name, contact, location) VALUES ('DailyGrocer', 'daily@example.com', 'Town Market');

-- Consumers
INSERT INTO consumers (name, contact) VALUES ('Alice', 'alice@sample.com');
INSERT INTO consumers (name, contact) VALUES ('Bob', 'bob@sample.com');

-- Admins -- password_hash must be produced by your app; put placeholder
INSERT INTO admins (username, password_hash) VALUES ('admin', 'HASH_PLACEHOLDER');

-- Products
INSERT INTO products (name, category) VALUES ('Tomato', 'vegetable');
INSERT INTO products (name, category) VALUES ('Apple', 'fruit');
INSERT INTO products (name, category) VALUES ('Milk', 'dairy');

COMMIT;

-- Batches
INSERT INTO batches (batch_code, product_id, farmer_id, production_date, expiry_date, quantity)
VALUES ('BATCH-TOM-001', 1, 1, TO_DATE('2025-10-10','YYYY-MM-DD'), TO_DATE('2025-10-20','YYYY-MM-DD'), 100);

INSERT INTO batches (batch_code, product_id, farmer_id, production_date, expiry_date, quantity)
VALUES ('BATCH-APP-001', 2, 2, TO_DATE('2025-10-05','YYYY-MM-DD'), TO_DATE('2025-11-05','YYYY-MM-DD'), 50);

INSERT INTO batches (batch_code, product_id, farmer_id, production_date, expiry_date, quantity)
VALUES ('BATCH-MLK-001', 3, 1, TO_DATE('2025-10-25','YYYY-MM-DD'), TO_DATE('2025-10-30','YYYY-MM-DD'), 200);

COMMIT;

-- Transactions (moving tomato batch to retailer)
INSERT INTO transactions (batch_id, from_role, to_role, to_entity_id, quantity, location)
VALUES (1, 'farmer', 'retailer', 1, 100, 'Route 12');

-- Sensor logs (normal)
INSERT INTO sensor_logs (batch_id, temperature_c, humidity, gps_location, note)
VALUES (1, 12.5, 60, '12.9716N,77.5946E', 'Good');

-- Sensor log showing potential spoilage (high temp) for milk
INSERT INTO sensor_logs (batch_id, temperature_c, humidity, gps_location, note)
VALUES (3, 18.0, 70, '12.9716N,77.6000E', 'Temperature exceeded threshold');

COMMIT;
