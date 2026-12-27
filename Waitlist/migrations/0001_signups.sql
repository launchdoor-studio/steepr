CREATE TABLE signups (
  email TEXT PRIMARY KEY,
  joined_on TEXT NOT NULL DEFAULT (date('now')),
  source TEXT NOT NULL
);
