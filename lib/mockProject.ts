import type { ProjectNode, ProjectSummary } from "./types";

/**
 * A deterministic, hand-authored mock Next.js project.
 *
 * This is Build Inspector's current source of truth (v0). Nothing here is
 * read from a real filesystem — see AGENTS.md and DECISIONS.md.
 */
export const mockProject: ProjectNode = {
  id: "root",
  name: "mock-project",
  path: "mock-project",
  kind: "directory",
  role: "Project Root",
  description:
    "The top-level directory of a Next.js application, containing configuration, source code, and documentation.",
  whyItExists:
    "Every project needs a root directory that anchors its configuration files and source tree.",
  confidence: "verified",
  evidence: ["Contains package.json", "Contains a src/ application directory"],
  gitState: "tracked",
  children: [
    {
      id: "readme",
      name: "README.md",
      path: "mock-project/README.md",
      kind: "file",
      role: "Project Context",
      description:
        "Explains what the project is, how to run it, and where to start reading the codebase.",
      whyItExists:
        "README.md is the conventional entry point for anyone opening a repository for the first time.",
      confidence: "verified",
      evidence: ["Filename convention: README.md"],
      gitState: "tracked",
    },
    {
      id: "agents-md",
      name: "AGENTS.md",
      path: "mock-project/AGENTS.md",
      kind: "file",
      role: "Agent Instructions",
      description:
        "Ground rules for AI coding agents working in this repository — what they may and may not do.",
      whyItExists:
        "Provides durable, repo-scoped instructions so automated contributors behave predictably across sessions.",
      confidence: "inferred",
      evidence: ["Filename convention: AGENTS.md", "Common in AI-assisted repositories"],
      gitState: "tracked",
    },
    {
      id: "changelog",
      name: "CHANGELOG.md",
      path: "mock-project/CHANGELOG.md",
      kind: "file",
      role: "Project History",
      description: "A running log of notable changes to the project, newest first.",
      whyItExists:
        "Gives humans and agents a quick way to see what changed recently without reading git log.",
      confidence: "verified",
      evidence: ["Filename convention: CHANGELOG.md"],
      gitState: "tracked",
    },
    {
      id: "decisions",
      name: "DECISIONS.md",
      path: "mock-project/DECISIONS.md",
      kind: "file",
      role: "Project Decisions",
      description:
        "Records deliberate architectural and product decisions, and the reasoning behind them.",
      whyItExists:
        "Prevents re-litigating settled questions and gives future contributors context a diff can't show.",
      confidence: "inferred",
      evidence: ["Filename convention: DECISIONS.md"],
      gitState: "tracked",
    },
    {
      id: "env-example",
      name: ".env.example",
      path: "mock-project/.env.example",
      kind: "file",
      role: "Environment Template",
      description:
        "Lists the environment variables the project expects, with placeholder or empty values.",
      whyItExists:
        "Lets a new contributor create their own .env without guessing which variables are required. The real .env is gitignored and never committed.",
      confidence: "verified",
      evidence: ["Filename convention: .env.example", "Paired with .gitignore entry for .env"],
      gitState: "tracked",
      relatedPaths: ["mock-project/.gitignore"],
    },
    {
      id: "gitignore",
      name: ".gitignore",
      path: "mock-project/.gitignore",
      kind: "file",
      role: "Configuration",
      description: "Tells Git which files and directories to exclude from version control.",
      whyItExists:
        "Keeps build output, dependencies, and local secrets out of the repository.",
      confidence: "verified",
      evidence: ["Filename convention: .gitignore", "Read by Git directly"],
      gitState: "tracked",
    },
    {
      id: "package-json",
      name: "package.json",
      path: "mock-project/package.json",
      kind: "file",
      role: "Configuration / Dependencies",
      description:
        "Declares the project's dependencies, scripts, and metadata for npm and Next.js tooling.",
      whyItExists:
        "Required by npm to install dependencies and run scripts such as dev, build, and lint.",
      confidence: "verified",
      evidence: ['Contains "next" as a dependency', 'Contains a "dev" script running next dev'],
      gitState: "tracked",
      relatedPaths: ["mock-project/package-lock.json", "mock-project/next.config.ts"],
    },
    {
      id: "package-lock",
      name: "package-lock.json",
      path: "mock-project/package-lock.json",
      kind: "file",
      role: "Configuration / Dependencies",
      description:
        "Pins exact versions of every installed dependency so installs are reproducible.",
      whyItExists: "Generated automatically by npm to lock the dependency tree.",
      confidence: "verified",
      evidence: ["Filename convention: package-lock.json", "npm-generated lockfile format"],
      gitState: "tracked",
      relatedPaths: ["mock-project/package.json"],
    },
    {
      id: "next-config",
      name: "next.config.ts",
      path: "mock-project/next.config.ts",
      kind: "file",
      role: "Configuration",
      description: "Configures Next.js build and runtime behavior for this project.",
      whyItExists:
        "Next.js looks for a next.config file at the project root to override its defaults.",
      confidence: "verified",
      evidence: ["Filename convention: next.config.ts", 'Framework = Next.js (package.json)'],
      gitState: "tracked",
    },
    {
      id: "tsconfig",
      name: "tsconfig.json",
      path: "mock-project/tsconfig.json",
      kind: "file",
      role: "Configuration",
      description: "Configures the TypeScript compiler, including path aliases and strictness.",
      whyItExists:
        "Required for TypeScript projects; Next.js and editors both read it to type-check and resolve imports.",
      confidence: "verified",
      evidence: ["Filename convention: tsconfig.json", "TypeScript source files present under src/"],
      gitState: "tracked",
    },
    {
      id: "docs",
      name: "docs",
      path: "mock-project/docs",
      kind: "directory",
      role: "Documentation",
      description: "Longer-form documentation that doesn't belong in the root README.",
      whyItExists:
        "Separates deep-dive documentation from the top-level project summary.",
      confidence: "inferred",
      evidence: ["Directory name convention: docs/"],
      gitState: "tracked",
      children: [
        {
          id: "architecture-md",
          name: "ARCHITECTURE.md",
          path: "mock-project/docs/ARCHITECTURE.md",
          kind: "file",
          role: "Documentation",
          description: "Describes how the major parts of the codebase fit together.",
          whyItExists: "Gives new contributors a map before they start reading source files.",
          confidence: "inferred",
          evidence: ["Filename convention: ARCHITECTURE.md"],
          gitState: "tracked",
        },
        {
          id: "styleguide-md",
          name: "STYLEGUIDE.md",
          path: "mock-project/docs/STYLEGUIDE.md",
          kind: "file",
          role: "Documentation",
          description: "Documents visual and code style conventions used across the project.",
          whyItExists: "Keeps contributions visually and stylistically consistent.",
          confidence: "inferred",
          evidence: ["Filename convention: STYLEGUIDE.md"],
          gitState: "tracked",
        },
      ],
    },
    {
      id: "public",
      name: "public",
      path: "mock-project/public",
      kind: "directory",
      role: "Public Assets",
      description:
        "Static files served directly at the site root, unprocessed by the build pipeline.",
      whyItExists:
        "Next.js serves anything in public/ at the corresponding URL path, e.g. public/logo.svg → /logo.svg.",
      confidence: "verified",
      evidence: ["Directory name recognized by Next.js App Router", "Framework = Next.js"],
      gitState: "tracked",
      children: [
        {
          id: "logo-svg",
          name: "logo.svg",
          path: "mock-project/public/logo.svg",
          kind: "file",
          role: "Static Asset",
          description: "The project logo, served at /logo.svg.",
          whyItExists: "Referenced by layout or header components as the site logo.",
          confidence: "inferred",
          evidence: ["Located under public/", "Common filename: logo.svg"],
          gitState: "tracked",
          relatedPaths: ["mock-project/src/components/Header.tsx"],
        },
        {
          id: "images-dir",
          name: "images",
          path: "mock-project/public/images",
          kind: "directory",
          role: "Public Assets",
          description: "A subfolder of static images served under /images/.",
          whyItExists: "Groups image assets separately from other public files.",
          confidence: "inferred",
          evidence: ["Located under public/"],
          gitState: "tracked",
          children: [
            {
              id: "project-cover-jpg",
              name: "project-cover.jpg",
              path: "mock-project/public/images/project-cover.jpg",
              kind: "file",
              role: "Static Asset",
              description: "A cover image, served at /images/project-cover.jpg.",
              whyItExists:
                "Likely used as a preview or hero image for a project card or social share.",
              confidence: "unverified",
              evidence: ["Located under public/images/"],
              gitState: "tracked",
            },
          ],
        },
      ],
    },
    {
      id: "scripts",
      name: "scripts",
      path: "mock-project/scripts",
      kind: "directory",
      role: "Scripts",
      description: "Standalone scripts run manually or via npm, outside the app's request path.",
      whyItExists:
        "Keeps one-off and maintenance scripts out of the application source tree.",
      confidence: "inferred",
      evidence: ["Directory name convention: scripts/"],
      gitState: "tracked",
      children: [
        {
          id: "seed-ts",
          name: "seed.ts",
          path: "mock-project/scripts/seed.ts",
          kind: "file",
          role: "Script",
          description: "Populates a data source with initial or example data.",
          whyItExists:
            "Filename convention (seed) strongly suggests a data-seeding script, likely run manually during setup.",
          confidence: "inferred",
          evidence: ["Filename convention: seed.ts", "Located under scripts/"],
          gitState: "tracked",
        },
      ],
    },
    {
      id: "experiments",
      name: "experiments",
      path: "mock-project/experiments",
      kind: "directory",
      role: "Experimental / Exploratory",
      description: "Work-in-progress or exploratory code not wired into the running application.",
      whyItExists:
        "Gives contributors a place to try ideas without affecting the production code path.",
      confidence: "inferred",
      evidence: ["Directory name convention: experiments/"],
      gitState: "tracked",
      children: [
        {
          id: "alternate-card-tsx",
          name: "alternate-card.tsx",
          path: "mock-project/experiments/alternate-card.tsx",
          kind: "file",
          role: "Experimental Component",
          description:
            "An alternate version of a card component, not imported anywhere in src/.",
          whyItExists:
            "Likely a design exploration kept for reference rather than active use.",
          confidence: "inferred",
          evidence: ["Located under experiments/", "Not imported by any file in src/"],
          gitState: "untracked",
          relatedPaths: ["mock-project/src/components/ProjectCard.tsx"],
        },
      ],
    },
    {
      id: "archive",
      name: "archive",
      path: "mock-project/archive",
      kind: "directory",
      role: "Historical / Inactive",
      description: "Retired code kept for historical reference, no longer part of the app.",
      whyItExists:
        "Preserves prior implementations without deleting history or cluttering active source.",
      confidence: "inferred",
      evidence: ["Directory name convention: archive/"],
      gitState: "tracked",
      children: [
        {
          id: "old-homepage-tsx",
          name: "old-homepage.tsx",
          path: "mock-project/archive/old-homepage.tsx",
          kind: "file",
          role: "Historical / Inactive",
          description: "A previous version of the homepage, superseded by src/app/page.tsx.",
          whyItExists: "Kept for reference rather than deleted outright.",
          confidence: "inferred",
          evidence: ["Located under archive/", "Not part of the src/app route tree"],
          gitState: "tracked",
          relatedPaths: ["mock-project/src/app/page.tsx"],
        },
      ],
    },
    {
      id: "src",
      name: "src",
      path: "mock-project/src",
      kind: "directory",
      role: "Application Code",
      description: "Contains all application source code for this project.",
      whyItExists:
        "Separates source code from root-level configuration and documentation files.",
      confidence: "verified",
      evidence: ["tsconfig.json paths reference src/", "Contains app/ recognized by Next.js"],
      gitState: "tracked",
      children: [
        {
          id: "src-app",
          name: "app",
          path: "mock-project/src/app",
          kind: "directory",
          role: "App Router",
          description:
            "Defines the application's routes using the Next.js App Router file-system convention.",
          whyItExists:
            "Next.js treats src/app (or app/) as the root of the route tree: folders become URL segments, and special filenames (page.tsx, layout.tsx, route.ts) become route behavior.",
          confidence: "verified",
          evidence: ['Framework = Next.js', "Directory named app/ under src/"],
          gitState: "tracked",
          children: [
            {
              id: "app-layout",
              name: "layout.tsx",
              path: "mock-project/src/app/layout.tsx",
              kind: "file",
              role: "Layout",
              description:
                "Defines the shared HTML shell and layout wrapping every route in the application.",
              whyItExists:
                "Next.js requires a root layout.tsx in the app directory to render <html> and <body> and any UI shared across all pages.",
              confidence: "verified",
              evidence: ["Filename convention: layout.tsx", "Located at the root of src/app/"],
              route: { type: "layout" },
              gitState: "tracked",
              relatedPaths: ["mock-project/src/app/globals.css", "mock-project/src/app/page.tsx"],
            },
            {
              id: "app-page",
              name: "page.tsx",
              path: "mock-project/src/app/page.tsx",
              kind: "file",
              role: "Page Route",
              description: "Defines the UI rendered when someone visits the site root, /.",
              whyItExists:
                "Next.js uses page.tsx as the entry point for a browser-accessible route inside the App Router. A page.tsx directly under src/app/ maps to the root URL.",
              confidence: "verified",
              evidence: ["Filename convention: page.tsx", "Located at the root of src/app/"],
              route: { type: "page", url: "/" },
              gitState: "tracked",
              relatedPaths: ["mock-project/src/app/layout.tsx", "mock-project/archive/old-homepage.tsx"],
            },
            {
              id: "app-globals-css",
              name: "globals.css",
              path: "mock-project/src/app/globals.css",
              kind: "file",
              role: "Styles",
              description: "Global CSS applied across the entire application.",
              whyItExists:
                "Imported once from the root layout so base styles apply to every route.",
              confidence: "verified",
              evidence: ["Imported by layout.tsx", "Filename convention: globals.css"],
              gitState: "tracked",
              relatedPaths: ["mock-project/src/app/layout.tsx"],
            },
            {
              id: "app-dashboard",
              name: "dashboard",
              path: "mock-project/src/app/dashboard",
              kind: "directory",
              role: "App Router",
              description: "Route segment folder for the /dashboard page.",
              whyItExists:
                "A folder under src/app becomes a URL segment; the dashboard folder produces the /dashboard path.",
              confidence: "verified",
              evidence: ["Contains page.tsx", "Directory located under src/app/"],
              route: { type: "page", url: "/dashboard" },
              gitState: "tracked",
              children: [
                {
                  id: "dashboard-page",
                  name: "page.tsx",
                  path: "mock-project/src/app/dashboard/page.tsx",
                  kind: "file",
                  role: "Page Route",
                  description: "Defines the UI rendered when someone visits /dashboard.",
                  whyItExists:
                    "Next.js uses page.tsx as the entry point for a browser-accessible route inside the App Router.",
                  confidence: "verified",
                  evidence: ["Filename convention: page.tsx", "Located under src/app/dashboard/"],
                  route: { type: "page", url: "/dashboard" },
                  gitState: "tracked",
                  relatedPaths: [
                    "mock-project/src/components/ProjectCard.tsx",
                    "mock-project/src/hooks/useProjects.ts",
                  ],
                },
              ],
            },
            {
              id: "app-projects",
              name: "projects",
              path: "mock-project/src/app/projects",
              kind: "directory",
              role: "App Router",
              description: "Route segment folder that contains the dynamic project detail route.",
              whyItExists: "Groups the /projects/[slug] dynamic route under a stable path.",
              confidence: "verified",
              evidence: ["Contains a [slug] dynamic segment folder"],
              gitState: "tracked",
              children: [
                {
                  id: "app-projects-slug",
                  name: "[slug]",
                  path: "mock-project/src/app/projects/[slug]",
                  kind: "directory",
                  role: "App Router",
                  description:
                    "A dynamic route segment. The folder name in brackets becomes a URL parameter.",
                  whyItExists:
                    "Next.js uses bracketed folder names ([slug]) to create dynamic route segments that match any value at that position in the URL.",
                  confidence: "verified",
                  evidence: ["Folder name in brackets: [slug]", "Contains page.tsx"],
                  route: { type: "dynamic", url: "/projects/[slug]" },
                  gitState: "tracked",
                  children: [
                    {
                      id: "projects-slug-page",
                      name: "page.tsx",
                      path: "mock-project/src/app/projects/[slug]/page.tsx",
                      kind: "file",
                      role: "Dynamic Page Route",
                      description:
                        "Defines the UI rendered for /projects/[slug], where [slug] represents a dynamic route segment — e.g. /projects/build-inspector.",
                      whyItExists:
                        "Renders a single project's detail page using the slug value from the URL to look up data.",
                      confidence: "verified",
                      evidence: [
                        "Filename convention: page.tsx",
                        "Parent folder is a bracketed dynamic segment: [slug]",
                      ],
                      route: { type: "dynamic", url: "/projects/[slug]" },
                      gitState: "tracked",
                      relatedPaths: ["mock-project/src/data/projects.ts", "mock-project/src/lib/api.ts"],
                    },
                  ],
                },
              ],
            },
            {
              id: "app-marketing-group",
              name: "(marketing)",
              path: "mock-project/src/app/(marketing)",
              kind: "directory",
              role: "Route Group",
              description:
                "A route group used to organize routes without affecting the URL structure.",
              whyItExists:
                "Next.js treats a folder name wrapped in parentheses, like (marketing), as a Route Group: it organizes files on disk but does NOT appear in the URL. src/app/(marketing)/about/page.tsx still maps to /about, not /marketing/about.",
              confidence: "verified",
              evidence: ["Folder name in parentheses: (marketing)", "Next.js App Router route group convention"],
              gitState: "tracked",
              children: [
                {
                  id: "app-about",
                  name: "about",
                  path: "mock-project/src/app/(marketing)/about",
                  kind: "directory",
                  role: "App Router",
                  description: "Route segment folder for the /about page.",
                  whyItExists:
                    "Because (marketing) is a route group and not a real segment, about/ contributes the only visible segment: /about.",
                  confidence: "verified",
                  evidence: ["Contains page.tsx", "Parent (marketing) is a non-URL route group"],
                  route: { type: "page", url: "/about" },
                  gitState: "tracked",
                  children: [
                    {
                      id: "about-page",
                      name: "page.tsx",
                      path: "mock-project/src/app/(marketing)/about/page.tsx",
                      kind: "file",
                      role: "Page Route",
                      description:
                        "Defines the UI rendered when someone visits /about. The (marketing) route group in the path above does not appear in the URL.",
                      whyItExists:
                        "Next.js uses page.tsx as the entry point for a browser-accessible route; (marketing) exists purely to group marketing-related routes in the file tree.",
                      confidence: "verified",
                      evidence: ["Filename convention: page.tsx", "Route group (marketing) is organizational only"],
                      route: { type: "page", url: "/about" },
                      gitState: "tracked",
                    },
                  ],
                },
              ],
            },
            {
              id: "app-modal-slot",
              name: "@modal",
              path: "mock-project/src/app/@modal",
              kind: "directory",
              role: "Parallel Route",
              description:
                "A named parallel route slot, rendered alongside the page rather than replacing it.",
              whyItExists:
                "Next.js treats a folder name prefixed with @, like @modal, as a parallel route slot. It does NOT create a /@modal URL segment — instead the layout renders it as a named slot (e.g. a modal overlay) alongside the default route content.",
              confidence: "verified",
              evidence: ["Folder name prefixed with @: @modal", "Next.js App Router parallel route convention"],
              route: { type: "parallel" },
              gitState: "tracked",
              children: [
                {
                  id: "modal-default",
                  name: "default.tsx",
                  path: "mock-project/src/app/@modal/default.tsx",
                  kind: "file",
                  role: "Parallel Route",
                  description:
                    "The fallback UI rendered in the @modal slot when no more specific match is active — typically nothing (null).",
                  whyItExists:
                    "Next.js requires a default.tsx for a parallel route slot so it has defined content when not explicitly filled, avoiding a 404 on routes that don't populate the slot.",
                  confidence: "verified",
                  evidence: ["Filename convention: default.tsx", "Located inside a parallel route slot (@modal)"],
                  route: { type: "parallel" },
                  gitState: "tracked",
                },
              ],
            },
            {
              id: "app-api",
              name: "api",
              path: "mock-project/src/app/api",
              kind: "directory",
              role: "App Router",
              description: "Groups API route handlers under the /api URL prefix.",
              whyItExists:
                "A conventional location for server-side request handlers that return data instead of HTML.",
              confidence: "verified",
              evidence: ["Contains route.ts files", "Directory located under src/app/"],
              gitState: "tracked",
              children: [
                {
                  id: "api-projects",
                  name: "projects",
                  path: "mock-project/src/app/api/projects",
                  kind: "directory",
                  role: "App Router",
                  description: "Route segment folder for the /api/projects endpoint.",
                  whyItExists: "Contains the route.ts handler that responds to /api/projects.",
                  confidence: "verified",
                  evidence: ["Contains route.ts"],
                  route: { type: "api", url: "/api/projects" },
                  gitState: "tracked",
                  children: [
                    {
                      id: "api-projects-route",
                      name: "route.ts",
                      path: "mock-project/src/app/api/projects/route.ts",
                      kind: "file",
                      role: "API Route",
                      description:
                        "Defines request handlers (e.g. GET, POST) for /api/projects. Unlike page.tsx, route.ts does not render a visible page — it returns data, typically JSON.",
                      whyItExists:
                        "Next.js uses route.ts as the entry point for an API route inside the App Router, exporting one function per HTTP method it supports.",
                      confidence: "verified",
                      evidence: ["Filename convention: route.ts", "Located under src/app/api/"],
                      route: { type: "api", url: "/api/projects" },
                      gitState: "tracked",
                      relatedPaths: ["mock-project/src/data/projects.ts", "mock-project/src/lib/api.ts"],
                    },
                  ],
                },
              ],
            },
          ],
        },
        {
          id: "src-components",
          name: "components",
          path: "mock-project/src/components",
          kind: "directory",
          role: "UI Components",
          description: "Reusable React components shared across multiple routes.",
          whyItExists:
            "Keeps presentational UI building blocks separate from route-level page components.",
          confidence: "verified",
          evidence: ["Directory name convention: components/", "Contains .tsx React components"],
          gitState: "tracked",
          children: [
            {
              id: "button-tsx",
              name: "Button.tsx",
              path: "mock-project/src/components/Button.tsx",
              kind: "file",
              role: "UI Component",
              description: "A reusable button component with shared styling and behavior.",
              whyItExists:
                "Centralizes button appearance so it doesn't need to be reimplemented per page.",
              confidence: "inferred",
              evidence: ["PascalCase filename convention for a component", "Located under src/components/"],
              gitState: "tracked",
            },
            {
              id: "project-card-tsx",
              name: "ProjectCard.tsx",
              path: "mock-project/src/components/ProjectCard.tsx",
              kind: "file",
              role: "UI Component",
              description: "Renders a summary card for a single project, used in lists and grids.",
              whyItExists:
                "Reused by both the dashboard and the marketing pages to display project summaries consistently.",
              confidence: "inferred",
              evidence: ["PascalCase filename convention for a component", "Name matches data shape in src/data/projects.ts"],
              gitState: "tracked",
              relatedPaths: [
                "mock-project/src/app/dashboard/page.tsx",
                "mock-project/src/data/projects.ts",
                "mock-project/experiments/alternate-card.tsx",
              ],
            },
            {
              id: "header-tsx",
              name: "Header.tsx",
              path: "mock-project/src/components/Header.tsx",
              kind: "file",
              role: "UI Component",
              description: "The site header, including navigation and the project logo.",
              whyItExists: "Rendered from the root layout so it appears on every page.",
              confidence: "inferred",
              evidence: ["PascalCase filename convention for a component"],
              gitState: "tracked",
              relatedPaths: ["mock-project/src/app/layout.tsx", "mock-project/public/logo.svg"],
            },
          ],
        },
        {
          id: "src-data",
          name: "data",
          path: "mock-project/src/data",
          kind: "directory",
          role: "Application Data",
          description: "Static or mock application data used by pages and components.",
          whyItExists:
            "Provides data to render without requiring a live backend during development.",
          confidence: "inferred",
          evidence: ["Directory name convention: data/"],
          gitState: "tracked",
          children: [
            {
              id: "projects-data-ts",
              name: "projects.ts",
              path: "mock-project/src/data/projects.ts",
              kind: "file",
              role: "Application Data",
              description: "A list of project records used by the dashboard, project pages, and API route.",
              whyItExists:
                "Acts as the single source of project data referenced across multiple routes.",
              confidence: "inferred",
              evidence: ["Referenced from src/app/api/projects/route.ts and dynamic project pages"],
              gitState: "tracked",
              relatedPaths: [
                "mock-project/src/app/api/projects/route.ts",
                "mock-project/src/app/projects/[slug]/page.tsx",
              ],
            },
          ],
        },
        {
          id: "src-hooks",
          name: "hooks",
          path: "mock-project/src/hooks",
          kind: "directory",
          role: "React Hooks",
          description: "Custom React hooks shared across components and pages.",
          whyItExists: "Encapsulates reusable stateful logic outside of any single component.",
          confidence: "verified",
          evidence: ["Directory name convention: hooks/", "Contains a use-prefixed hook file"],
          gitState: "tracked",
          children: [
            {
              id: "use-projects-ts",
              name: "useProjects.ts",
              path: "mock-project/src/hooks/useProjects.ts",
              kind: "file",
              role: "React Hook",
              description: "Fetches and manages project data for use in client components.",
              whyItExists:
                "React hook naming convention (use-prefix) signals shared stateful data-fetching logic.",
              confidence: "inferred",
              evidence: ["Filename convention: useProjects.ts (use-prefix)", "Located under src/hooks/"],
              gitState: "tracked",
              relatedPaths: ["mock-project/src/app/dashboard/page.tsx", "mock-project/src/lib/api.ts"],
            },
          ],
        },
        {
          id: "src-lib",
          name: "lib",
          path: "mock-project/src/lib",
          kind: "directory",
          role: "Application Utilities",
          description: "Shared utility functions and helpers used across the application.",
          whyItExists:
            "Groups non-component, non-hook logic (formatting, API calls) in one place.",
          confidence: "verified",
          evidence: ["Directory name convention: lib/"],
          gitState: "tracked",
          children: [
            {
              id: "api-ts",
              name: "api.ts",
              path: "mock-project/src/lib/api.ts",
              kind: "file",
              role: "Application Utility",
              description: "Wraps data-fetching calls used by pages, the API route, and hooks.",
              whyItExists:
                "Centralizes fetch logic so pages and hooks don't duplicate request handling.",
              confidence: "inferred",
              evidence: ["Referenced from useProjects.ts and dynamic project page"],
              gitState: "tracked",
              relatedPaths: [
                "mock-project/src/hooks/useProjects.ts",
                "mock-project/src/app/projects/[slug]/page.tsx",
              ],
            },
            {
              id: "format-date-ts",
              name: "formatDate.ts",
              path: "mock-project/src/lib/formatDate.ts",
              kind: "file",
              role: "Application Utility",
              description: "Formats date values for consistent display across the UI.",
              whyItExists:
                "Filename and location strongly suggest a small date-formatting helper.",
              confidence: "inferred",
              evidence: ["Filename convention: formatDate.ts", "Located under src/lib/"],
              gitState: "tracked",
            },
            {
              id: "mystery-ts",
              name: "mystery.ts",
              path: "mock-project/src/lib/mystery.ts",
              kind: "file",
              role: "Unknown",
              description:
                "This is a TypeScript source file inside the project, but its project-specific responsibility has not been verified.",
              whyItExists:
                "We can confirm its location and file type, but not why it exists or what it is meant to do. Build Inspector does not fabricate a purpose it cannot support with evidence.",
              confidence: "unverified",
              evidence: ["Located under src/lib/", "TypeScript source file (.ts)"],
              gitState: "tracked",
            },
          ],
        },
        {
          id: "src-styles",
          name: "styles",
          path: "mock-project/src/styles",
          kind: "directory",
          role: "Styles",
          description: "Shared style definitions used across the application.",
          whyItExists: "Groups design tokens and shared CSS apart from component-level styles.",
          confidence: "inferred",
          evidence: ["Directory name convention: styles/"],
          gitState: "tracked",
          children: [
            {
              id: "tokens-css",
              name: "tokens.css",
              path: "mock-project/src/styles/tokens.css",
              kind: "file",
              role: "Design Tokens",
              description: "Defines shared CSS custom properties such as colors and spacing.",
              whyItExists:
                "Filename convention (tokens) strongly suggests a design-token stylesheet.",
              confidence: "inferred",
              evidence: ["Filename convention: tokens.css", "Located under src/styles/"],
              gitState: "tracked",
            },
          ],
        },
        {
          id: "src-types",
          name: "types",
          path: "mock-project/src/types",
          kind: "directory",
          role: "Type Definitions",
          description: "Shared TypeScript type and interface definitions.",
          whyItExists: "Keeps cross-cutting types available to any file without duplication.",
          confidence: "verified",
          evidence: ["Directory name convention: types/", "Contains .ts type-only files"],
          gitState: "tracked",
          children: [
            {
              id: "project-types-ts",
              name: "project.ts",
              path: "mock-project/src/types/project.ts",
              kind: "file",
              role: "Type Definitions",
              description: "Defines the shape of a Project record used throughout the app.",
              whyItExists:
                "Provides a single, shared type so project data stays consistent across data, components, and routes.",
              confidence: "inferred",
              evidence: ["Referenced by src/data/projects.ts and src/components/ProjectCard.tsx"],
              gitState: "tracked",
              relatedPaths: ["mock-project/src/data/projects.ts", "mock-project/src/components/ProjectCard.tsx"],
            },
          ],
        },
      ],
    },
  ],
};

