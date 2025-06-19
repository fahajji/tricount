drop function if exists get_my_tricounts() cascade;

drop type if exists tricount_type cascade;
drop type if exists participant_type cascade;
drop type if exists operation_type cascade;
drop type if exists repartition_type cascade;


-- Étape 2 : Création des types
create type user_type as (
                             id int,
                             email text,
                             full_name text,
                             iban text,
                             role text
                         );
create type repartition_type as (
                                    users int,
                                    weight int
                                );

create type operation_type as (
                                  id int,
                                  title text,
                                  amount numeric,
                                  operation_date date,
                                  initiator int,
                                  created_at timestamp,
                                  repartitions repartition_type[]
                              );

create type participant_type as (
                                    id int,
                                    email text,
                                    full_name text,
                                    iban text,
                                    role text
                                );

create type tricount_type as (
                                 id int,
                                 title text,
                                 description text,
                                 created_at date,
                                 creator int,
                                 participants participant_type[],
                                 operations operation_type[],
                                 total_expenses numeric,
                                 my_total numeric
                             );



/**************************************************************
  Function reset
 **************************************************************/

create or replace function reset_database()
    returns text as
$$
begin
    truncate table repartitions, operations, participants, tricounts restart identity cascade;

    insert into users (id, email, password, full_name, role, iban)
    values
        (1, 'boverhaegen@epfc.eu', '', 'Boris', 'basic_user', null),
        (2, 'bepenelle@epfc.eu', '', 'Benoît', 'basic_user', null),
        (3, 'xapigeolet@epfc.eu', '', 'Xavier', 'basic_user', null),
        (4, 'mamichel@epfc.eu', '', 'Marc', 'basic_user', 'BE12 1234 1234 1234'),
        (5, 'gedielman@epfc.eu', '', 'Geoffrey', 'basic_user', 'BE45 4567 4567 4567'),
        (9, 'admin@epfc.eu', '', 'Admin', 'admin', null)
    on conflict (id) do nothing;

    perform setval('users_id_seq', (select coalesce(max(id), 0) from users));

    insert into tricounts (id, title, description, created_at, creator)
    values
        (1, 'Gers 2022', null, '2024-10-10', 1),
        (2, 'Resto badminton', null, '2024-10-10', 1),
        (4, 'Vacances', 'A la mer du nord', '2024-10-10', 1);

    perform setval('tricounts_id_seq', (select coalesce(max(id), 0) from tricounts));

    insert into participants (tricount_id, user_id)
    values
        (4,2), (4,1), (4,4), (4,3), (2,2), (2,1);

    insert into operations (id, title, amount, operation_date, initiator, created_at, tricount_id)
    values
        (1, 'Colruyt', 100, '2024-10-13', 2, '2024-10-13', 4),
        (2, 'Plein essence', 75, '2024-10-13', 1, '2024-10-13', 4),
        (3, 'Grosses courses LIDL', 212.47, '2024-10-13', 3, '2024-10-13', 4),
        (4, 'Apéros', 31.897456217, '2024-10-13', 1, '2024-10-13', 4),
        (5, 'Boucherie', 25.5, '2024-10-26', 2, '2024-10-26', 4),
        (6, 'Loterie', 35, '2024-10-26', 1, '2024-10-26', 4);

    perform setval('operations_id_seq', (select coalesce(max(id), 0) from operations));

    insert into repartitions (user_id, operation_id, weight)
    values
        (1, 1, 1), (2, 1, 1),
        (1, 2, 1), (2, 2, 1),
        (1, 3, 2), (2, 3, 1), (3, 3, 1),
        (1, 4, 1), (2, 4, 2), (3, 4, 3),
        (1, 5, 2), (2, 5, 1), (3, 5, 1),
        (1, 6, 1), (3, 6, 1);

    RETURN 'Database reset successfully';
end;
$$ language plpgsql security definer;

grant execute on function reset_database() to public;


/**************************************************************
  Function get_my_tricounts
 **************************************************************/

create or replace function get_my_tricounts()
    returns setof tricount_type as
$$
declare
    current_email text := auth.email();
    current_user_id int;
    tricount_row record;
    participant_array participant_type[];
    operation_array operation_type[];
    total_exp numeric := 0;
    my_total numeric := 0;
