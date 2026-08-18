export type Confidence = "verified" | "inferred" | "unverified";

export type RouteType =
  | "page"
  | "api"
  | "layout"
  | "dynamic"
  | "route-group"
  | "parallel";

export type GitState = "tracked" | "modified" | "untracked" | "ignored";

export type NodeKind = "file" | "directory";

export type RouteInfo = {
  type: RouteType;
  url?: string;
};

export type ProjectNode = {
  id: string;
  name: string;
  path: string;
  kind: NodeKind;
  role?: string;
  description?: string;
  whyItExists?: string;
  confidence: Confidence;
  evidence?: string[];
  route?: RouteInfo;
  relatedPaths?: string[];
  gitState?: GitState;
  children?: ProjectNode[];
};

export type ProjectSummary = {
  name: string;
  framework: string;
  language: string;
  packageManager: string;
  repository: string;
  fileCount: number;
  directoryCount: number;
  routeCount: number;
};
