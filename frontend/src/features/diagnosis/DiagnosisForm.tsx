"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { AlertTriangle, Loader2, Send } from "lucide-react";
import { CollapsibleSection } from "@/components/ui/CollapsibleSection";
import { NumberField, SelectField, TextField } from "@/components/ui/FormFields";
import { Button } from "@/components/ui/Button";
import { FORM_SECTIONS } from "./formSchema";
import { submitDiagnosis } from "@/lib/api";

const CODE_LIST_FIELDS = new Set(["protection_flags", "alarm_codes"]);
const NUMBER_FIELDS = new Set(
  FORM_SECTIONS.flatMap((s) => s.fields).filter((f) => f.kind === "number").map((f) => f.name)
);

export function DiagnosisForm() {
  const router = useRouter();
  const [values, setValues] = useState<Record<string, string>>({});
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  function setField(name: string, v: string) {
    setValues((prev) => ({ ...prev, [name]: v }));
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setError(null);

    const payload: Record<string, unknown> = {};
    for (const [key, raw] of Object.entries(values)) {
      if (raw === "" || raw === undefined) continue;
      if (NUMBER_FIELDS.has(key)) {
        const n = Number(raw);
        if (!Number.isNaN(n)) payload[key] = n;
      } else if (CODE_LIST_FIELDS.has(key)) {
        payload[key] = raw
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean);
      } else {
        payload[key] = raw;
      }
    }

    const result = await submitDiagnosis(payload);
    setSubmitting(false);
    if (!result.ok) {
      setError(result.error);
      return;
    }
    router.push(`/results/${encodeURIComponent(result.data.case_id)}`);
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      {error && (
        <div className="flex items-start gap-3 rounded-md border border-red-700/30 bg-red-100 px-4 py-3 text-sm text-red-700">
          <AlertTriangle className="mt-0.5 h-4 w-4 flex-shrink-0" />
          <span>{error}</span>
        </div>
      )}

      {FORM_SECTIONS.map((section) => (
        <CollapsibleSection
          key={section.id}
          title={section.title}
          description={section.description}
          defaultOpen={section.defaultOpen}
        >
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {section.fields.map((field) => {
              const value = values[field.name] ?? "";
              if (field.kind === "number") {
                return (
                  <NumberField
                    key={field.name}
                    label={field.label}
                    unit={field.unit}
                    helpText={field.helpText}
                    value={value}
                    onChange={(v) => setField(field.name, v)}
                  />
                );
              }
              if (field.kind === "select") {
                return (
                  <SelectField
                    key={field.name}
                    label={field.label}
                    options={field.options}
                    helpText={field.helpText}
                    value={value}
                    onChange={(v) => setField(field.name, v)}
                  />
                );
              }
              return (
                <TextField
                  key={field.name}
                  label={field.label}
                  placeholder={field.placeholder}
                  value={value}
                  onChange={(v) => setField(field.name, v)}
                />
              );
            })}
          </div>
        </CollapsibleSection>
      ))}

      <div className="flex items-center justify-end gap-3 pt-2">
        <p className="mr-auto max-w-md text-xs text-foreground-muted">
          Every field is optional — leave a measurement blank if it is unavailable. An absent
          measurement is never treated as evidence that a fault is absent.
        </p>
        <Button type="submit" disabled={submitting}>
          {submitting ? <Loader2 className="h-4 w-4 animate-spin" /> : <Send className="h-4 w-4" />}
          {submitting ? "Running Prolog inference…" : "Run diagnosis"}
        </Button>
      </div>
    </form>
  );
}