export const projectSummary: ProjectSummary = {
  name: "mock-project",
  framework: "Next.js",
  language: "TypeScript",
  packageManager: "npm",
  repository: "Git",
  fileCount: countNodes(mockProject, "file"),
  directoryCount: countNodes(mockProject, "directory"),
  routeCount: countRoutes(mockProject),
};

function countNodes(node: ProjectNode, kind: "file" | "directory"): number {
  let count = node.kind === kind ? 1 : 0;
  for (const child of node.children ?? []) {
    count += countNodes(child, kind);
  }
  return count;
}

function countRoutes(node: ProjectNode): number {
  let count = node.route?.url ? 1 : 0;
  for (const child of node.children ?? []) {
    count += countRoutes(child);
  }
  return count;
}

/** Flattened list of every node with a resolvable route, for the Routes view. */
export function collectRoutes(node: ProjectNode = mockProject): ProjectNode[] {
  const routes: ProjectNode[] = [];
  if (node.route?.url) {
    routes.push(node);
  }
  for (const child of node.children ?? []) {
    routes.push(...collectRoutes(child));
  }
  return routes;
}

/** Flattened list of every node in the tree, for search. */
export function flattenNodes(node: ProjectNode = mockProject): ProjectNode[] {
  const nodes: ProjectNode[] = [node];
  for (const child of node.children ?? []) {
    nodes.push(...flattenNodes(child));
  }
  return nodes;
}

/** Lookup table from node id to node, built once at module load. */
export const nodesById: Map<string, ProjectNode> = new Map(
  flattenNodes().map((node) => [node.id, node])
);

/** Lookup table from full path to node id, for resolving relatedPaths. */
export const idByPath: Map<string, string> = new Map(
  flattenNodes().map((node) => [node.path, node.id])
);
