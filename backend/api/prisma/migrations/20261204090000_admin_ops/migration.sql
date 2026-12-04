-- WA-P7-E01 / BE-P7-E02: staff can lock an account; the audit table becomes append-only.

ALTER TABLE "User" ADD COLUMN "lockedAt" TIMESTAMPTZ;

-- AuditEvent rows are never changed or removed by the app. The only way past the
-- trigger is the transaction-local switch `freeva.audit_purge`, which no app code
-- sets; disposable integration-test databases use it to clean their fixtures.
CREATE FUNCTION "audit_event_append_only"() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' AND current_setting('freeva.audit_purge', true) = 'on' THEN
    RETURN OLD;
  END IF;
  RAISE EXCEPTION 'AuditEvent is append-only' USING ERRCODE = '42501';
END;
$$;

CREATE TRIGGER "AuditEvent_append_only"
BEFORE UPDATE OR DELETE ON "AuditEvent"
FOR EACH ROW EXECUTE FUNCTION "audit_event_append_only"();

CREATE TRIGGER "AuditEvent_no_truncate"
BEFORE TRUNCATE ON "AuditEvent"
FOR EACH STATEMENT EXECUTE FUNCTION "audit_event_append_only"();
