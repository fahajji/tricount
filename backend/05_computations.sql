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
create or replace function calc_user_balance_for_tricount(tricount_id int)
    returns table (
                      user_id int,
                      paid numeric,
                      due numeric,
                      balance numeric
                  )
as
$$
begin
    return query
        select
            u.id as user_id,
            coalesce(paid_sum::numeric, 0) as paid,
            coalesce(due_sum::numeric, 0) as due,
            coalesce(paid_sum::numeric, 0) - coalesce(due_sum::numeric, 0) as balance
        from users u
                 left join (
            select o.initiator as user_id, sum(o.amount)::numeric as paid_sum
            from operations o
            where o.tricount_id = calc_user_balance_for_tricount.tricount_id
            group by o.initiator
        ) paid on paid.user_id = u.id
                 left join (
            select r.user_id, sum(r.weight * (o.amount / w.total_weight))::numeric as due_sum
            from repartitions r
                     join operations o on o.id = r.operation_id
                     join (
                select operation_id, sum(weight) as total_weight
                from repartitions
                group by operation_id
            ) w on w.operation_id = r.operation_id
            where o.tricount_id = calc_user_balance_for_tricount.tricount_id
            group by r.user_id
        ) due on due.user_id = u.id
        where exists (
            select 1 from participants p where p.user_id = u.id and p.tricount_id = calc_user_balance_for_tricount.tricount_id
        );
end;
$$ language plpgsql stable security definer;

