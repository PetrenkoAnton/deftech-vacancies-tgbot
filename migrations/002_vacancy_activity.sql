CREATE TABLE IF NOT EXISTS vacancy_activity (
    vacancy_id INTEGER PRIMARY KEY,
    source_key TEXT NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT 1,
    last_seen_at DATETIME NOT NULL,
    last_published_at DATETIME NOT NULL,
    FOREIGN KEY (vacancy_id) REFERENCES vacancies(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS vacancy_publications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    vacancy_id INTEGER NOT NULL,
    published_at DATETIME NOT NULL,
    reason TEXT NOT NULL,
    FOREIGN KEY (vacancy_id) REFERENCES vacancies(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_vacancy_activity_source_key ON vacancy_activity(source_key);
CREATE INDEX IF NOT EXISTS idx_vacancy_activity_active ON vacancy_activity(is_active);
CREATE INDEX IF NOT EXISTS idx_vacancy_publications_vacancy_id ON vacancy_publications(vacancy_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_vacancy_publications_unique
ON vacancy_publications(vacancy_id, published_at, reason);
