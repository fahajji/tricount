set search_path to public, auth;
create or replace function get_my_tricounts()
    returns table (
                      id          int,
                      title       varchar,
                      description varchar,
                      created_at  timestamp,
                      creator     int
                  ) as
$$
declare
    current_email   text := current_setting('jwt.claims.sub', true);
    current_user_id int;
begin
    set search_path to public, auth;

    select id into current_user_id
    from public.users
    where email = current_email;

    if current_user_id is null then
        raise exception 'Utilisateur introuvable pour l''email: %', current_email;
    end if;

    return query
        select distinct t.id, t.title, t.description, t.created_at, t.creator
        from tricounts t
                 left join public.participants p on p.tricount_id = t.id
        where t.creator = current_user_id
           or p.user_id = current_user_id;
end;
$$ language plpgsql stable security definer;

grant execute on function get_my_tricounts to authenticated;
