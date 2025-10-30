-- procedures_and_triggers.sql
-- =======================================================
-- Procedure 1: Mark a batch as spoiled
-- =======================================================
CREATE OR REPLACE PROCEDURE mark_batch_spoiled(p_batch_id IN NUMBER, p_reason IN VARCHAR2) IS
BEGIN
  UPDATE batches
  SET status = 'spoiled'
  WHERE batch_id = p_batch_id
    AND status != 'recalled';

  INSERT INTO audit_logs (user_role, user_id, action, details)
  VALUES ('system', NULL, 'mark_spoiled', 'Batch ' || TO_CHAR(p_batch_id) || ' marked spoiled. Reason: ' || p_reason);
END;
/
-- =======================================================
-- Procedure 2: Check and handle spoilage
-- =======================================================
CREATE OR REPLACE PROCEDURE check_and_handle_spoilage(p_batch_id IN NUMBER) IS
  v_temp   NUMBER(5,2);
  v_expiry DATE;
BEGIN
  -- Get latest temperature using a subquery that avoids direct table dependency
  SELECT s.temperature_c
  INTO v_temp
  FROM sensor_logs s
  WHERE s.log_id = (
    SELECT MAX(log_id)
    FROM sensor_logs
    WHERE batch_id = p_batch_id
  );

  SELECT expiry_date
  INTO v_expiry
  FROM batches
  WHERE batch_id = p_batch_id;

  -- Spoilage logic
  IF v_temp IS NOT NULL AND v_temp > 15 THEN
    mark_batch_spoiled(p_batch_id, 'High temperature detected: ' || TO_CHAR(v_temp));
  ELSIF v_expiry IS NOT NULL AND v_expiry < SYSDATE THEN
    mark_batch_spoiled(p_batch_id, 'Expired on ' || TO_CHAR(v_expiry, 'YYYY-MM-DD'));
  END IF;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    NULL;
  WHEN OTHERS THEN
    DECLARE
      v_errmsg VARCHAR2(4000);
    BEGIN
      v_errmsg := SQLERRM;
      INSERT INTO audit_logs (user_role, user_id, action, details)
      VALUES ('system', NULL, 'check_spoilage_error', v_errmsg);
    END;
END;
/

-- =======================================================
-- Trigger: After inserting a sensor log, automatically check spoilage
-- =======================================================
CREATE OR REPLACE TRIGGER trg_sensor_log_after_ins
AFTER INSERT ON sensor_logs
FOR EACH ROW
DECLARE
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  -- Run spoilage check for the batch related to this sensor log
  check_and_handle_spoilage(:NEW.batch_id);
  COMMIT;
END;
/

-- =======================================================
-- Procedure 3: Issue Recall
-- =======================================================
CREATE OR REPLACE PROCEDURE issue_recall(p_batch_id IN NUMBER, p_admin_id IN NUMBER, p_reason IN VARCHAR2) IS
BEGIN
  INSERT INTO recalls (batch_id, issued_by_admin, reason)
  VALUES (p_batch_id, p_admin_id, p_reason);

  UPDATE batches
  SET status = 'recalled'
  WHERE batch_id = p_batch_id;

  INSERT INTO audit_logs (user_role, user_id, action, details)
  VALUES ('admin', p_admin_id, 'issue_recall', 'Recall for batch ' || TO_CHAR(p_batch_id) || '. Reason: ' || p_reason);

  COMMIT;
END;
/
