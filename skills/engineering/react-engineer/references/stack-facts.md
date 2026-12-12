# React Stack Facts

The React-specific facts a task must establish before generating code. The shared skeleton for reading, repairing, or skipping `.context/` is `references/project-context.md`; this file is what it points at.

## Recorded In Context

`.context/engineering.md` holds the React version, framework or build tool, React Compiler setting, hooks lint, routing, data and state libraries, styling, and test runner when the project records them. Ask before generating code when the React version is blank and the task depends on it.

## Facts That Change Generated Code

| Fact | Where to find it | Why it matters |
|---|---|---|
| React major and minor version | `package.json` → `react` | Decides whether Actions, `use`, ref as a prop (19.0), `useEffectEvent` and `<Activity>` (19.2), or `<ViewTransition>` (19.3) exist |
| Framework or build tool | `next`, `@react-router/dev`, `@tanstack/react-start`, `expo`, `vite`, `react-scripts` | A framework owns routing, data loading, and Server Components; a build tool leaves them to the app. Next.js work goes to `next-engineer`. |
| React Compiler | `babel-plugin-react-compiler` in deps plus the build config; `reactCompiler` in `next.config.*` | Decides whether new code uses manual `useMemo`, `useCallback`, and `memo` |
| Hooks lint | `eslint-plugin-react-hooks` version and preset in the ESLint config | Version 6+ `recommended` is flat config; the compiler-powered rules report purity, ref, and Effect problems |
| Data layer | TanStack Query, SWR, RTK Query, Apollo, Relay, or a router's loaders | New reads go through it instead of a fetch in an Effect |

## Stale When

Offer to update the relevant `.context/` domain file when the user mentions, or the repo shows:

- A React upgrade, especially 18 → 19 or a new 19.x minor
- React Compiler adoption, or a change in its `compilationMode`
- A move off Create React App, or between Vite, a framework, and another build tool
- A routing or data-fetching library change
- A state library adoption or removal
- A styling system or component library change
- A test runner migration, or the removal of `react-test-renderer`
- A branch strategy change

## Ask For

The bundled detector (`scripts/detect-project.sh`) inspects `package.json`, the build and lint config, `tsconfig.json`, the source tree, and git history. If it cannot run, ask for:

- React version
- Framework or build tool
- Whether React Compiler is enabled, and in which mode
- ESLint setup for `eslint-plugin-react-hooks`
- Routing library, data-fetching library, and state library
- Styling system and component library
- Test runner and e2e runner
- Main branch name, and the ticket prefix if commit or PR output is needed

## Read Anyway

Still read `package.json` and the build config. Those two reads cost nothing and prevent the most common category of wrong-version code.
