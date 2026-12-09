import { NextResponse } from "next/server";
import {
  ACCESS_COOKIE,
  createAccessToken,
  SESSION_DURATION_SECONDS,
  verifyAccessPassword,
} from "@/lib/access-auth";

export const runtime = "nodejs";

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const password = typeof body?.password === "string" ? body.password : "";

    if (!password || password.length > 512) {
      return NextResponse.json({ error: "Enter a valid access password." }, { status: 400 });
    }

    if (!verifyAccessPassword(password)) {
      return NextResponse.json({ error: "Incorrect access password." }, { status: 401 });
    }

    const response = NextResponse.json({ ok: true });
    response.cookies.set(ACCESS_COOKIE, createAccessToken(), {
      httpOnly: true,
      secure: process.env.NODE_ENV === "production",
      sameSite: "lax",
      path: "/",
      maxAge: SESSION_DURATION_SECONDS,
    });

    return response;
  } catch (error) {
    const message =
      error instanceof Error && error.message.includes("not configured")
        ? "Access protection is not configured on the server."
        : "Unable to verify access at this time.";

    return NextResponse.json({ error: message }, { status: 503 });
  }
}
