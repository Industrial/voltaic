-- `orders` is created by no earlier migration.
ALTER TABLE users ADD COLUMN name text;

ALTER TABLE orders ADD COLUMN total integer;
