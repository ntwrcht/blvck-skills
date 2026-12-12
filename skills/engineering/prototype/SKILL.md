---
name: prototype
description: "Builds throwaway prototypes and audits interfaces as a principal product designer: a shareable HTML file to feel out a state model, switchable UI variants designed against a brief and audited before handover, or a cited audit of an existing screen against Nielsen's heuristics, UX laws, visual hierarchy, and WCAG 2.1 AA. Use when sanity-checking whether logic or a state model feels right, exploring what a page or component should look like, feeling out an API shape before committing, or auditing a screenshot, wireframe, URL, or UI code for usability and accessibility problems."
---

# Prototype

A prototype is **throwaway code that answers a question**. The question decides the shape.

For anything a user will look at, work as a principal product designer and UX researcher: start from a brief (product type, audience, primary goal, platform), design against named principles, and cite the rule behind every judgment. `references/design-framework.md` holds that framework.

## When to Use

Use this skill for "prototype", "spike", "throwaway", "sanity-check this", "does this feel right", "what should this look like", "show me a few options", "feel out the API / state model before I write it", "audit this screen", "UX review", "heuristic evaluation", or "check this against WCAG".

Three questions route to three branches — see **Pick a branch**.

## When Not to Use

- **The decision is about terminology or an architectural commitment, not a feeling.** Use `domain-modeling` to pin down contested terms and record an ADR. Prototype answers *"does this model feel right when I push it?"*; domain-modeling answers *"what do we call this, and what did we decide?"* Feel it out here, then record the verdict there.
- **The question is the interface's shape, not how it feels to drive.** Use `codebase-design` — its Design It Twice path compares several interfaces on paper, in parallel, before anything is built. Prototype here once one is chosen and the question becomes "does it hold under real cases?"
- **The fix is already known and only needs implementing.** Changing a color token or adding an `aria-label` is ordinary code work; use the framework's engineer skill (`next-engineer`, `angular-engineer`) or just make the change.
- **The question is about users, not the interface.** Interview notes, survey answers, and support tickets go to `discovery-synthesis`. An audit judges a screen against principles; it does not replace evidence from real users.
- **You already know the answer.** No open question, no prototype — write the real code.
- **The output needs to be kept and maintained.** This skill produces disposable code by design; anything durable gets rewritten under normal constraints when the answer is folded in. Throwaway does not mean deleted — see **Rules for the building branches**, rule 6.

## Artifacts

- Produces: throwaway prototype code placed next to the module or page it prototypes for — locality is the convention, there is no fixed output path. Plus the captured answer (commit message, ADR, or issue) and the prototype itself committed to a `prototype/<name>` branch out of main. The UI and audit branches also produce an audit report, written to the `ux-audit` key path when the user wants a file — see `references/artifact-paths.md` (default `.context/ux-audit/<slug>.md`).
- Consumes: for the audit branch, the interface under review (screenshot, wireframe, URL, or code). Otherwise nothing.

## Pick a branch

Identify which question is being answered — from the user's prompt, the surrounding code, or by asking if the user is around:

- **"Does this logic / state model feel right?"** → `references/logic.md`. Build a single shareable HTML file — free-play buttons plus tabbed guided walkthroughs — that pushes the state machine through cases that are hard to reason about on paper, and that a non-developer can drive.
- **"What should this look like?"** → `references/ui.md`. Collect the brief, then generate several radically different UI variants on a single route, each with a stated design stance, switchable via a URL search param and a floating bottom bar. Audit them against the framework before handing over.
- **"What's wrong with this interface?"** → `references/audit.md`. Audit an existing screenshot, wireframe, URL, or code against the framework and deliver a cited, prioritized findings report. Nothing gets built.

The branches produce very different artifacts — getting this wrong wastes the whole prototype. If the question is genuinely ambiguous and the user isn't reachable, default to whichever branch better matches the surrounding code (a backend module → logic; a page or component → UI; a finished screen handed over with "thoughts?" → audit) and state the assumption at the top of the output.

## Rules for the building branches

These apply to the logic and UI branches. The audit branch builds nothing; its rules are in `references/audit.md`.