begin
    if current_email is null then
        raise exception 'JWT manquant ou invalide';
    end if;

    select u.id into current_user_id
    from users u
    where u.email = current_email;

    if current_user_id is null then
        raise exception 'Utilisateur introuvable pour l''email: %', current_email;
    end if;

    for tricount_row in
        select distinct t.id, t.title, t.description, t.created_at, t.creator
        from tricounts t
                 left join participants p on p.tricount_id = t.id
        where t.creator = current_user_id
           or p.user_id = current_user_id
        loop
            -- Participants enrichis
            select array_agg(row(u.id, u.email, u.full_name, u.iban, u.role)::participant_type)
            into participant_array
            from participants p
                     join users u on u.id = p.user_id
            where p.tricount_id = tricount_row.id;

            -- Opérations enrichies
            select array_agg(op_row) into operation_array
            from (
                     select
                         o.id,
                         o.title,
                         o.amount,
                         o.operation_date,
                         o.initiator,
                         o.created_at,
                         (
                             select array_agg(row(r.user_id, r.weight)::repartition_type)
                             from repartitions r
                             where r.operation_id = o.id
                         ) as repartitions
                     from operations o
                     where o.tricount_id = tricount_row.id
                 ) as op_row;

            -- Récupérer total des dépenses via la vue tricount_total_expenses
            select coalesce(total_exp, 0)
            into total_exp
            from tricount_total_expenses
            where tricount_id = tricount_row.id;

            -- Récupérer total dû par l'utilisateur via user_total_expenses
            select coalesce(my_total, 0)
            into my_total
            from user_total_expenses
            where tricount_id = tricount_row.id
              and user_id = current_user_id;

            -- Retour du tricount enrichi avec total_expenses et total_due
            return next (
                         tricount_row.id,
                         tricount_row.title,
                         tricount_row.description,
                         tricount_row.created_at,
                         tricount_row.creator,
                         participant_array,
                         operation_array,
                         total_exp::numeric,
                         my_total::numeric
                )::tricount_type;

        end loop;
end;
$$ language plpgsql stable security definer;

grant execute on function get_my_tricounts() to public;



/**************************************************************
  Function get_user_data
 **************************************************************/

create or replace function get_user_data()
    returns user_type
as
$$
declare
    current_email text := auth.email();
    user_record user_type;
begin
    if current_email is null then
        raise exception 'JWT manquant ou invalide';
    end if;

    select u.id, u.email, u.full_name, u.iban, u.role
    into user_record
    from users u
    where u.email = current_email;

    if user_record.id is null then
        raise exception 'Utilisateur introuvable pour l''email: %', current_email;
    end if;

    return user_record;
end;
$$ language plpgsql stable security definer;

grant execute on function get_user_data() to authenticated;


/**************************************************************
  Function check_email_available
 **************************************************************/

create or replace function check_email_available(
    email text,
    user_id int default null  -- paramètre optionnel
)
    returns boolean as
$$
declare
    cnt int;
begin
    select count(*) into cnt
    from users
    where users.email = check_email_available.email  -- Désambiguïsation nécessaire
      and (user_id is null or users.id <> check_email_available.user_id);

    return cnt = 0;
end;
$$ language plpgsql stable security definer;

grant execute on function check_email_available(text, int) to public;



/**************************************************************
  Function check_full_name_available
 **************************************************************/

create or replace function check_full_name_available(
    full_name text,
    user_id int default null
)
    returns boolean as
$$
declare
    cnt int;
begin
    select count(*) into cnt
    from users
    where users.full_name = check_full_name_available.full_name
      and (check_full_name_available.user_id is null or users.id <> check_full_name_available.user_id);

    return cnt = 0;
end;
$$ language plpgsql stable security definer;

grant execute on function check_full_name_available(text, int) to public;

/**************************************************************
  Function get_all_users
 **************************************************************/

create or replace function get_all_users()
    returns table (
                      id int,
                      email varchar,
                      full_name varchar,
                      iban varchar,
                      role role_type
                  )
as
$$
begin
    return query
        select users.id, users.email, users.full_name, users.iban, users.role
        from users;
end;
$$ language plpgsql stable security definer;

grant execute on function get_all_users() to authenticated;


/**************************************************************
  Function check_tricount_title_available
 **************************************************************/

create or replace function check_tricount_title_available(
    title text,
    tricount_id int default null
)
    returns boolean as
$$
declare
    cnt int;
begin
    select count(*) into cnt
    from tricounts
    where lower(tricounts.title) = lower(check_tricount_title_available.title)
      and (check_tricount_title_available.tricount_id is null or tricounts.id <> check_tricount_title_available.tricount_id);

    return cnt = 0;
end;
$$ language plpgsql stable security definer;

grant execute on function check_tricount_title_available(text, int) to authenticated;

/**************************************************************
  Function save_tricount
 **************************************************************/

create or replace function save_tricount(
    id int,
    title text,
    description text,
    participants int[]
)
    returns tricount_type as
