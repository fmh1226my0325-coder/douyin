
CREATE TABLE IF NOT EXISTS videos (
    id TEXT PRIMARY KEY NOT NULL,
    title TEXT NOT NULL,
    author TEXT,
    author_id TEXT,
    signature TEXT,
    video_url TEXT NOT NULL,
    share_url TEXT,
    cover_url TEXT,
    avatar_url TEXT,
    active INTEGER NOT NULL DEFAULT 1,
    created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE INDEX IF NOT EXISTS idx_videos_active_created
ON videos (active, created_at DESC);
