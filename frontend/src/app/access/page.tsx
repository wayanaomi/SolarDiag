"use client";

import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { Eye, EyeOff, LockKeyhole, Sun } from "lucide-react";

export default function AccessPage() {
  const router = useRouter();
  const [password, setPassword] = useState("");
  const [visible, setVisible] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setLoading(true);

    try {
      const response = await fetch("/api/access/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ password }),
      });

      const result = await response.json();

      if (!response.ok) {
        setError(result.error || "Access could not be verified.");
        return;
      }

      const requested = new URLSearchParams(window.location.search).get("next");
      const destination =
        requested && requested.startsWith("/") && !requested.startsWith("//")
          ? requested
          : "/";

      router.replace(destination);
    } catch {
      setError("Unable to connect. Please try again.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="access-screen">
      <section className="access-panel">
        <div className="access-brand">
          <div className="access-brand-icon">
            <Sun size={27} strokeWidth={1.8} />
          </div>
          <span>SolarDiag</span>
        </div>

        <div className="access-heading">
          <div className="access-lock-icon">
            <LockKeyhole size={20} />
          </div>
          <p className="access-eyebrow">RESTRICTED SYSTEM ACCESS</p>
          <h1>SolarDiag Access</h1>
          
        </div>

        <form onSubmit={handleSubmit} className="access-form">
          <label htmlFor="access-password">Access password</label>
          <div className="access-input-wrap">
            <input
              id="access-password"
              type={visible ? "text" : "password"}
              value={password}
              onChange={(event) => setPassword(event.target.value)}
              placeholder="Enter access password"
              autoComplete="current-password"
              required
              autoFocus
            />
            <button
              type="button"
              className="access-visibility"
              onClick={() => setVisible((current) => !current)}
              aria-label={visible ? "Hide password" : "Show password"}
            >
              {visible ? <EyeOff size={19} /> : <Eye size={19} />}
            </button>
          </div>

          {error && <p className="access-error" role="alert">{error}</p>}

          <button type="submit" className="access-submit" disabled={loading || !password}>
            {loading ? "Verifying access..." : "Unlock dashboard"}
          </button>
        </form>

        <p className="access-footer">
          Authorised access only · Industrial PV diagnostic system
        </p>
      </section>
    </main>
  );
}
