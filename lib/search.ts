import type { ProjectNode } from "./types";

/** Returns true if a single node matches the query by name, path, or role. */
function nodeMatches(node: ProjectNode, query: string): boolean {
  const q = query.toLowerCase();
  return (
    node.name.toLowerCase().includes(q) ||
    node.path.toLowerCase().includes(q) ||
    (node.role?.toLowerCase().includes(q) ?? false) ||
    (node.route?.url?.toLowerCase().includes(q) ?? false)
  );
}

/**
 * Prunes a tree down to nodes that match the query, plus any ancestors
 * needed to reach them. Returns null if nothing in the subtree matches.
 */
export function filterTree(node: ProjectNode, query: string): ProjectNode | null {
  if (!query.trim()) return node;

  const selfMatches = nodeMatches(node, query);
  const filteredChildren = (node.children ?? [])
    .map((child) => filterTree(child, query))
    .filter((child): child is ProjectNode => child !== null);

  if (!selfMatches && filteredChildren.length === 0) {
    return null;
  }

  return {
    ...node,
    children: node.children ? filteredChildren : undefined,
  };
}

/** Collects the ids of every directory node in a tree, e.g. to expand all matches. */
export function collectDirectoryIds(node: ProjectNode): string[] {
  const ids = node.kind === "directory" ? [node.id] : [];
  for (const child of node.children ?? []) {
    ids.push(...collectDirectoryIds(child));
  }
  return ids;
}
