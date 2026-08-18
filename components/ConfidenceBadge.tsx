import type { Confidence } from "@/lib/types";
import styles from "./ConfidenceBadge.module.css";

const LABELS: Record<Confidence, string> = {
  verified: "Verified",
  inferred: "Inferred",
  unverified: "Unverified",
};

export function ConfidenceBadge({ confidence }: { confidence: Confidence }) {
  return (
    <span className={`${styles.badge} ${styles[confidence]}`}>
      <span className={styles.dot} aria-hidden="true" />
      {LABELS[confidence]}
    </span>
  );
}