1. **Throwaway from day one, and clearly marked as such.** Locate the prototype code close to where it will actually be used (next to the module or page it's prototyping for) so context is obvious — but name it so a casual reader can see it's a prototype, not production. For throwaway UI routes, obey whatever routing convention the project already uses; don't invent a new top-level structure.
2. **Trivial to run.** A UI prototype starts from one command in the project's task runner — `pnpm <name>`, `python <path>`, `bun <path>`, etc. A logic demo is a single HTML file the user double-clicks. Either way, no thinking required to start it.
3. **No persistence by default.** State lives in memory. Persistence is the thing the prototype is _checking_, not something it should depend on. If the question explicitly involves a database, hit a scratch DB or a local file with a clear "PROTOTYPE — wipe me" name.
4. **Skip the engineering polish, keep the design floor.** No tests, no error handling beyond what makes the prototype _runnable_, no abstractions. The point is to learn something fast. UI variants still meet the accessibility floor in `references/design-framework.md`, because a variant that fails it cannot be judged fairly.
5. **Surface the state.** After every action (logic) or on every variant switch (UI), print or render the full relevant state so the user can see what changed.
6. **Capture it when done.** Fold the validated decision into the real code, then capture the prototype itself as a **primary source**: commit it to a throwaway `prototype/<name>` branch, out of main, and leave a context pointer to that branch on the implementation issue. Capture the answer too — the verdict and the question it settled — in the issue or a commit. The main branch keeps only the validated decision, so nothing rots there, while the exploration stays findable.

## When done

Two things get captured, and they go to different places.

The **answer** is the durable artifact: the verdict plus the question it settled. Write it to a commit message, an ADR, or the implementation issue. If the user is around, that capture is a quick conversation; if not, leave the placeholder so they (or you, on the next pass) can fill in the verdict.

The **prototype** is a primary source, not rubbish. Throwaway means out of main, not deleted: commit it to a `prototype/<name>` branch and leave a context pointer to that branch on the implementation issue. A written-up verdict flattens what the prototype showed; the branch keeps the thing itself re-runnable when someone later asks "why did we decide that?" Main stays clean, because variant components and prototype shells left in main rot fast and confuse the next reader.

## Reference Map

- `references/logic.md`: the logic/state branch — single shareable HTML file, free-play buttons, tabbed guided walkthroughs.
- `references/ui.md`: the look-and-feel branch — brief, several radically different variants on one route with a design stance each, an audit gate before handover.
- `references/audit.md`: the audit branch — a cited, prioritized UX audit of an existing screenshot, wireframe, URL, or code.
- `references/design-framework.md`: the principal designer's framework — the brief, Nielsen's heuristics, UX laws, visual hierarchy, WCAG 2.1 AA, severity, evidence rules, and the report template.
- `references/artifact-paths.md`: where the `ux-audit` report is written.
- `references/humanizer.md`: the final pass on the audit report's prose before it is written or delivered; removes AI-writing patterns and keeps the template's structure.

## Next Step

A building branch isn't finished until the user has driven the prototype and stated the answer — which variant won, or whether the state model holds under real cases. An audit isn't finished until the user has read the findings and chosen which to act on.

- **If approved (answer captured):** fold the validated decision into the real code — lift the pure logic module into its real home, or rewrite the winning UI variant properly into the page — then move the throwaway shell onto the `prototype/<name>` branch and drop it from main, leaving a context pointer on the implementation issue. If the answer settled a contested domain term or forced an architectural call, hand off to `domain-modeling` to record the glossary change or ADR. For an accepted audit, make the quick wins directly; turn each strategic overhaul into work with `write-a-story`, or explore it first in the UI branch of this skill.
- **If not approved (question still open):** add the actions or variants the user asked for and let them drive again — prototypes evolve. For an audit the user disputes, check the disputed findings against the evidence and correct the brief if an assumed field was wrong, since severity follows from it. If the question itself turned out to be the wrong one, pause and reframe it with the user before building more.

---

_Adapted from the `prototype` skill in `mattpocock-skills`, MIT-licensed © 2026 Matt Pocock._
