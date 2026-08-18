"use client";

import type { ProjectNode, RouteType } from "@/lib/types";
import { nodesById, idByPath } from "@/lib/mockProject";
import { ConfidenceBadge } from "./ConfidenceBadge";
import styles from "./Inspector.module.css";

const ROUTE_TYPE_LABELS: Record<RouteType, string> = {
  page: "Page Route",
  api: "API Route",
  layout: "Layout",
  dynamic: "Dynamic Page Route",
  "route-group": "Route Group",
  parallel: "Parallel Route",
};

const GIT_STATE_LABELS: Record<string, string> = {
  tracked: "Tracked",
  modified: "Modified",
  untracked: "Untracked",
  ignored: "Ignored",
};

export function Inspector({
  node,
  onSelectPath,
}: {
  node: ProjectNode | null;
  onSelectPath: (path: string) => void;
}) {
  if (!node) {
    return (
      <div className={styles.panel}>
        <p className={styles.empty}>Select a file or folder to inspect it.</p>
      </div>
    );
  }

  const relatedNodes = (node.relatedPaths ?? [])
    .map((path) => {
      const id = idByPath.get(path);
      return id ? nodesById.get(id) : undefined;
    })
    .filter((n): n is ProjectNode => Boolean(n));

  return (
    <div className={styles.panel}>
      <p className={styles.path}>{node.path}</p>
      <h2 className={styles.name}>{node.name}</h2>

      <div className={styles.metaRow}>
        {node.role ? <span className={styles.pill}>{node.role}</span> : null}
        {node.route ? (
          <span className={`${styles.pill} ${styles.routePill}`}>
            {ROUTE_TYPE_LABELS[node.route.type]}
            {node.route.url ? ` · ${node.route.url}` : ""}
          </span>
        ) : null}
        <ConfidenceBadge confidence={node.confidence} />
      </div>

      {node.description ? (
        <div className={styles.section}>
          <p className={styles.sectionTitle}>Description</p>
          <p className={styles.sectionBody}>{node.description}</p>
        </div>
      ) : null}

      {node.whyItExists ? (
        <div className={styles.section}>
          <p className={styles.sectionTitle}>Why it exists</p>
          <p className={styles.sectionBody}>{node.whyItExists}</p>
        </div>
      ) : null}

      {relatedNodes.length > 0 ? (
        <div className={styles.section}>
          <p className={styles.sectionTitle}>Related items</p>
          <ul className={styles.list}>
            {relatedNodes.map((related) => (
              <li
                key={related.id}
                className={styles.listItem}
                onClick={() => onSelectPath(related.path)}
              >
                {related.path}
              </li>
            ))}
          </ul>
        </div>
      ) : null}

      {node.evidence && node.evidence.length > 0 ? (
        <div className={styles.section}>
          <p className={styles.sectionTitle}>Evidence</p>
          <ul className={styles.evidenceList}>
            {node.evidence.map((item) => (
              <li key={item} className={styles.evidenceItem}>
                {item}
              </li>
            ))}
          </ul>
        </div>
      ) : null}

      {node.gitState ? (
        <>
          <hr className={styles.divider} />
          <p className={styles.gitState}>Git: {GIT_STATE_LABELS[node.gitState] ?? node.gitState}</p>
        </>
      ) : null}
    </div>
  );
}
