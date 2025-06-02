
/**************************************************************
 Trigger pour empecher modification du créateur du tricount et date de création
 **************************************************************/

CREATE OR REPLACE FUNCTION protect_tricount_creator_and_created_at()
    RETURNS trigger AS
$$
BEGIN
    IF OLD.creator_id IS DISTINCT FROM NEW.creator_id THEN
        RAISE EXCEPTION 'Modification du créateur interdite';
    END IF;

    IF OLD.created_at IS DISTINCT FROM NEW.created_at THEN
        RAISE EXCEPTION 'Modification de la date de création interdite';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_protect_creator_created_at
    BEFORE UPDATE ON tricounts
    FOR EACH ROW EXECUTE FUNCTION protect_tricount_creator_and_created_at();

CREATE OR REPLACE FUNCTION prevent_removal_creator_participation()
    RETURNS trigger AS
$$
BEGIN
    -- Empêche suppression de la participation si c'est le créateur du tricount
    IF EXISTS (
        SELECT 1 FROM tricounts t WHERE t.id = OLD.tricount_id AND t.creator_id = OLD.user_id
    ) THEN
        RAISE EXCEPTION 'Le créateur du tricount ne peut pas être supprimé comme participant';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_removal_creator_participant
    BEFORE DELETE ON participants
    FOR EACH ROW EXECUTE FUNCTION prevent_removal_creator_participation();


/**************************************************************
 Trigger pour s'assurer que le créateur doit toujours être participant
 **************************************************************/


CREATE OR REPLACE FUNCTION prevent_removal_creator_participation()
    RETURNS trigger AS
$$
BEGIN
    -- Empêche suppression de la participation si c'est le créateur du tricount
    IF EXISTS (
        SELECT 1 FROM tricounts t WHERE t.id = OLD.tricount_id AND t.creator_id = OLD.user_id
    ) THEN
        RAISE EXCEPTION 'Le créateur du tricount ne peut pas être supprimé comme participant';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_removal_creator_participant
    BEFORE DELETE ON participants
    FOR EACH ROW EXECUTE FUNCTION prevent_removal_creator_participation();


/**************************************************************
 Trigger pour empêcher suppression d'un participant impliqué dans une dépense
 **************************************************************/

CREATE OR REPLACE FUNCTION prevent_removal_participant_involved_in_operation()
    RETURNS trigger AS
$$
BEGIN
    IF EXISTS (
        SELECT 1 FROM operations o
        WHERE o.tricount_id = OLD.tricount_id
          AND (o.initiator = OLD.user_id OR
               EXISTS (SELECT 1 FROM repartitions r WHERE r.operation_id = o.id AND r.user_id = OLD.user_id))
    ) THEN
        RAISE EXCEPTION 'Participant impliqué dans une dépense ne peut être supprimé';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_removal_participant_in_operation
    BEFORE DELETE ON participants
    FOR EACH ROW EXECUTE FUNCTION prevent_removal_participant_involved_in_operation();

/**************************************************************
 Trigger pour empêcher les operatiosn invalides sur tricount 
 **************************************************************/

CREATE OR REPLACE FUNCTION validate_operation()
    RETURNS trigger AS
$$
DECLARE
    tricount_created timestamp;
    participant_exists boolean;
BEGIN
    -- Récupérer date création du tricount
    SELECT created_at INTO tricount_created FROM tricounts WHERE id = NEW.tricount_id;
    IF tricount_created IS NULL THEN
        RAISE EXCEPTION 'Tricount inconnu';
    END IF;

    -- Vérifier date opération >= date création tricount
    IF NEW.operation_date < tricount_created THEN
        RAISE EXCEPTION 'Date d''opération avant date de création du tricount';
    END IF;

    -- Vérifier date opération <= maintenant
    IF NEW.operation_date > now() THEN
        RAISE EXCEPTION 'Date d''opération ne peut pas être dans le futur';
    END IF;

    -- Vérifier initiateur est participant du tricount
    SELECT EXISTS (
        SELECT 1 FROM participants WHERE tricount_id = NEW.tricount_id AND user_id = NEW.initiator
    ) INTO participant_exists;

    IF NOT participant_exists THEN
        RAISE EXCEPTION 'Initiateur doit être participant du tricount';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_operation
    BEFORE INSERT OR UPDATE ON operations
    FOR EACH ROW EXECUTE FUNCTION validate_operation();

/**************************************************************
 Trigger pour empêcher qu'une opération ait moins d'un participant dans repartition 
 **************************************************************/
 
CREATE OR REPLACE FUNCTION validate_repartition()
    RETURNS trigger AS
$$
DECLARE
    cnt int;
BEGIN
    SELECT count(*) INTO cnt FROM repartitions WHERE operation_id = NEW.operation_id;

    IF cnt < 1 THEN
        RAISE EXCEPTION 'Une opération doit avoir au moins un participant dans la répartition';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_repartition
    AFTER INSERT OR UPDATE ON repartitions
    FOR EACH ROW EXECUTE FUNCTION validate_repartition();




/**************************************************************
Verifie l'unicité du titre d'un tricount
 **************************************************************/

create or replace function auth.title_exists(title_input text)
    returns boolean
    language sql
    security definer
as $$
select exists (
    select 1 from tricounts
    where lower(title) = lower(title_input)
);
$$;











create or replace function get_participants_by_tricount(p_tricount_id int)
    returns table(user_id int) as
$$
begin
    return query
        select user_id
        from participants
        where tricount_id = p_tricount_id;
end;
$$ language plpgsql stable security definer;

