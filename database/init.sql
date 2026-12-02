-- Ukázková databáze malého e-shopu pro AI agenta (PostgreSQL)

CREATE TABLE customers (
    id         SERIAL PRIMARY KEY,
    name       TEXT NOT NULL,
    email      TEXT UNIQUE NOT NULL,
    city       TEXT NOT NULL,
    created_at DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE products (
    id       SERIAL PRIMARY KEY,
    name     TEXT NOT NULL,
    category TEXT NOT NULL,
    price    NUMERIC(10, 2) NOT NULL,  -- cena v Kč
    stock    INTEGER NOT NULL           -- počet kusů skladem
);

CREATE TABLE orders (
    id          SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    product_id  INTEGER NOT NULL REFERENCES products(id),
    quantity    INTEGER NOT NULL,
    order_date  DATE NOT NULL,
    status      TEXT NOT NULL CHECK (status IN ('nová', 'odeslaná', 'doručená', 'zrušená'))
);

INSERT INTO customers (name, email, city, created_at) VALUES
    ('Jana Nováková',   'jana.novakova@example.com',   'Praha',   '2025-01-15'),
    ('Petr Svoboda',    'petr.svoboda@example.com',    'Brno',    '2025-03-02'),
    ('Lucie Dvořáková', 'lucie.dvorakova@example.com', 'Ostrava', '2025-05-20'),
    ('Tomáš Černý',     'tomas.cerny@example.com',     'Praha',   '2025-07-11'),
    ('Eva Procházková', 'eva.prochazkova@example.com', 'Plzeň',   '2025-09-30');

INSERT INTO products (name, category, price, stock) VALUES
    ('Notebook Lenovo ThinkPad', 'Elektronika', 24990.00, 12),
    ('Bezdrátová myš',           'Elektronika',   590.00, 85),
    ('Mechanická klávesnice',    'Elektronika',  2490.00, 30),
    ('Kancelářská židle',        'Nábytek',      4990.00,  8),
    ('Stolní lampa LED',         'Nábytek',       890.00, 40),
    ('Kniha: Python pro začátečníky', 'Knihy',    499.00, 60),
    ('Kniha: Umělá inteligence',      'Knihy',    649.00,  0);

INSERT INTO orders (customer_id, product_id, quantity, order_date, status) VALUES
    (1, 1, 1, '2026-09-03', 'doručená'),
    (1, 2, 2, '2026-09-03', 'doručená'),
    (2, 3, 1, '2026-09-15', 'doručená'),
    (3, 4, 2, '2026-10-01', 'odeslaná'),
    (4, 6, 3, '2026-10-12', 'doručená'),
    (5, 5, 1, '2026-10-20', 'zrušená'),
    (2, 1, 1, '2026-11-02', 'nová'),
    (1, 6, 1, '2026-11-05', 'nová'),
    (4, 2, 1, '2026-11-08', 'odeslaná'),
    (3, 7, 2, '2026-11-10', 'nová');

-- Uživatel jen pro čtení – agent nesmí měnit data
CREATE USER agent_readonly WITH PASSWORD 'agent_readonly';
GRANT CONNECT ON DATABASE shop TO agent_readonly;
GRANT USAGE ON SCHEMA public TO agent_readonly;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO agent_readonly;
