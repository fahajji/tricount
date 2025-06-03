-- ============================
-- Vue de calcul des soldes des participants
-- ============================
CREATE OR REPLACE VIEW tricount_balances AS
SELECT
    tp.tricount_id,
    tp.user_id,
    COALESCE(SUM(
                     CASE
                         WHEN tp.user_id = o.initiator_id THEN op.amount
                         ELSE 0
                         END
             ), 0) -
    COALESCE(SUM(
                     CASE
                         WHEN os.user_id = tp.user_id THEN (op.amount * os.weight::decimal / sum_w.total_weight)
                         ELSE 0
                         END
             ), 0) AS balance
FROM tricount_participants tp
         LEFT JOIN operations op ON op.tricount_id = tp.tricount_id
         LEFT JOIN operation_shares os ON os.operation_id = op.id
         LEFT JOIN (
    SELECT operation_id, SUM(weight) AS total_weight
    FROM operation_shares
    GROUP BY operation_id
) sum_w ON sum_w.operation_id = op.id
GROUP BY tp.tricount_id, tp.user_id;

-- Note : cette vue suppose que la cohérence des données est assurée par les contraintes/triggers plus haut.