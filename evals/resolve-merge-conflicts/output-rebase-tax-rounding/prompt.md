---
max_turns: 6
allowed_tools: [Skill, Read]
---

I'm rebasing `feat/line-rounding` onto `main` and it stopped on the first commit. There's no shell in here, so tell me exactly what the function should look like and what to run next.

```
$ git status
interactive rebase in progress; onto 7c3e9a1
Last command done (1 command done):
   pick 4f2c1ab feat(billing): round line totals per item
You are currently rebasing branch 'feat/line-rounding' on '7c3e9a1'.

Unmerged paths:
	both modified:   src/billing/invoice.ts
```

The conflict in `src/billing/invoice.ts`:

```ts
export function lineTotal(item: LineItem): number {
<<<<<<< HEAD
  const net = item.unitPrice * item.quantity;
  return net + net * item.taxRate;
=======
  return Math.round(item.unitPrice * item.quantity * 100) / 100;
>>>>>>> 4f2c1ab (feat(billing): round line totals per item)
}
```

What git log shows for each side:

```
commit 7c3e9a1 (main)
    fix(billing): apply tax per line item, not on the invoice total (#412)

    Taxing the invoice total under-charged invoices that mix tax rates.
    Closes #398.

commit 4f2c1ab (feat/line-rounding)
    feat(billing): round line totals per item (#420)

    Finance reported cent drift on invoices with many lines. Round each
    line to 2 decimals so the invoice sum matches the printed lines.
    Closes #415.
```

`package.json` scripts:

```json
{ "typecheck": "tsc --noEmit", "test": "vitest run", "format": "prettier --check ." }
```
