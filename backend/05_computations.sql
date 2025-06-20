-- ============================
-- Vue de calcul du total de dépense d'un Tricount
-- ============================

CREATE OR REPLACE VIEW tricount_total_expenses AS
SELECT tricount_id, SUM(amount) AS total_expenses
FROM operations
GROUP BY tricount_id;

-- ============================
-- Vue : total des dépenses à la charge de chaque utilisateur dans un tricount
-- ============================

CREATE OR REPLACE VIEW user_total_expenses AS
SELECT
    o.tricount_id,
    r.user_id,
    ROUND(SUM(o.amount * r.weight / total_weight)::numeric, 2) AS my_total
FROM repartitions r
         JOIN operations o ON o.id = r.operation_id
         JOIN (
    SELECT operation_id, SUM(weight) AS total_weight
    FROM repartitions
    GROUP BY operation_id
) rw ON rw.operation_id = r.operation_id
GROUP BY o.tricount_id, r.user_id;


-- ============================
-- Vue de calcul des soldes des participants
-- ============================
