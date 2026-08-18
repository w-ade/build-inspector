"use client";

import type { ProjectNode, RouteType } from "@/lib/types";
import styles from "./RoutesView.module.css";

const ROUTE_TYPE_LABELS: Record<RouteType, string> = {
  page: "Page",
  api: "API",
  layout: "Layout",
  dynamic: "Dynamic Page",
  "route-group": "Route Group",
  parallel: "Parallel",
};

export function RoutesView({
  routes,
  selectedId,
  onSelect,
}: {
  routes: ProjectNode[];
  selectedId: string | null;
  onSelect: (node: ProjectNode) => void;
}) {
  const sorted = [...routes].sort((a, b) => (a.route!.url ?? "").localeCompare(b.route!.url ?? ""));

  return (
    <div className={styles.wrapper} role="list" aria-label="Routes">
      {sorted.map((node) => (
        <div
          key={node.id}
          role="listitem"
          tabIndex={0}
          className={`${styles.row} ${node.id === selectedId ? styles.rowSelected : ""}`}
          onClick={() => onSelect(node)}
          onKeyDown={(event) => {
            if (event.key === "Enter" || event.key === " ") {
              event.preventDefault();
              onSelect(node);
            }
          }}
        >
          <span className={styles.url}>{node.route!.url}</span>
          <span className={styles.meta}>
            <span className={styles.type}>{ROUTE_TYPE_LABELS[node.route!.type]}</span>
            <span className={styles.path}>{node.path}</span>
          </span>
        </div>
      ))}
    </div>
  );
}