$$
declare
    v_new tricounts;
    v_created_at timestamp := now();
    v_email text := auth.email();
    v_creator int;
    v_participants participant_type[] := '{}';
    v_operations operation_type[] := '{}';
    p int;
    v_existing_participants int[];
    v_total_expenses numeric := 0;
    v_my_total numeric := 0;
begin
    if v_email is null then
        raise exception 'authentication required';
    end if;

    -- Récupère l'id de l'utilisateur connecté
    select u.id into v_creator from users u where u.email = v_email;

    if v_creator is null then
        raise exception 'user not found for email %', v_email;
    end if;

    -- Création ou mise à jour du tricount
    if id is null or id = 0 then
        insert into tricounts(title, description, created_at, creator)
        values (title, description, v_created_at, v_creator)
        returning * into v_new;
    else
        update tricounts
        set title = save_tricount.title,
            description = save_tricount.description
        where tricounts.id = save_tricount.id and creator = v_creator
        returning * into v_new;

        if not found then
            raise exception 'Aucun tricount avec id % trouvé ou vous n''êtes pas le créateur', id;
        end if;
    end if;

    -- Protection : le créateur ne peut pas être retiré des participants (que en update)
    if participants is not null then
        if id is not null and id != 0 then
            if not v_creator = any(participants) then
                raise exception 'You cannot remove the participation of the owner of a tricount';
            end if;

            -- Supprime les participants actuels sauf le créateur
            delete from participants
            where tricount_id = v_new.id and user_id <> v_creator;
        end if;

        -- Ajoute tous les participants (y compris le créateur si ce n’est pas déjà fait)
        foreach p in array participants loop
                insert into participants(tricount_id, user_id)
                values (v_new.id, p)
                on conflict do nothing;
            end loop;
    end if;

    -- Charger les participants enrichis
    select array_agg(row(u.id, u.email, u.full_name, u.iban, u.role)::participant_type)
    into v_participants
    from participants p
             join users u on u.id = p.user_id
    where p.tricount_id = v_new.id;

    return (
            v_new.id,
            v_new.title,
            v_new.description,
            v_new.created_at,
            v_new.creator,
            v_participants,
            v_operations,
            v_total_expenses,  
            v_my_total        
        )::tricount_type;
end;
$$ language plpgsql volatile security definer;


grant execute on function save_tricount(int, text, text, int[]) to authenticated;



/**************************************************************
  Function delete_tricount
 **************************************************************/

create or replace function delete_tricount(
    tricount_id int
)
    returns int as
$$
declare
    v_tricount tricounts;
    v_email text := auth.email(); -- récupère l'email de l'utilisateur connecté
    v_user_id int;
begin
    -- Récupère l'ID de l'utilisateur à partir de son email
    select id into v_user_id
    from users
    where email = v_email;

    if not found then
        raise exception 'access denied'
            using errcode = 'P0001';
    end if;

    -- Vérifie que le tricount existe
    select * into v_tricount
    from tricounts
    where id = tricount_id;

    if not found then
        raise exception 'tricount not found'
            using errcode = 'P0001';
    end if;

    -- Vérifie que l'utilisateur est bien le créateur
    if v_tricount.creator <> v_user_id then
        raise exception 'access denied'
            using errcode = 'P0001';
    end if;

    -- Supprime le tricount
    delete from tricounts
    where id = tricount_id;

    return 1;
end;
$$ language plpgsql volatile security definer;

grant execute on function delete_tricount(int) to authenticated;

/**************************************************************
  Function delete_tricount
 **************************************************************/

create or replace function save_operation(
    id int,
    title text,
    amount numeric,
    operation_date date,
    tricount_id int,
    initiator int,
    repartitions jsonb
)
    returns jsonb as
$$
declare
    v_op operations;
    v_created_at timestamp := now();
    v_id int := id;
    v_title text := title;
    v_amount numeric := amount;
    v_operation_date date := operation_date;
    v_tricount_id int := tricount_id;
    v_initiator int := initiator;
