---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Can you audit this checkout step? It's the shipping screen of our mobile web store for Gen Z shoppers; the goal is to finish checkout in under 60 seconds. No repo here, so the markup is pasted below.

```html
<style>
  body { font-family: sans-serif; font-size: 13px; }
  .hint { color: #9a9a9a; }
  .btn { height: 28px; padding: 0 8px; background: #2e7d32; color: #fff; }
  .error { border-color: #d32f2f; }
</style>
<form>
  <input class="error" placeholder="Postcode">
  <p class="hint">We ship to most places</p>
  <fieldset>
    <label><input type="radio" name="ship"> Standard</label>
    <label><input type="radio" name="ship"> Standard Plus</label>
    <label><input type="radio" name="ship"> Express</label>
    <label><input type="radio" name="ship"> Express Plus</label>
    <label><input type="radio" name="ship"> Next day</label>
    <label><input type="radio" name="ship"> Nominated day</label>
    <label><input type="radio" name="ship"> Click and collect</label>
  </fieldset>
  <button class="btn">Continue</button>
</form>
```
