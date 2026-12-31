-- Independent, empty database schema for the legacy Online Examination Tool.
-- Reconstructed from source references, not from an existing database or user records.
-- Target: MariaDB 10.11. Import into a new, empty and isolated database only.
-- This does not make the legacy PHP app safe to use or deploy.

CREATE TABLE signup (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(254) NOT NULL,
    pass VARCHAR(255) NOT NULL COMMENT 'Reserved for password_hash output after secure authentication migration',
    img VARCHAR(255) NOT NULL DEFAULT '',
    PRIMARY KEY (id),
    UNIQUE KEY signup_email_unique (email)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE category (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cat_name VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY category_name_unique (cat_name)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE questions (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cat_id INT UNSIGNED NOT NULL,
    ques TEXT NOT NULL,
    ans1 TEXT NOT NULL,
    ans2 TEXT NOT NULL,
    ans3 TEXT NOT NULL,
    ans4 TEXT NOT NULL,
    ans TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (id),
    KEY questions_category_idx (cat_id),
    CONSTRAINT questions_category_fk FOREIGN KEY (cat_id) REFERENCES category (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT questions_answer_index_chk CHECK (ans BETWEEN 0 AND 3)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
