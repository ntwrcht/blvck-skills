# Design Framework

The principal product designer's toolkit, shared by the UI branch (design against it, then audit the variants) and the audit branch (audit an existing screen). It has five parts: the brief, the principles, the severity scale, the evidence rules, and the report template.

## 1. The brief

Every design decision and every finding is judged against four facts. Collect them before drafting a variant or reading a screen.

| Field | Example |
|---|---|
| Product type | B2B SaaS dashboard, e-commerce mobile app, portfolio website |
| Target audience | Non-technical small business owners, Gen Z shoppers |
| Primary user goal | Complete checkout in under 60 seconds; find and export monthly analytics |
| Platform | iOS mobile, responsive web, desktop |

- Ask for all four in one message when the user is around. Pre-fill what the code, README, or screenshot already shows and ask the user to confirm or correct it.
- When the user is not around, infer each field from the evidence and mark it `(assumed)`. Findings that depend on an assumed field say so.
- The primary user goal drives severity. A problem on the path to that goal outranks the same problem anywhere else.

## 2. The principles

Every finding cites one specific rule from this list, by name: "H5 Error prevention", "Hick's Law", "WCAG 2.5.8 Target Size (Minimum)", "Typography: 16px body on mobile". Cite the most specific rule that explains the problem; add a second only when it changes the fix.

### Nielsen's 10 usability heuristics

| # | Heuristic | Check |
|---|---|---|
| H1 | Visibility of system status | Does every action show feedback (loading, saved, failed) within about a second? |
| H2 | Match between system and the real world | Are labels in the audience's words, not the database's? |
| H3 | User control and freedom | Can the user undo, cancel, or go back without losing work? |
| H4 | Consistency and standards | Do the same things look and behave the same across screens and match platform conventions? |
| H5 | Error prevention | Are destructive or irreversible actions guarded, and are invalid inputs blocked before submit? |
| H6 | Recognition rather than recall | Are options, recent values, and context visible, not remembered? |
| H7 | Flexibility and efficiency of use | Do expert users have shortcuts, defaults, or bulk actions? |
| H8 | Aesthetic and minimalist design | Does every element on screen support the primary goal? |
| H9 | Help users recognize, diagnose, and recover from errors | Do error messages say what went wrong and how to fix it, in plain words, next to the field? |
| H10 | Help and documentation | Is help available at the point of confusion, not only in a separate manual? |

### Cognitive and behavioral laws

| Law | Check |
|---|---|
| Fitts's Law | Is the primary action large, close to where the pointer or thumb already is, and far from destructive actions? On mobile, is it in the thumb zone (bottom third)? |
| Hick's Law | How many choices compete at each decision point? More than about 5 equal-weight options needs grouping, a default, or progressive disclosure. |
| Miller's Law | Is information chunked (phone numbers, card numbers, long forms split into steps or groups)? |
| Jakob's Law | Does the screen follow the conventions of its product type (cart icon top right, logo links home, settings under the avatar)? Name the convention being broken. |
| Gestalt proximity | Are related items closer to each other than to unrelated items? Labels sit nearer their own field than the next one. |
| Gestalt similarity | Do items that behave the same look the same, and items that behave differently look different? |

### Visual hierarchy and UI fundamentals

| Area | Check |
|---|---|
| Typography | A clear type scale (3 to 5 sizes), body text at least 16px on mobile, line height 1.4 to 1.6 for body, line length 45 to 75 characters. |
| Color and contrast | One accent color carries the primary action; color use is consistent with meaning. |
| Whitespace | Spacing follows a scale (4px or 8px steps); groups are separated by more space than items inside a group. |
| Focal point | The eye lands on the primary action or the key number first. Squint at it: what stands out? |
| Clutter | Count the elements that do not serve the primary goal. Each one costs attention. |

### Accessibility (WCAG 2.1 AA)

| Criterion | Requirement |
|---|---|
| 1.4.3 Contrast (Minimum) | 4.5:1 for body text; 3:1 for large text (24px regular, or 18.66px bold, and up). |
| 1.4.11 Non-text Contrast | 3:1 for input borders, focus rings, and icons that carry meaning. |
| 1.4.1 Use of Color | Color is never the only signal; errors, status, and links also use text, an icon, or an underline. |
| 1.4.4 Resize Text, 1.4.10 Reflow | Content works at 200% zoom and at 320px width without horizontal scrolling. |
| 1.3.1 Info and Relationships, 3.3.2 Labels or Instructions | Every input has a visible label; a placeholder is not a label. |
| 3.3.1 Error Identification | Errors are described in text and tied to their field. |
| 2.1.1 Keyboard, 2.4.7 Focus Visible | Everything works by keyboard and the focused element is visible. |
| 2.5.5 Target Size, 2.5.8 Target Size (Minimum) | The bar is 44x44px (WCAG 2.5.5, Apple HIG). WCAG 2.5.5 is AAA in 2.1; the AA floor in WCAG 2.2 (2.5.8) is 24x24px. Below 24px is Critical; 24px to 43px is Major on touch platforms and Minor on desktop. |

When a hex value is available, compute the contrast ratio and quote it (`#9a9a9a on #ffffff is 2.8:1`). A known passing gray on white is `#767676` (4.54:1).

## 3. Severity

| Severity | Meaning |
|---|---|
| Critical | Blocks or derails the primary user goal, causes data loss or a wrong irreversible action, or fails a WCAG 2.1 AA criterion on the primary path. |
| Major | Slows, confuses, or misleads the user on the primary path, or fails AA off the primary path. The user can recover. |
| Minor | Polish, consistency, or friction off the primary path. |

## 4. Evidence rules

- Name the element and where it is ("Checkout, step 2, Continue button"), never "the buttons".
- State what is there, with the measured value when you have one: a contrast ratio, a pixel size, a count of options.
- Mark how you know: measured (from code or computed), estimated (from a screenshot), or assumed. A screenshot cannot show keyboard behavior, focus order, screen reader output, or hover states; list those under "Not checked" instead of guessing.
- The fix is concrete enough to implement without another meeting: a value, a position, a copy change, or a named pattern. "Improve contrast" is not a fix; "change the helper text from `#9a9a9a` to `#767676` (4.54:1)" is.
- Report what you find. A section with no findings says so. Do not invent findings to fill a severity tier.

## 5. Report template

Use this structure for an audit report. In the UI branch, add a `Variant` column as the first column of each findings table and close with a recommendation.

```markdown
# UX audit: <screen or flow>

Product type: ... · Audience: ... · Primary goal: ... · Platform: ...
Evidence: <screenshot / wireframe / URL / code paths>

## Executive summary

<Exactly 3 sentences. 1: the strongest thing about the interface. 2: the biggest bottleneck. 3: what that bottleneck costs the primary goal. Every other problem goes in the tables, even a Critical one.>

## Prioritized findings

### Critical

| UI element / location | Observation | Violated rule / theory | Actionable fix |
|---|---|---|---|

### Major

(same columns)

### Minor

(same columns)

## Quick wins vs. strategic overhauls

Quick wins (copy, spacing, color, size; hours of work):
- ...

Strategic overhauls (navigation, flow, information architecture; needs design work):
- ...

## Not checked

- <what this evidence could not show, and how to check it>
```