begin
    if jsonb_array_length(repartitions) = 0 then
        raise exception 'An operation must have at least one repartition';
    end if;

    if v_id is null or v_id = 0 then
        insert into operations(title, amount, operation_date, tricount_id, initiator, created_at)
        values (v_title, v_amount, v_operation_date, v_tricount_id, v_initiator, v_created_at)
        returning * into v_op;
    else
        update operations o
        set title = v_title,
            amount = v_amount,
            operation_date = v_operation_date,
            tricount_id = v_tricount_id,
            initiator = v_initiator
        where o.id = v_id
        returning * into v_op;

        if not found then
            raise exception 'Operation not found';
        end if;

        delete from repartitions r where r.operation_id = v_id;
    end if;

    -- Insérer les répartitions
    insert into repartitions(operation_id, user_id, weight)
    select v_op.id,
           (r ->> 'user')::int,
           (r ->> 'weight')::int
    from jsonb_array_elements(repartitions) as r;

    -- Construire le retour
    return jsonb_build_object(
            'id', v_op.id,
            'title', v_op.title,
            'amount', v_op.amount,
            'operation_date', to_char(v_op.operation_date, 'YYYY-MM-DD'),
            'initiator', v_op.initiator,
            'created_at', v_op.created_at,
            'repartitions', (
                select jsonb_agg(jsonb_build_object(
                        'user', user_id,
                        'weight', weight
                                 ))
                from repartitions
                where operation_id = v_op.id
            )
           );
end;
$$ language plpgsql volatile security definer;

grant execute on function save_operation(int, text, numeric, date, int, int, jsonb) to authenticated;


/**************************************************************
  Function delete_operation
 **************************************************************/

create or replace function delete_operation(
    id int
)
    returns int as
$$
begin
    -- Suppression des repartitions liées à l'opération
    delete from repartitions where operation_id = delete_operation.id;

    -- Vérifier si l'opération existe, avec alias explicite
    if not exists (select 1 from operations o where o.id = delete_operation.id) then
        raise exception 'operation not found';
    end if;

    -- Suppression de l'opération
    delete from operations o where o.id = delete_operation.id;

    return 1;
end;
$$ language plpgsql volatile security definer;

grant execute on function delete_operation(int) to authenticated;


/**************************************************************
  Function get_tricount_balance
 **************************************************************/

create or replace function get_tricount_balance(tricount_id int)
    returns jsonb as
$$
declare
    creator_email text;
    participant_emails text[];
    caller_email text := auth.email();
begin
    -- Récupérer email creator
    select u.email into creator_email
    from tricounts t
             join users u on u.id = t.creator
    where t.id = get_tricount_balance.tricount_id;

    if creator_email is null then
        raise exception 'tricount not found';
    end if;

    -- Récupérer emails participants
    select array_agg(u.email) into participant_emails
    from participants p
             join users u on u.id = p.user_id
    where p.tricount_id = get_tricount_balance.tricount_id;

    -- Vérifier l'accès
    if caller_email is null or (caller_email <> creator_email and not caller_email = any(participant_emails)) then
        raise exception 'access denied';
    end if;

    -- Calcul du solde
    return (
        select jsonb_agg(
                       jsonb_build_object(
                               'user', u.id,
                               'paid', round(coalesce(paid_sum, 0)::numeric, 2),
                               'due', round(coalesce(due_sum, 0)::numeric, 2),
                               'balance', round((coalesce(paid_sum, 0) - coalesce(due_sum, 0))::numeric, 2)
                       )
               )
        from users u
                 left join (
            select o.initiator as user_id, sum(o.amount) as paid_sum
            from operations o
            where o.tricount_id = get_tricount_balance.tricount_id
            group by o.initiator
        ) paid on paid.user_id = u.id
                 left join (
            select r.user_id, sum(r.weight * (o.amount / w.total_weight)) as due_sum
            from repartitions r
                     join operations o on o.id = r.operation_id
                     join (
                select operation_id, sum(weight) as total_weight
                from repartitions
                group by operation_id
            ) w on w.operation_id = r.operation_id
            where o.tricount_id = get_tricount_balance.tricount_id
            group by r.user_id
        ) due on due.user_id = u.id
        where exists (
            select 1 from participants p where p.user_id = u.id and p.tricount_id = get_tricount_balance.tricount_id
        )
    );
end;
$$ language plpgsql stable security definer;

grant execute on function get_tricount_balance(int) to public;


/**************************************************************
  Function get_operations_by_tricount
 **************************************************************/

create or replace function get_operations_by_tricount(p_tricount_id int)
    returns table (
                      id int,
                      title varchar,
                      amount numeric(10,2),
                      operation_date date,
                      initiator int,
                      created_at date,
                      tricount_id int
                  )
as
$$
begin
    return query
        select
            operations.id,
            operations.title,
            round(operations.amount::numeric, 2),
            operations.operation_date,
            operations.initiator,
            operations.created_at,
            operations.tricount_id
        from operations
        where operations.tricount_id = p_tricount_id
        order by operations.operation_date desc;
end;
$$ language plpgsql stable security definer;

grant execute on function get_operations_by_tricount(int) to public;






















