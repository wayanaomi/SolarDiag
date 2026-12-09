import { notFound } from "next/navigation";
import { AlertTriangle } from "lucide-react";
import { getCase } from "@/lib/api";
import { ResultsView } from "@/features/diagnosis/ResultsView";

export const dynamic = "force-dynamic";

export default async function ResultsPage({
  params,
}: {
  params: Promise<{ caseId: string }>;
}) {
  const { caseId } = await params;
  const result = await getCase(caseId);

  if (!result.ok) {
    if (result.unreachable) {
      return (
        <div className="flex items-start gap-3 rounded-md border border-red-700/30 bg-red-100 px-4 py-3 text-sm text-red-700">
          <AlertTriangle className="mt-0.5 h-4 w-4 flex-shrink-0" />
          <span>{result.error}</span>
        </div>
      );
    }
    notFound();
  }

  return <ResultsView result={result.data} />;
}
