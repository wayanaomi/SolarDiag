// Thin fetch client for the SWI-Prolog HTTP API (prolog/server.pl).
// Every diagnostic decision is made by Prolog; this file only moves JSON.

import type {
  DiagnosisResult,
  EvaluationReport,
  KnowledgeBase,
  CaseSummary,
} from "@/types/solardiag";

const API_BASE =
  process.env.NEXT_PUBLIC_PROLOG_API_URL ?? "http://localhost:8085/api";

export type ApiResult<T> =
  | { ok: true; data: T }
  | { ok: false; error: string; unreachable?: boolean };

async function request<T>(
  path: string,
  init?: RequestInit
): Promise<ApiResult<T>> {
  try {
    const res = await fetch(`${API_BASE}${path}`, {
      ...init,
      headers: { "Content-Type": "application/json", ...init?.headers },
      cache: "no-store",
    });
    const text = await res.text();
    let json: unknown = undefined;
    if (text) {
      try {
        json = JSON.parse(text);
      } catch {
        return { ok: false, error: "The Prolog service returned a non-JSON response." };
      }
    }
    if (!res.ok) {
      const message =
        json && typeof json === "object" && "message" in json
          ? String((json as { message: unknown }).message)
          : `Prolog service responded with HTTP ${res.status}.`;
      return { ok: false, error: message };
    }
    return { ok: true, data: json as T };
  } catch {
    return {
      ok: false,
      unreachable: true,
      error:
        "Could not reach the SolarDiag Prolog reasoning service. Confirm SWI-Prolog is installed and the service is running (see docs/USER_GUIDE.md).",
    };
  }
}

export function checkHealth() {
  return request<{ status: string; service: string; version: string }>(
    "/health"
  );
}

export function submitDiagnosis(observations: Record<string, unknown>) {
  return request<DiagnosisResult>("/diagnose", {
    method: "POST",
    body: JSON.stringify(observations),
  });
}

export function validateObservations(observations: Record<string, unknown>) {
  return request<{
    valid: boolean;
    observations: { key: string; status: string }[];
    findings: { key: string; type: string; message: string }[];
  }>("/validate", {
    method: "POST",
    body: JSON.stringify(observations),
  });
}

export function getKnowledgeBase() {
  return request<KnowledgeBase>("/knowledge");
}

export function listCases() {
  return request<{ total: number; cases: CaseSummary[] }>("/cases");
}

export function getCase(caseId: string) {
  return request<DiagnosisResult>(`/cases/${encodeURIComponent(caseId)}`);
}

export function runEvaluation() {
  return request<EvaluationReport>("/evaluate", { method: "POST" });
}
