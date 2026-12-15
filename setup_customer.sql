\set ON_ERROR_STOP on
\getenv demo_password DEMO_PASSWORD

BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;

CREATE TABLE IF NOT EXISTS public.customer_users (
    customer_id text PRIMARY KEY CHECK (customer_id ~ '^CUST[0-9]{3,}$'),
    order_customer_id text NOT NULL UNIQUE,
    email text NOT NULL,
    phone_number text NOT NULL,
    password_hash text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX IF NOT EXISTS customer_users_email_unique
    ON public.customer_users (lower(email));

INSERT INTO public.customer_users (
    customer_id, order_customer_id, email, phone_number, password_hash
)
VALUES (
    'CUST901', 'CUST901', 'cust901@example.invalid', '0000000000',
    public.crypt(:'demo_password', public.gen_salt('bf'))
)
ON CONFLICT (customer_id) DO NOTHING;

COMMIT;
