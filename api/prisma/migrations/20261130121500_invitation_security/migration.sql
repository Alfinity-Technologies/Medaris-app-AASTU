ALTER TABLE "admin_invitations"
  ADD CONSTRAINT "admin_invitations_acceptance_consistency"
  CHECK (
    ("accepted_at" IS NULL AND "accepted_admin_id" IS NULL)
    OR
    ("accepted_at" IS NOT NULL AND "accepted_admin_id" IS NOT NULL)
  );

ALTER TABLE "admin_invitations"
  ADD CONSTRAINT "admin_invitations_revocation_consistency"
  CHECK ("revoked_at" IS NULL OR "accepted_at" IS NULL);

CREATE OR REPLACE FUNCTION validate_admin_invitation_acceptance()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.accepted_at IS NOT NULL AND NEW.accepted_at IS DISTINCT FROM OLD.accepted_at THEN
    RAISE EXCEPTION 'invitation has already been accepted';
  END IF;

  IF NEW.accepted_at IS NOT NULL THEN
    IF NEW.accepted_at > NEW.expires_at THEN
      RAISE EXCEPTION 'invitation has expired';
    END IF;

    IF NEW.revoked_at IS NOT NULL THEN
      RAISE EXCEPTION 'revoked invitation cannot be accepted';
    END IF;

    IF NEW.accepted_admin_id IS NULL THEN
      RAISE EXCEPTION 'accepted invitation must identify an administrator';
    END IF;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER admin_invitations_acceptance_guard
BEFORE UPDATE OF "accepted_at", "accepted_admin_id", "revoked_at", "expires_at"
ON "admin_invitations"
FOR EACH ROW
EXECUTE FUNCTION validate_admin_invitation_acceptance();
