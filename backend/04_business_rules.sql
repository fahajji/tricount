-- ============================
-- Fonction qui verifie si l'admin est connecté
-- ============================

create or replace function is_admin()
    returns boolean as
$$
declare
    v_email text := auth.email();
    v_is_admin bool;
begin
    select role = 'admin' into v_is_admin
    from users
    where email = v_email;

    return v_is_admin;
end;
$$ language plpgsql stable security definer;



-- ============================
-- Contraintes Utilisateurs
-- ============================

-- Index unique sur display_name normalisé
CREATE UNIQUE INDEX unique_display_name_normalized
    ON auth.users (LOWER(TRIM(display_name)));

-- Contraintes sur la table auth.users
ALTER TABLE auth.users
    ADD CONSTRAINT valid_display_name_length CHECK (char_length(display_name) >= 3),
    ADD CONSTRAINT valid_password_format CHECK (
        char_length(password) >= 8 AND
        password ~ '[A-Z]' AND
        password ~ '[0-9]' AND
        password ~ '[^a-zA-Z0-9]'
        ),
    ADD CONSTRAINT valid_iban_format CHECK (
        iban IS NULL OR iban ~ '^[A-Z]{2}[0-9]{2}( ?[0-9]{4}){4}$'
        );

-- ============================
-- Contraintes Tricounts
-- ============================

ALTER TABLE tricounts
    ADD CONSTRAINT valid_title_length CHECK (char_length(title) >= 3),
    ADD CONSTRAINT valid_description_length CHECK (description IS NULL OR char_length(description) >= 3);

-- Index unique sur (creator, LOWER(TRIM(title)))
CREATE UNIQUE INDEX unique_title_per_creator_normalized
    ON tricounts (creator, LOWER(TRIM(title)));

-- Valeur par défaut pour created_at
ALTER TABLE tricounts
    ALTER COLUMN created_at SET DEFAULT current_date;

-- Empêcher la modification du créateur
CREATE OR REPLACE FUNCTION prevent_tricount_creator_update()
    RETURNS TRIGGER AS $$
BEGIN
    IF OLD.creator <> NEW.creator THEN
        RAISE EXCEPTION 'Cannot change tricount creator';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_tricount_creator_update
    BEFORE UPDATE ON tricounts
    FOR EACH ROW
EXECUTE FUNCTION prevent_tricount_creator_update();

-- ============================
-- Contraintes Participations
-- ============================

-- Empêcher suppression de la participation du créateur
CREATE OR REPLACE FUNCTION prevent_creator_participation_deletion()
    RETURNS TRIGGER AS $$
DECLARE
    creator_id int;
BEGIN
    SELECT creator INTO creator_id FROM tricounts WHERE id = OLD.tricount_id;
    IF OLD.user_id = creator_id THEN
        RAISE EXCEPTION 'Cannot delete participation of tricount creator';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_creator_participation_deletion
    BEFORE DELETE ON participants
    FOR EACH ROW
EXECUTE FUNCTION prevent_creator_participation_deletion();

-- Empêcher suppression si utilisateur impliqué dans une opération
CREATE OR REPLACE FUNCTION prevent_participant_in_use_deletion()
    RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM operations WHERE initiator = OLD.user_id AND tricount_id = OLD.tricount_id
        UNION
        SELECT 1 FROM repartitions WHERE user_id = OLD.user_id AND operation_id IN (
            SELECT id FROM operations WHERE tricount_id = OLD.tricount_id
        )
    ) THEN
        RAISE EXCEPTION 'Cannot delete participant involved in an operation';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_participant_in_use_deletion
    BEFORE DELETE ON participants
    FOR EACH ROW
EXECUTE FUNCTION prevent_participant_in_use_deletion();

-- ============================
-- Contraintes Dépenses
-- ============================

ALTER TABLE operations
    ADD CONSTRAINT valid_operation_title CHECK (char_length(title) >= 3),
    ADD CONSTRAINT positive_amount CHECK (amount >= 0.01),
    ADD CONSTRAINT valid_operation_date CHECK (operation_date <= current_date);

-- Empêcher opération avant la création du tricount
CREATE OR REPLACE FUNCTION check_operation_date_validity()
    RETURNS TRIGGER AS $$
DECLARE
    creation_date date;
BEGIN
    SELECT creation_date INTO creation_date FROM tricounts WHERE id = NEW.tricount_id;
    IF NEW.operation_date < creation_date THEN
        RAISE EXCEPTION 'Operation date cannot be earlier than tricount creation';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_operation_date
    BEFORE INSERT OR UPDATE ON operations
    FOR EACH ROW
EXECUTE FUNCTION check_operation_date_validity();

-- Vérifier que l’initiateur est un participant
CREATE OR REPLACE FUNCTION validate_initiator_is_participant()
    RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM participants
        WHERE user_id = NEW.initiator AND tricount_id = NEW.tricount_id
    ) THEN
        RAISE EXCEPTION 'Initiator must be a participant of the tricount';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_initiator
    BEFORE INSERT OR UPDATE ON operations
    FOR EACH ROW
EXECUTE FUNCTION validate_initiator_is_participant();

-- ============================
-- Contraintes Répartition
-- ============================

ALTER TABLE repartitions
    ADD CONSTRAINT positive_weight CHECK (weight > 0);
