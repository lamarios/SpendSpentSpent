-- Groups of similar notes a user said are not the same, so they aren't suggested again.
-- notes holds the bodies of the notes (without tags) as they were shown.
create table note_group_dismissal
(
    id          BIGSERIAL PRIMARY KEY,
    user_id     VARCHAR(55) NOT NULL,
    category_id BIGINT      NOT NULL,
    notes       TEXT[]      NOT NULL,
    timecreated BIGINT      NOT NULL,

    CONSTRAINT fk_note_group_dismissal_user FOREIGN KEY (user_id)
        REFERENCES "user" (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_note_group_dismissal_category FOREIGN KEY (category_id)
        REFERENCES category (id)
        ON DELETE CASCADE
);

CREATE INDEX note_group_dismissal_user_idx ON note_group_dismissal (user_id);
