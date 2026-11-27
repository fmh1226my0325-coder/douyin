
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
  "Content-Type": "application/json; charset=utf-8"
};

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: corsHeaders
  });
}

function authorized(request, env) {
  return Boolean(env.ADMIN_TOKEN) &&
    request.headers.get("Authorization") === `Bearer ${env.ADMIN_TOKEN}`;
}

function validMediaURL(value) {
  try {
    return new URL(value).protocol === "https:";
  } catch {
    return false;
  }
}

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") {
      return new Response(null, { headers: corsHeaders });
    }

    const url = new URL(request.url);
    const path = url.pathname;

    if (request.method === "GET" && path === "/health") {
      return json({
        ok: true,
        service: "DouyinLite API",
        feedSource: "authorized-content-only"
      });
    }

    if (!env.DB) {
      return json({ error: "database_not_configured" }, 503);
    }

    if (request.method === "GET" && path === "/v1/douyin/hot") {
      const limit = Math.min(30, Math.max(
        1,
        Number.parseInt(url.searchParams.get("limit") || "8", 10) || 8
      ));
      const cursor = Math.max(
        0,
        Number.parseInt(url.searchParams.get("cursor") || "0", 10) || 0
      );

      const result = await env.DB.prepare(
        "SELECT id, title, author, author_id, signature, video_url, share_url, cover_url, avatar_url FROM videos WHERE active = 1 ORDER BY created_at DESC LIMIT ? OFFSET ?"
      ).bind(limit + 1, cursor).all();

      const rows = result.results || [];
      const hasMore = rows.length > limit;
      const videos = rows.slice(0, limit);

      return json({
        videos,
        next_cursor: hasMore ? String(cursor + videos.length) : null
      });
    }

    const detail = path.match(/^\/v1\/douyin\/detail\/([^/]+)$/);

    if (request.method === "GET" && detail) {
      const row = await env.DB.prepare(
        "SELECT id, title, author, author_id, signature, video_url, share_url, cover_url, avatar_url FROM videos WHERE id = ? AND active = 1"
      ).bind(decodeURIComponent(detail[1])).first();

      return row
        ? json(row)
        : json({ error: "video_not_found" }, 404);
    }

    if (request.method === "POST" && path === "/admin/videos") {
      if (!authorized(request, env)) {
        return json({ error: "unauthorized" }, 401);
      }

      let body;
      try {
        body = await request.json();
      } catch {
        return json({ error: "invalid_json" }, 400);
      }

      if (!["id", "title", "video_url"].every(
        key => typeof body[key] === "string" && body[key].trim()
      )) {
        return json({ error: "id_title_video_url_required" }, 400);
      }

      if (!validMediaURL(body.video_url)) {
        return json({ error: "video_url_must_be_https" }, 400);
      }

      const fields = [
        "id", "title", "author", "author_id", "signature",
        "video_url", "share_url", "cover_url", "avatar_url"
      ];

      const values = fields.map(
        key => body[key] == null ? null : String(body[key])
      );

      await env.DB.prepare(
        "INSERT INTO videos (id, title, author, author_id, signature, video_url, share_url, cover_url, avatar_url, active, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, unixepoch()) ON CONFLICT(id) DO UPDATE SET title=excluded.title, author=excluded.author, author_id=excluded.author_id, signature=excluded.signature, video_url=excluded.video_url, share_url=excluded.share_url, cover_url=excluded.cover_url, avatar_url=excluded.avatar_url, active=1, created_at=unixepoch()"
      ).bind(...values).run();

      return json({ ok: true, id: body.id }, 201);
    }

    return json({ error: "not_found" }, 404);
  }
};
