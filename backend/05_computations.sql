-- ============================
-- Vue de calcul des soldes des participants
-- ============================
CREATE OR REPLACE VIEW tricount_balances AS
SELECT
    p.tricount_id,
    p.user_id,
    -- Somme des montants avancés (initiés par l'utilisateur)
    COALESCE(SUM(
                     CASE
                         WHEN op.initiator_id = p.user_id THEN op.amount
                         ELSE 0
                         END
             ), 0) -
        -- Somme des parts dues par l'utilisateur
    COALESCE(SUM(
                     CASE
                         WHEN os.user_id = p.user_id THEN (op.amount * os.weight::decimal / NULLIF(sum_w.total_weight, 0))
                         ELSE 0
                         END
             ), 0) AS balance
FROM participants p
         LEFT JOIN operations op ON op.tricount_id = p.tricount_id
         LEFT JOIN operation_shares os ON os.operation_id = op.id
         LEFT JOIN (
    SELECT operation_id, SUM(weight) AS total_weight
    FROM operation_shares
    GROUP BY operation_id
) sum_w ON sum_w.operation_id = op.id
GROUP BY p.tricount_id, p.user_id;




CREATE OR REPLACE FUNCTION get_user_total_expenses(tricount int, user_id int)
    RETURNS numeric AS $$
BEGIN
    RETURN (
        SELECT COALESCE(SUM(amount), 0)
        FROM operations
        WHERE operations.tricount_id = tricount AND operations.initiator = user_id
    );
END;
$$ LANGUAGE plpgsql STABLE;

