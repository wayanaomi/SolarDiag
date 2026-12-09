import { AlertTriangle } from "lucide-react";
import { SectionHeading } from "@/components/ui/SectionHeading";
import { CollapsibleSection } from "@/components/ui/CollapsibleSection";
import { Badge } from "@/components/ui/Badge";
import { getKnowledgeBase } from "@/lib/api";

export const dynamic = "force-dynamic";

export default async function KnowledgeBasePage() {
  const res = await getKnowledgeBase();

  if (!res.ok) {
    return (
      <div className="flex items-start gap-3 rounded-md border border-red-700/30 bg-red-100 px-4 py-3 text-sm text-red-700">
        <AlertTriangle className="mt-0.5 h-4 w-4 flex-shrink-0" />
        <span>{res.error}</span>
      </div>
    );
  }

  const kb = res.data;

  return (
    <div>
      <SectionHeading
        title="Knowledge Base Explorer"
        description="The engineering knowledge the Prolog reasoning engine actually uses — not illustrative text. Every item below corresponds to a real Prolog fact or rule."
      />

      <div className="space-y-4">
        <CollapsibleSection title="Subsystems & components" description={`${kb.subsystems.length} subsystems, ${kb.components.length} components`} defaultOpen>
          <div className="space-y-4">
            {kb.subsystems.map((s) => (
              <div key={s.id}>
                <p className="text-sm font-semibold">{s.name}</p>
                <p className="text-xs text-foreground-muted">{s.description}</p>
                <ul className="mt-1 list-inside list-disc text-sm">
                  {kb.components.filter((c) => c.subsystem === s.id).map((c) => (
                    <li key={c.id}>
                      <span className="font-medium">{c.name}</span> — {c.description}
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
        </CollapsibleSection>

        <CollapsibleSection title="Fault taxonomy" description={`${kb.faults.length} fault categories`}>
          <ul className="space-y-3">
            {kb.faults.map((f) => (
              <li key={f.id}>
                <p className="text-sm font-semibold">
                  {f.name} <Badge tone="neutral">{f.subsystem.replace(/_/g, " ")}</Badge>
                </p>
                <p className="text-xs text-foreground-muted">{f.description}</p>
                <p className="text-[11px] text-foreground-muted">
                  predicate: <code>fault({f.id}, ...)</code>
                </p>
              </li>
            ))}
          </ul>
        </CollapsibleSection>

        <CollapsibleSection title="Symptoms" description={`${kb.symptoms.length} intermediate symptom conclusions`}>
          <ul className="space-y-2">
            {kb.symptoms.map((s) => (
              <li key={s.id} className="text-sm">
                <span className="font-medium">{s.id}</span> — {s.description}
                <span className="block text-[11px] text-foreground-muted">
                  related measurements: {s.related_measurements.join(", ")}
                </span>
              </li>
            ))}
          </ul>
        </CollapsibleSection>

        <CollapsibleSection title="Engineering thresholds" description={`${kb.thresholds.length} documented thresholds`}>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead>
                <tr className="border-b border-border text-foreground-muted">
                  <th className="py-2 pr-3">Measurement</th>
                  <th className="py-2 pr-3">Rule</th>
                  <th className="py-2 pr-3">Context</th>
                  <th className="py-2 pr-3">Source</th>
                  <th className="py-2 pr-3">Limitation</th>
                  <th className="py-2 pr-3">Confidence</th>
                </tr>
              </thead>
              <tbody>
                {kb.thresholds.map((t) => (
                  <tr key={t.id} className="border-b border-border align-top">
                    <td className="py-2 pr-3 font-medium">{t.measurement}</td>
                    <td className="py-2 pr-3">
                      {t.comparator} {t.value} {t.unit}
                    </td>
                    <td className="py-2 pr-3">{t.context}</td>
                    <td className="py-2 pr-3">{t.source}</td>
                    <td className="py-2 pr-3">{t.limitation}</td>
                    <td className="py-2 pr-3">
                      <Badge tone={t.confidence === "standard" ? "green" : "amber"}>{t.confidence}</Badge>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </CollapsibleSection>

        <CollapsibleSection title="Fault ↔ symptom evidence rules" description={`${kb.fault_evidence_rules.length} deductive rules`}>
          <ul className="grid grid-cols-1 gap-x-6 gap-y-1 sm:grid-cols-2 text-sm">
            {kb.fault_evidence_rules.map((r, i) => (
              <li key={i}>
                {r.fault_id.replace(/_/g, " ")} ← {r.symptom_id}{" "}
                <Badge tone={r.strength === "strong" ? "red" : r.strength === "moderate" ? "amber" : "neutral"}>
                  {r.strength}
                </Badge>
              </li>
            ))}
          </ul>
        </CollapsibleSection>

        <CollapsibleSection title="Operating modes (defaults & exceptions)" description={`${kb.operating_modes.length} modes`}>
          <ul className="space-y-1 text-sm">
            {kb.operating_modes.map((m) => (
              <li key={m.mode}>
                <span className="font-medium">{m.mode.replace(/_/g, " ")}</span> — {m.description}
              </li>
            ))}
          </ul>
        </CollapsibleSection>
      </div>
    </div>
  );
}
