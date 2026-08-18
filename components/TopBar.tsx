"use client";

import { SearchBox } from "./SearchBox";
import styles from "./TopBar.module.css";

export type ViewMode = "tree" | "routes";

export function TopBar({
  projectName,
  view,
  onViewChange,
  search,
  onSearchChange,
}: {
  projectName: string;
  view: ViewMode;
  onViewChange: (view: ViewMode) => void;
  search: string;
  onSearchChange: (value: string) => void;
}) {
  return (
    <header className={styles.bar}>
      <span className={styles.brand}>Build Inspector</span>
      <span className={styles.projectLabel}>{projectName}</span>
      <div className={styles.viewSwitch} role="tablist" aria-label="View mode">
        <button
          type="button"
          role="tab"
          aria-selected={view === "tree"}
          className={`${styles.viewButton} ${view === "tree" ? styles.viewButtonActive : ""}`}
          onClick={() => onViewChange("tree")}
        >
          Tree
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={view === "routes"}
          className={`${styles.viewButton} ${view === "routes" ? styles.viewButtonActive : ""}`}
          onClick={() => onViewChange("routes")}
        >
          Routes
        </button>
      </div>
      <div className={styles.spacer} />
      <div className={styles.search}>
        <SearchBox value={search} onChange={onSearchChange} />
      </div>
    </header>
  );
}
