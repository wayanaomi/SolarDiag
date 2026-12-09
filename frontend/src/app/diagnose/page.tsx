import { SectionHeading } from "@/components/ui/SectionHeading";
import { DiagnosisForm } from "@/features/diagnosis/DiagnosisForm";

export default function DiagnosePage() {
  return (
    <div>
      <SectionHeading
        title="New Diagnostic Case"
        description="Enter available inverter observations. Unavailable measurements can be left blank — SolarDiag never treats an absent measurement as evidence that a fault is absent."
      />
      <DiagnosisForm />
    </div>
  );
}
