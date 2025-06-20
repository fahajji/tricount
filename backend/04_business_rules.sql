-- ============================
-- FONCTIONS UTILITAIRES
-- ============================

-- Vérifie si l'utilisateur connecté est admin
CREATE OR REPLACE FUNCTION is_admin()
    RETURNS boolean AS
$$
DECLARE
    v_email text := auth.email();
    v_is_admin bool;
BEGIN
    SELECT role = 'admin' INTO v_is_admin
    FROM users
    WHERE email = v_email;

    RETURN v_is_admin;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- ============================
-- TABLE : users
-- ============================

-- Contraintes
ALTER TABLE users
    ADD CONSTRAINT valid_full_name_length CHECK (char_length(trim(full_name)) >= 3),
    ADD CONSTRAINT valid_password_format CHECK (
        char_length(password) >= 8 AND
        password ~ '[A-Z]' AND
        password ~ '[0-9]' AND
        password ~ '[^a-zA-Z0-9]'
        ),
    ADD CONSTRAINT valid_iban_format CHECK (
        iban IS NULL OR iban ~ '^[A-Z]{2}[0-9]{2}( ?[0-9]{4}){4}$'
        );

-- Index unique sur full_name normalisé 
CREATE UNIQUE INDEX unique_full_name_normalized
    ON users (LOWER(TRIM(full_name)));

--Empêche doublons email et full_name

ALTER TABLE users
    ADD CONSTRAINT valid_full_name_length CHECK (char_length(trim(full_name)) >= 3);

CREATE UNIQUE INDEX unique_email_lower ON users (LOWER(email));
CREATE UNIQUE INDEX unique_full_name_normalized ON users (LOWER(TRIM(full_name)));


-- =====================================
-- TABLE : participants
-- =====================================

-- Empêcher qu'un même utilisateur soit ajouté plusieurs fois dans un tricount
ALTER TABLE participants
    ADD CONSTRAINT participants_tricount_user_unique UNIQUE (tricount_id, user_id);

-- ======================
-- TRIGGER : empêcher suppression du créateur
-- ======================

CREATE OR REPLACE FUNCTION prevent_creator_participation_deletion()
    RETURNS TRIGGER AS $$
DECLARE
    creator_id INT;
BEGIN
    SELECT creator INTO creator_id FROM tricounts WHERE id = OLD.tricount_id;
    IF OLD.user_id = creator_id THEN
        RAISE EXCEPTION 'Cannot delete participation of tricount creator';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_no_delete_creator_participation
    BEFORE DELETE ON participants
    FOR EACH ROW
EXECUTE FUNCTION prevent_creator_participation_deletion();

-- ======================
-- TRIGGER : empêcher suppression si participant impliqué
-- ======================

CREATE OR REPLACE FUNCTION prevent_participant_in_use_deletion()
    RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        -- Utilisateur initiateur d'une opération
        SELECT 1 FROM operations WHERE initiator = OLD.user_id AND tricount_id = OLD.tricount_id
        UNION
        -- Utilisateur mentionné dans une répartition
        SELECT 1 FROM repartitions WHERE user_id = OLD.user_id AND operation_id IN (
            SELECT id FROM operations WHERE tricount_id = OLD.tricount_id
        )
    ) THEN
        RAISE EXCEPTION 'Cannot delete participant involved in an operation';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_no_delete_participant_in_use
    BEFORE DELETE ON participants
    FOR EACH ROW
EXECUTE FUNCTION prevent_participant_in_use_deletion();

-- ============================
-- TABLE : tricounts
-- ============================

-- Contraintes sur les champs
ALTER TABLE tricounts
    
    ADD CONSTRAINT valid_title_length CHECK (char_length(title) >= 3),
    ADD CONSTRAINT valid_description_length CHECK (description IS NULL OR char_length(description) >= 3);

CREATE UNIQUE INDEX unique_title_per_creator_normalized
    ON tricounts (creator, LOWER(TRIM(title)));

