import { Card, CardBody } from "@/components/ui/Card";
import { SectionHeading } from "@/components/ui/SectionHeading";

export default function AboutPage() {
  return (
    <div>
      <SectionHeading title="About the System" />
      <div className="space-y-4">
        <Card>
          <CardBody className="space-y-3 text-sm leading-relaxed">
            <p>
              <strong>SolarDiag Expert System</strong> is an explainable, Prolog-based expert
              system for industrial solar photovoltaic (PV) inverter fault diagnosis and
              corrective-maintenance planning. It was built for academic demonstration, research
              evaluation and technical decision support — it is not a general industrial
              asset-management platform.
            </p>
            <p>
              All diagnostic reasoning — deductive symptom derivation, abductive fault-hypothesis
              generation, consistency-based evidence checking, and defaults/exceptions for
              non-standard operating conditions — is performed entirely by a SWI-Prolog knowledge
              base and inference engine (see <code>prolog/</code>). The Next.js frontend only
              collects observations and presents Prolog&apos;s own results and explanations; it
              never performs or overrides a diagnostic decision.
            </p>
            <p>
              The system supports 11 documented inverter fault categories plus a normal-operation
              outcome, covering DC input/DC-link, semiconductor switching, gate drivers, control/MPPT,
              thermal management, output filtering, modulation/PWM, grid interface, protection/relay,
              power-quality/synchronisation, and instrumentation/sensor faults.
            </p>
            <p className="font-medium text-red-700">
              Safety notice: SolarDiag is strictly an advisory diagnostic tool. It never switches
              inverters on or off, isolates electrical equipment, changes inverter parameters, or
              authorises maintenance work. Qualified personnel must verify every finding and follow
              manufacturer procedures and applicable electrical safety requirements before acting on
              any recommendation.
            </p>
            <p>
              See <code>PROJECT_REQUIREMENTS.md</code>, <code>docs/SYSTEM_ARCHITECTURE.md</code> and{" "}
              <code>docs/PROLOG_KNOWLEDGE_BASE.md</code> in the project repository for full technical
              documentation.
            </p>
          </CardBody>
        </Card>
      </div>
    </div>
  );
}
