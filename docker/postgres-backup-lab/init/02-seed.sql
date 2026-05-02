-- Тестовые данные для проверки целостности после восстановления
CREATE TABLE IF NOT EXISTS lab_backup_check (
  id   SERIAL PRIMARY KEY,
  note TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO lab_backup_check (note) VALUES
  ('seed-row-1'),
  ('seed-row-2'),
  ('seed-row-3');
