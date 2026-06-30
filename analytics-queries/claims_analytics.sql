-- 1. Monthly claims trend
SELECT 
    DATE_TRUNC('month', claim_date) AS claim_month,
    COUNT(*) AS total_claims,
    SUM(claim_amount) AS total_amount
FROM claims
WHERE is_flagged = FALSE
GROUP BY claim_month
ORDER BY claim_month;

-- 2. Top 10 providers by claim volume
SELECT 
    p.provider_name, p.specialty,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claim_amount) AS total_billed
FROM claims c
JOIN providers p ON c.provider_id = p.provider_id
WHERE c.is_flagged = FALSE
GROUP BY p.provider_id, p.provider_name, p.specialty
ORDER BY total_claims DESC
LIMIT 10;

-- 3. Rejection rate by specialty
SELECT 
    p.specialty,
    COUNT(*) AS total_claims,
    SUM(CASE WHEN c.claim_status = 'REJECTED' THEN 1 ELSE 0 END) AS rejected_claims,
    ROUND(100.0 * SUM(CASE WHEN c.claim_status = 'REJECTED' THEN 1 ELSE 0 END) / COUNT(*), 2) AS rejection_rate_pct
FROM claims c
JOIN providers p ON c.provider_id = p.provider_id
GROUP BY p.specialty
ORDER BY rejection_rate_pct DESC;

-- 4. Running total of claim amount over time
WITH monthly_totals AS (
    SELECT DATE_TRUNC('month', claim_date) AS claim_month, SUM(claim_amount) AS monthly_amount
    FROM claims
    WHERE is_flagged = FALSE
    GROUP BY claim_month
)
SELECT 
    claim_month, 
    monthly_amount,
    SUM(monthly_amount) OVER (ORDER BY claim_month) AS running_total
FROM monthly_totals
ORDER BY claim_month;
