ALTER TABLE claims ADD COLUMN IF NOT EXISTS is_flagged BOOLEAN DEFAULT FALSE;
ALTER TABLE claims ADD COLUMN IF NOT EXISTS flag_reason VARCHAR(200);

CREATE OR REPLACE FUNCTION flag_bad_claims()
RETURNS INTEGER AS $$
DECLARE
    flagged_count INTEGER := 0;
BEGIN
    UPDATE claims SET is_flagged = FALSE, flag_reason = NULL;

    UPDATE claims
    SET is_flagged = TRUE, flag_reason = 'INVALID_AMOUNT'
    WHERE claim_amount <= 0;

    UPDATE claims
    SET is_flagged = TRUE,
        flag_reason = CASE WHEN flag_reason IS NULL THEN 'FUTURE_DATE'
                            ELSE flag_reason || ', FUTURE_DATE' END
    WHERE claim_date > CURRENT_DATE;

    UPDATE claims c
    SET is_flagged = TRUE,
        flag_reason = CASE WHEN c.flag_reason IS NULL THEN 'INACTIVE_MEMBER'
                            ELSE c.flag_reason || ', INACTIVE_MEMBER' END
    FROM members m
    WHERE c.member_id = m.member_id AND m.eligibility_status != 'ACTIVE';

    SELECT COUNT(*) INTO flagged_count FROM claims WHERE is_flagged = TRUE;

    RETURN flagged_count;
END;
$$ LANGUAGE plpgsql;
