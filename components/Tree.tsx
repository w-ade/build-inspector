"use client";

import type { ProjectNode } from "@/lib/types";
import styles from "./Tree.module.css";

type TreeProps = {
  root: ProjectNode;
  selectedId: string | null;
  expandedIds: Set<string>;
  onSelect: (node: ProjectNode) => void;
  onToggle: (id: string) => void;
};

export function Tree({ root, selectedId, expandedIds, onSelect, onToggle }: TreeProps) {
  const children = root.children ?? [];

  if (children.length === 0) {
    return <div className={styles.empty}>No matches.</div>;
  }

  return (
    <div className={styles.tree} role="tree" aria-label="Project tree">
      {children.map((child) => (
        <TreeRow
          key={child.id}
          node={child}
          depth={0}
          selectedId={selectedId}
          expandedIds={expandedIds}
          onSelect={onSelect}
          onToggle={onToggle}
        />
      ))}
    </div>
  );
}

function TreeRow({
  node,
  depth,
  selectedId,
  expandedIds,
  onSelect,
  onToggle,
}: {
  node: ProjectNode;
  depth: number;
  selectedId: string | null;
  expandedIds: Set<string>;
  onSelect: (node: ProjectNode) => void;
  onToggle: (id: string) => void;
}) {
  const isDirectory = node.kind === "directory";
  const isExpanded = expandedIds.has(node.id);
  const isSelected = node.id === selectedId;
  const hasChildren = isDirectory && (node.children?.length ?? 0) > 0;

  return (
    <>
      <div
        role="treeitem"
        aria-selected={isSelected}
        aria-expanded={isDirectory ? isExpanded : undefined}
        tabIndex={0}
        className={`${styles.row} ${isSelected ? styles.rowSelected : ""}`}
        style={{ paddingLeft: 8 + depth * 14 }}
        onClick={() => {
          onSelect(node);
          if (hasChildren) onToggle(node.id);
        }}
        onKeyDown={(event) => {
          if (event.key === "Enter" || event.key === " ") {
            event.preventDefault();
            onSelect(node);
            if (hasChildren) onToggle(node.id);
          }
        }}
      >
        {hasChildren ? (
          <span
            className={`${styles.disclosure} ${isExpanded ? styles.disclosureOpen : ""}`}
            aria-hidden="true"
          >
            ▸
          </span>
        ) : (
          <span className={styles.disclosureSpacer} aria-hidden="true" />
        )}
        <span className={`${styles.name} ${isDirectory ? styles.nameDir : ""}`}>{node.name}</span>
        {node.route?.url ? <span className={styles.route}>{node.route.url}</span> : null}
        <span
          className={`${styles.dot} ${
            node.confidence === "verified"
              ? styles.dotVerified
              : node.confidence === "inferred"
                ? styles.dotInferred
                : styles.dotUnverified
          }`}
          aria-hidden="true"
        />
      </div>
      {hasChildren && isExpanded
        ? node.children!.map((child) => (
            <TreeRow
              key={child.id}
              node={child}
              depth={depth + 1}
              selectedId={selectedId}
              expandedIds={expandedIds}
              onSelect={onSelect}
              onToggle={onToggle}
            />
          ))
        : null}
    </>
  );
}