-- Valeur par défaut pour la date de création 
ALTER TABLE tricounts
    ALTER COLUMN created_at SET DEFAULT current_date;

-- ============================
-- TRIGGERS : tricounts
-- ============================

-- Empêcher la modification du créateur après création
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

-- Empêcher la modification de la date de création après insertion
CREATE OR REPLACE FUNCTION prevent_tricount_created_at_update()
    RETURNS TRIGGER AS $$
BEGIN
    IF OLD.created_at <> NEW.created_at THEN
        RAISE EXCEPTION 'Cannot change tricount creation date';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_tricount_created_at_update
    BEFORE UPDATE ON tricounts
    FOR EACH ROW
EXECUTE FUNCTION prevent_tricount_created_at_update();


-- ============================
-- TABLE : operations
-- ============================

-- Contraintes
ALTER TABLE operations
    ADD CONSTRAINT valid_operation_title CHECK (char_length(title) >= 3),
    ADD CONSTRAINT positive_amount CHECK (amount >= 0.01),
    ADD CONSTRAINT valid_operation_date CHECK (operation_date <= current_date);

-- Empêcher opération avant la création du tricount
CREATE OR REPLACE FUNCTION check_operation_date_validity()
    RETURNS TRIGGER AS $$
DECLARE
    creation_date timestamp;
BEGIN
    SELECT created_at INTO creation_date FROM tricounts WHERE id = NEW.tricount_id;

    IF creation_date IS NULL THEN
        RAISE EXCEPTION 'Tricount % does not exist', NEW.tricount_id;
    END IF;

    IF NEW.operation_date < creation_date::date THEN  -- cast en date car operation_date est date
        RAISE EXCEPTION 'Operation date (%) cannot be earlier than tricount creation date (%)', NEW.operation_date, creation_date::date;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


--

CREATE TRIGGER trg_check_operation_date
    BEFORE INSERT OR UPDATE ON operations
    FOR EACH ROW
EXECUTE FUNCTION check_operation_date_validity();

-- Empêcher modification de created_at
CREATE OR REPLACE FUNCTION prevent_operation_created_at_update()
    RETURNS TRIGGER AS $$
BEGIN
    IF NEW.created_at <> OLD.created_at THEN
        RAISE EXCEPTION 'Cannot modify created_at';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_operation_created_at_update
    BEFORE UPDATE ON operations
    FOR EACH ROW
EXECUTE FUNCTION prevent_operation_created_at_update();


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

/*-- Vérifier qu'une opération a au moins une répartition
CREATE OR REPLACE FUNCTION check_operation_has_repartition()
    RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM repartitions
        WHERE operation_id = NEW.id
    ) THEN
        RAISE EXCEPTION 'Operation must have at least one repartition';
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER check_operation_has_repartition
    AFTER INSERT ON operations
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
EXECUTE FUNCTION check_operation_has_repartition();*/

-- ============================
-- TABLE : repartitions
-- ============================

-- Contraintes
ALTER TABLE repartitions
    ADD CONSTRAINT positive_weight CHECK (weight > 0);

-- ============================
-- TRIGGERS : repartitions
-- ============================

/*-- Fonction trigger qui vérifie qu'une opération a au moins une répartition
CREATE OR REPLACE FUNCTION check_operation_has_repartition()
    RETURNS TRIGGER AS $$
BEGIN
    -- Vérifie qu'il existe au moins une répartition pour l'opération NEW.id
    IF NOT EXISTS (
        SELECT 1 FROM repartitions WHERE operation_id = NEW.id
    ) THEN
        RAISE EXCEPTION 'Operation % must have at least one repartition', NEW.id;
    END IF;

    RETURN NULL; -- Obligatoire pour un CONSTRAINT TRIGGER
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS check_operation_has_repartition ON operations;

CREATE CONSTRAINT TRIGGER check_operation_has_repartition
    AFTER INSERT OR UPDATE ON operations
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
EXECUTE FUNCTION check_operation_has_repartition();*/

