-- PostgreSQL runs this file only once: when it starts with an EMPTY database.

CREATE TABLE customers (username TEXT PRIMARY KEY, name TEXT NOT NULL, password_hash TEXT NOT NULL);
CREATE TABLE secrets   (name TEXT PRIMARY KEY, value TEXT NOT NULL);
CREATE TABLE stock     (product TEXT PRIMARY KEY, pieces INTEGER NOT NULL CHECK (pieces >= 0));
CREATE TABLE orders    (number INTEGER GENERATED ALWAYS AS IDENTITY (START WITH 1001) PRIMARY KEY,
                        username TEXT NOT NULL REFERENCES customers, items JSONB NOT NULL, total INTEGER NOT NULL,
                        address JSONB NOT NULL, paid_with TEXT NOT NULL, placed_on DATE NOT NULL, delivery_on DATE NOT NULL,
                        payment TEXT UNIQUE, gift_note TEXT);

-- How many pieces of each product are left
INSERT INTO stock VALUES ('notebook', 12), ('pen', 80), ('pencil', 60), ('eraser', 45), ('ruler', 30), ('marker', 25), ('sticky_notes', 18), ('geometry_box', 7);

-- The practice customer shreya, with the password test. Only the hash of the password is saved
INSERT INTO customers VALUES ('shreya', 'Shreya', 'scrypt:32768:8:1$x9HE0ISgUs3fkAdd$e09b5e1b1b2fddcc73c6fd8845219c3bd785f9bfd2788de498531956cc085e2f5836d2abcaf26bbb3c28b8b175ea9323efd98f0b7c15e6433570479167df3a78');

-- A random key, so that nobody can invent a login
INSERT INTO secrets VALUES ('login', gen_random_uuid()::text || gen_random_uuid()::text);
