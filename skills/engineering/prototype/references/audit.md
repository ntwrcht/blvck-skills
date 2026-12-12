# Audit Branch

A cited UX audit of an interface that already exists, done as a principal product designer and UX researcher would do it. Nothing gets built. The output is a findings report that ties every problem to a named rule and a concrete fix.

If the user wants to see alternatives rather than a list of problems, use the UI branch in `ui.md`. An audit often ends there: its strategic overhauls become the variants.

## When this is the right shape

- "Audit this screen / page / flow."
- "What's wrong with this UI?" with a screenshot, wireframe, URL, or component code.
- "Do a heuristic evaluation" or "check this against WCAG".
- "Why are users dropping off at this step?" when the answer has to come from the interface itself.

## Process

### 1. Collect the brief

Get the four fields from `design-framework.md` (product type, audience, primary goal, platform). The primary goal decides severity, so do not skip it. If the user is not around, infer and mark each field `(assumed)`.

### 2. Gather the evidence

| Input | How to read it |
|---|---|
| Screenshot or wireframe | Read the image. Sizes and colors are estimates; say so. |
| URL | Open it with a browser tool if one is available, and take screenshots at the brief's platform width. If no browser tool is available, ask for a screenshot. |
| Code | Read the components and styles for the screen. Measure: compute contrast from hex values, read target sizes from CSS, count options at each decision point. |

Use more than one source when you have them. Code gives exact values; a screenshot shows what the user actually sees.

### 3. Walk the primary goal first

Step through the primary user goal as the target audience would, screen by screen. Note every place the user hesitates, has to remember something, has to guess, or could take a wrong irreversible action. Most Critical findings come from this walk.

### 4. Sweep the framework

Go through every section of `design-framework.md` in order: the 10 heuristics, the laws, visual hierarchy, then accessibility. This catches what the walk missed. Record each finding with its element, observation, rule, and fix, following the evidence rules.

### 5. Rate and sort

Assign severity with the scale in `design-framework.md`. Merge duplicates: if one root cause shows up in five places, write one finding that names all five locations.

Then split the fixes. A quick win is a change to copy, spacing, color, size, or a single component that takes hours. A strategic overhaul changes navigation, flow, or information structure and needs design work first.

### 6. Write the report

Use the report template in `design-framework.md`. Open with the brief so the reader can check the assumptions behind each severity.

The executive summary is exactly three sentences: the strength, the biggest bottleneck, and what it costs the primary goal. Readers who stop there need the one bottleneck that matters most, not a list. A second serious problem goes in the Critical table, not in a fourth sentence; count the sentences before delivering. Run the prose through `humanizer.md` before delivering; element names, values, rule names, and hex codes stay exact.

Write it to the `ux-audit` key path (see `artifact-paths.md`) when the user wants a file, and always give the executive summary and the Critical table in the reply.

## Anti-patterns

- **Findings without a rule.** "Feels cluttered" is an opinion. "Nine equal-weight actions in the header (Hick's Law, H8)" is a finding.
- **Rules without evidence.** Do not cite Fitts's Law without naming the target and its size or position.
- **Padding the tiers.** Three real Critical findings beat ten invented Minor ones.
- **Guessing what the evidence cannot show.** A screenshot says nothing about focus order. Put it under "Not checked".
- **Redesigning in the report.** Each fix is one concrete change. If the fix is "rethink the flow", it belongs in strategic overhauls, and the UI branch is where to try it.
