-- 1. Negative/invalid claim amounts
SELECT claim_id, member_id, provider_id, claim_amount
FROM claims
WHERE claim_amount <= 0;

-- 2. Future-dated claims
SELECT claim_id, claim_date, claim_amount
FROM claims
WHERE claim_date > CURRENT_DATE;

-- 3. Claims linked to inactive/ineligible members
SELECT c.claim_id, c.member_id, m.eligibility_status, c.claim_date, c.claim_amount
FROM claims c
JOIN members m ON c.member_id = m.member_id
WHERE m.eligibility_status != 'ACTIVE';

-- 4. Duplicate claims
SELECT member_id, provider_id, claim_date, claim_amount, COUNT(*) AS duplicate_count
FROM claims
GROUP BY member_id, provider_id, claim_date, claim_amount
HAVING COUNT(*) > 1;

-- 5. Orphaned claims
SELECT c.claim_id
FROM claims c
LEFT JOIN members m ON c.member_id = m.member_id
WHERE m.member_id IS NULL;

-- 6. Missing/null critical fields
SELECT claim_id
FROM claims
WHERE diagnosis_code IS NULL OR procedure_code IS NULL OR claim_amount IS NULL;
