-- Industrial/voltaic#149: the schema `app.vlt` provides its types from.
CREATE TYPE account_status AS ENUM ('active', 'suspended', 'in_review');

CREATE TABLE users (
    id bigint PRIMARY KEY,
    name text NOT NULL,
    email varchar(320),
    status account_status NOT NULL,
    score double precision,
    type text NOT NULL
);

CREATE TABLE user_tags (
    user_id bigint NOT NULL,
    tag text NOT NULL,
    PRIMARY KEY (user_id, tag)
);
