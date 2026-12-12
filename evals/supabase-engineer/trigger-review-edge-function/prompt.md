---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Review this Supabase Edge Function before we ship wallet withdrawals.

`supabase/config.toml`:

```toml
[functions.withdraw]
verify_jwt = false
```

`supabase/functions/withdraw/index.ts`:

```ts
import { createClient } from 'npm:@supabase/supabase-js@2'

Deno.serve(async (req) => {
  const { user_id, amount } = await req.json()
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  )
  const { data: wallet } = await supabase.from('wallets').select('*').eq('user_id', user_id).single()
  await supabase.from('wallets').update({ balance: wallet.balance - amount }).eq('user_id', user_id)
  return new Response(JSON.stringify({ ok: true }))
})
```
