"use client";

import { useMemo, useState } from "react";
import { mockProject, projectSummary, collectRoutes, idByPath, nodesById } from "@/lib/mockProject";
import { filterTree, collectDirectoryIds } from "@/lib/search";
import type { ProjectNode } from "@/lib/types";
import { Tree } from "@/components/Tree";
import { Inspector } from "@/components/Inspector";
import { RoutesView } from "@/components/RoutesView";
import { TopBar, type ViewMode } from "@/components/TopBar";
import { StatusBar } from "@/components/StatusBar";
import layoutStyles from "@/components/Layout.module.css";

const DEFAULT_EXPANDED = ["root", "src", "src-app", "app-dashboard"];
const DEFAULT_SELECTED_ID = "dashboard-page";

const allRoutes = collectRoutes();

export default function Home() {
  const [selectedId, setSelectedId] = useState<string | null>(DEFAULT_SELECTED_ID);
  const [expandedIds, setExpandedIds] = useState<Set<string>>(new Set(DEFAULT_EXPANDED));
  const [search, setSearch] = useState("");
  const [view, setView] = useState<ViewMode>("tree");

  const filteredRoot = useMemo(() => filterTree(mockProject, search) ?? { ...mockProject, children: [] }, [search]);

  const selectedNode = selectedId ? (nodesById.get(selectedId) ?? null) : null;

  function handleSelect(node: ProjectNode) {
    setSelectedId(node.id);
  }

  function handleSelectPath(path: string) {
    const id = idByPath.get(path);
    if (id) setSelectedId(id);
  }

  function handleToggle(id: string) {
    setExpandedIds((prev) => {
      const next = new Set(prev);
      if (next.has(id)) {
        next.delete(id);
      } else {
        next.add(id);
      }
      return next;
    });
  }

  function handleSearchChange(value: string) {
    setSearch(value);
    if (value.trim()) {
      setExpandedIds(new Set(collectDirectoryIds(mockProject)));
    }
  }

  return (
    <div className={layoutStyles.shell}>
      <TopBar
        projectName={projectSummary.name}
        view={view}
        onViewChange={setView}
        search={search}
        onSearchChange={handleSearchChange}
      />
      <div className={layoutStyles.body}>
        <div className={layoutStyles.treePane}>
          <p className={layoutStyles.paneHeader}>Project Tree</p>
          {view === "tree" ? (
            <Tree
              root={filteredRoot}
              selectedId={selectedId}
              expandedIds={expandedIds}
              onSelect={handleSelect}
              onToggle={handleToggle}
            />
          ) : (
            <RoutesView routes={allRoutes} selectedId={selectedId} onSelect={handleSelect} />
          )}
        </div>
        <div className={layoutStyles.divider} />
        <div className={layoutStyles.inspectorPane}>
          <Inspector node={selectedNode} onSelectPath={handleSelectPath} />
        </div>
      </div>
      <StatusBar />
    </div>
  );
}
