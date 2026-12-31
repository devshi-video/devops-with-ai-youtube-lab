-- A user for AI. It can read the stock and the orders, but not who ordered, no address and no password.
-- It cannot change or delete anything, because we never gave it that right.

CREATE USER ai_reader;
GRANT SELECT ON stock TO ai_reader;
GRANT SELECT (number, items, total, placed_on) ON orders TO ai_reader;
