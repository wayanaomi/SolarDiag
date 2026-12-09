import { createHmac, timingSafeEqual } from "node:crypto";

export const ACCESS_COOKIE = "solardiag_access";
export const SESSION_DURATION_SECONDS = 60 * 60 * 12;

function sessionSecret() {
  const secret = process.env.SOLARDIAG_SESSION_SECRET;
  if (!secret || secret.length < 32) {
    throw new Error("SOLARDIAG_SESSION_SECRET must contain at least 32 characters.");
  }
  return secret;
}

function sign(value: string) {
  return createHmac("sha256", sessionSecret()).update(value).digest("hex");
}

function safeEqual(a: string, b: string) {
  const left = Buffer.from(a);
  const right = Buffer.from(b);
  return left.length === right.length && timingSafeEqual(left, right);
}

export function verifyAccessPassword(password: string) {
  const configured = process.env.SOLARDIAG_ACCESS_PASSWORD;
  if (!configured) {
    throw new Error("SOLARDIAG_ACCESS_PASSWORD is not configured.");
  }
  return safeEqual(password, configured);
}

export function createAccessToken() {
  const expiresAt = Math.floor(Date.now() / 1000) + SESSION_DURATION_SECONDS;
  const payload = String(expiresAt);
  return `${payload}.${sign(payload)}`;
}

export function verifyAccessToken(token?: string) {
  if (!token) return false;

  try {
    const [expiresAt, signature, extra] = token.split(".");
    if (!expiresAt || !signature || extra !== undefined) return false;

    const expiry = Number(expiresAt);
    if (!Number.isSafeInteger(expiry) || expiry <= Math.floor(Date.now() / 1000)) {
      return false;
    }

    return safeEqual(signature, sign(expiresAt));
  } catch {
    return false;
  }
}
