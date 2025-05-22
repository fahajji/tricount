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
                                 created_at timestamp,
                                 creator int,
                                 participants participant_type[],
                                 operations operation_type[]
                             );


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

            -- Retour du tricount enrichi
            return next (
                         tricount_row.id,
                         tricount_row.title,
                         tricount_row.description,
                         tricount_row.created_at,
                         tricount_row.creator,
                         participant_array,
                         operation_array
                )::tricount_type;
        end loop;
end;
$$ language plpgsql stable security definer;
grant execute on function get_my_tricounts() to admin;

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
    returns setof users as
$$
begin
    return query
        select *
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


