// Modül 09 Ek 1 – Yeni bildirimi kullanıcının telefonlarına FCM ile iletir.
//
// Bu fonksiyonu yalnızca veritabanındaki `notifications_push` tetikleyicisi
// çağırır (012_push.sql). İstek, Vault'taki paylaşılan secret'ı
// `x-push-secret` başlığında taşır; uygulama bu fonksiyonu hiç çağırmaz.
// Firebase hizmet hesabı yalnızca Supabase secret olarak durur
// (FCM_SERVICE_ACCOUNT). Bildirim içeriği saklanmaz ve log'a yazılmaz.

const TOKEN_URL = "https://oauth2.googleapis.com/token";
const FCM_SCOPE = "https://www.googleapis.com/auth/firebase.messaging";
const TIMEOUT_MS = 8_000;
const MAX_TEXT = 500;
const TYPES = new Set([
  "report_result",
  "appeal_result",
  "family_alert",
  "role_changed",
  "suggestion_result",
]);
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

type Env = (name: string) => string | undefined;
type Fetch = typeof fetch;

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

export type PushPayload = {
  notification_id: string;
  user_id: string;
  type: string;
  title: string;
  body: string;
};

function reply(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

/** İki metni süreleri içeriğe bağlı olmadan karşılaştırır. */
export function safeEqual(a: string, b: string): boolean {
  const left = new TextEncoder().encode(a);
  const right = new TextEncoder().encode(b);
  let diff = left.length ^ right.length;
  for (let i = 0; i < Math.max(left.length, right.length); i++) {
    diff |= (left[i] ?? 0) ^ (right[i] ?? 0);
  }
  return diff === 0;
}

export function parsePayload(value: unknown): PushPayload | null {
  if (typeof value !== "object" || value === null) return null;
  const v = value as Record<string, unknown>;
  const text = (x: unknown) =>
    typeof x === "string" && x.trim().length > 0 ? x.trim().slice(0, MAX_TEXT) : null;
  const id = typeof v.notification_id === "string" && UUID.test(v.notification_id)
    ? v.notification_id
    : null;
  const user = typeof v.user_id === "string" && UUID.test(v.user_id) ? v.user_id : null;
  const type = typeof v.type === "string" && TYPES.has(v.type) ? v.type : null;
  const title = text(v.title);
  const body = text(v.body);
  if (!id || !user || !type || !title || !body) return null;
  return { notification_id: id, user_id: user, type, title, body };
}

export function parseServiceAccount(raw: string | undefined): ServiceAccount | null {
  if (!raw) return null;
  try {
    const json = JSON.parse(raw);
    if (
      typeof json.project_id === "string" &&
      typeof json.client_email === "string" &&
      typeof json.private_key === "string"
    ) {
      return {
        project_id: json.project_id,
        client_email: json.client_email,
        private_key: json.private_key,
      };
    }
  } catch {
    // Biçim bozuksa yapılandırılmamış sayılır.
  }
  return null;
}

function base64Url(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemToDer(pem: string): Uint8Array {
  const body = pem
    .replace(/-----BEGIN PRIVATE KEY-----/, "")
    .replace(/-----END PRIVATE KEY-----/, "")
    .replace(/\\n/g, "")
    .replace(/\s+/g, "");
  const binary = atob(body);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

/** Google'ın OAuth sunucusuna gönderilecek imzalı JWT. */
export async function signJwt(account: ServiceAccount, nowSeconds: number): Promise<string> {
  const encoder = new TextEncoder();
  const header = base64Url(encoder.encode(JSON.stringify({ alg: "RS256", typ: "JWT" })));
  const claims = base64Url(
    encoder.encode(
      JSON.stringify({
        iss: account.client_email,
        scope: FCM_SCOPE,
        aud: TOKEN_URL,
        iat: nowSeconds,
        exp: nowSeconds + 3600,
      }),
    ),
  );
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(account.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    encoder.encode(`${header}.${claims}`),
  );
  return `${header}.${claims}.${base64Url(new Uint8Array(signature))}`;
}

// Erişim anahtarı bir saat geçerlidir; aynı sunucu örneğinde tekrar kullanılır.
let cachedToken: { value: string; expiresAt: number; email: string } | null = null;

export function resetTokenCache() {
  cachedToken = null;
}

async function accessToken(
  account: ServiceAccount,
  fetcher: Fetch,
  nowSeconds: number,
): Promise<string> {
  if (
    cachedToken &&
    cachedToken.email === account.client_email &&
    cachedToken.expiresAt - 60 > nowSeconds
  ) {
    return cachedToken.value;
  }
  const assertion = await signJwt(account, nowSeconds);
  const response = await fetcher(TOKEN_URL, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }).toString(),
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  if (!response.ok) throw new Error(`oauth ${response.status}`);
  const json = await response.json();
  if (typeof json.access_token !== "string") throw new Error("oauth biçim");
  const lifetime = typeof json.expires_in === "number" ? json.expires_in : 3600;
  cachedToken = {
    value: json.access_token,
    expiresAt: nowSeconds + lifetime,
    email: account.client_email,
  };
  return json.access_token;
}

// Yeni biçimdeki gizli anahtar (sb_secret_...) yalnızca apikey başlığında
// gönderilir; eski service_role anahtarı ikisinde de.
function restHeaders(serviceKey: string): Record<string, string> {
  return serviceKey.startsWith("sb_secret_")
    ? { apikey: serviceKey }
    : { apikey: serviceKey, Authorization: `Bearer ${serviceKey}` };
}

/** Supabase'in fonksiyonlara kendiliğinden verdiği sunucu anahtarı. */
export function serverKey(env: Env): string | null {
  const legacy = env("SUPABASE_SERVICE_ROLE_KEY");
  if (legacy) return legacy;
  try {
    const keys = JSON.parse(env("SUPABASE_SECRET_KEYS") ?? "{}");
    return typeof keys.default === "string" ? keys.default : null;
  } catch {
    return null;
  }
}

async function loadTokens(
  userId: string,
  env: Env,
  serviceKey: string,
  fetcher: Fetch,
): Promise<string[]> {
  const url = `${env("SUPABASE_URL")}/rest/v1/device_tokens?select=token&user_id=eq.${userId}`;
  const response = await fetcher(url, {
    headers: restHeaders(serviceKey),
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  if (!response.ok) throw new Error(`tokens ${response.status}`);
  const rows = await response.json();
  return Array.isArray(rows)
    ? rows.map((row) => row?.token).filter((t): t is string => typeof t === "string")
    : [];
}

async function removeToken(token: string, env: Env, serviceKey: string, fetcher: Fetch) {
  const url = `${env("SUPABASE_URL")}/rest/v1/device_tokens?token=eq.${encodeURIComponent(token)}`;
  try {
    await fetcher(url, {
      method: "DELETE",
      headers: restHeaders(serviceKey),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
  } catch {
    // Silinemeyen token bir sonraki gönderimde yeniden denenir.
  }
}

/** Mesaj gövdesi: yalnızca veri; telefonda uygulama kendisi gösterir. */
export function buildMessage(token: string, payload: PushPayload) {
  return {
    message: {
      token,
      data: {
        notification_id: payload.notification_id,
        user_id: payload.user_id,
        type: payload.type,
        title: payload.title,
        body: payload.body,
      },
      android: { priority: "HIGH", ttl: "86400s" },
    },
  };
}

/** FCM bu token'ın artık geçersiz olduğunu mu söylüyor? */
export function isDeadToken(status: number, body: unknown): boolean {
  if (status === 404) return true;
  const text = JSON.stringify(body ?? "");
  return text.includes("UNREGISTERED") ||
    (status === 400 && text.includes("registration token"));
}

async function sendOne(
  token: string,
  payload: PushPayload,
  account: ServiceAccount,
  bearer: string,
  fetcher: Fetch,
): Promise<"sent" | "dead" | "failed"> {
  try {
    const response = await fetcher(
      `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json", Authorization: `Bearer ${bearer}` },
        body: JSON.stringify(buildMessage(token, payload)),
        signal: AbortSignal.timeout(TIMEOUT_MS),
      },
    );
    if (response.ok) return "sent";
    let body: unknown = null;
    try {
      body = await response.json();
    } catch {
      // Gövde okunamazsa yalnızca durum koduna bakılır.
    }
    return isDeadToken(response.status, body) ? "dead" : "failed";
  } catch {
    return "failed";
  }
}

export async function handle(
  request: Request,
  env: Env,
  fetcher: Fetch = fetch,
  nowSeconds: () => number = () => Math.floor(Date.now() / 1000),
): Promise<Response> {
  if (request.method !== "POST") return reply(405, { error: "method" });

  const secret = env("PUSH_WEBHOOK_SECRET");
  if (!secret) return reply(503, { error: "not_configured" });
  if (!safeEqual(request.headers.get("x-push-secret") ?? "", secret)) {
    return reply(401, { error: "auth" });
  }

  let payload: PushPayload | null = null;
  try {
    payload = parsePayload(await request.json());
  } catch {
    payload = null;
  }
  if (!payload) return reply(400, { error: "invalid" });

  const account = parseServiceAccount(env("FCM_SERVICE_ACCOUNT"));
  const serviceKey = serverKey(env);
  if (!account || !serviceKey || !env("SUPABASE_URL")) {
    return reply(503, { error: "not_configured" });
  }

  let tokens: string[];
  try {
    tokens = await loadTokens(payload.user_id, env, serviceKey, fetcher);
  } catch {
    return reply(502, { error: "database" });
  }
  if (tokens.length === 0) return reply(200, { sent: 0, removed: 0 });

  let bearer: string;
  try {
    bearer = await accessToken(account, fetcher, nowSeconds());
  } catch (error) {
    console.error(`Google anahtarı alınamadı: ${error instanceof Error ? error.message : "bilinmiyor"}`);
    return reply(502, { error: "oauth" });
  }

  const results = await Promise.all(
    tokens.map((token) => sendOne(token, payload!, account, bearer, fetcher)),
  );
  let removed = 0;
  for (const [index, result] of results.entries()) {
    if (result === "dead") {
      await removeToken(tokens[index], env, serviceKey, fetcher);
      removed++;
    }
  }
  const sent = results.filter((r) => r === "sent").length;
  return reply(200, { sent, removed, failed: results.length - sent - removed });
}

// Supabase Edge Runtime'da çalışır; testlerde yalnızca `handle` kullanılır.
type DenoRuntime = {
  serve: (handler: (request: Request) => Promise<Response>) => void;
  env: { get: (name: string) => string | undefined };
};
const runtime = (globalThis as { Deno?: DenoRuntime }).Deno;
if (runtime) {
  runtime.serve((request) => handle(request, (name) => runtime.env.get(name)));
}
