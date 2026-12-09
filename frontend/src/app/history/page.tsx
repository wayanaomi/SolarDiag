import Link from "next/link";
import { History, AlertTriangle } from "lucide-react";
import { Card, CardBody } from "@/components/ui/Card";
import { SectionHeading } from "@/components/ui/SectionHeading";
import { EmptyState } from "@/components/ui/EmptyState";
import { Button } from "@/components/ui/Button";
import { FinalStatusBadge } from "@/components/ui/StatusBadge";
import { listCases } from "@/lib/api";

export const dynamic = "force-dynamic";

export default async function HistoryPage() {
  const res = await listCases();

  return (
    <div>
      <SectionHeading
        title="Diagnostic History"
        description="Genuine diagnostic cases submitted through this application. No fabricated or sample records are ever shown here."
      />

      {!res.ok ? (
        <div className="flex items-start gap-3 rounded-md border border-red-700/30 bg-red-100 px-4 py-3 text-sm text-red-700">
          <AlertTriangle className="mt-0.5 h-4 w-4 flex-shrink-0" />
          <span>{res.error}</span>
        </div>
      ) : res.data.cases.length === 0 ? (
        <Card>
          <CardBody>
            <EmptyState
              icon={History}
              title="No diagnostic cases yet"
              description="You have not performed any diagnoses. Submit a new diagnostic case to build real history here."
              action={
                <Button href="/diagnose" variant="secondary">
                  Start a diagnosis
                </Button>
              }
            />
          </CardBody>
        </Card>
      ) : (
        <Card>
          <CardBody className="p-0">
            <ul className="divide-y divide-border">
              {[...res.data.cases]
                .sort((a, b) => (a.generated_at < b.generated_at ? 1 : -1))
                .map((c) => (
                  <li key={c.case_id} className="flex items-center justify-between px-5 py-4 text-sm">
                    <div>
                      <Link href={`/results/${c.case_id}`} className="font-medium text-navy-900 hover:underline">
                        {c.case_id}
                      </Link>
                      <p className="text-xs text-foreground-muted">{c.generated_at}</p>
                    </div>
                    <FinalStatusBadge status={c.final_diagnostic_status} />
                  </li>
                ))}
            </ul>
          </CardBody>
        </Card>
      )}
    </div>
  );
}
