# Forms and Actions (React 19)

## `<form action>`

Pass a function to `action` and give inputs a `name`. React passes the form's `FormData` to the function, runs it in a transition, resets uncontrolled fields when it succeeds, and sends thrown errors to the nearest Error Boundary. A function action always submits as POST. Use `formAction` on a button for a second action in the same form. Source: https://react.dev/reference/react-dom/components/form

## `useActionState`

```js
const [state, submitAction, isPending] = useActionState(
  async (previousState, formData) => {
    const result = await saveName(formData.get('name'));
    if (result.error) return { error: result.error }; // expected errors are returned, not thrown
    return { error: null };
  },
  { error: null },
);

return (
  <form action={submitAction}>
    <input name="name" />
    <button disabled={isPending}>Save</button>
    {state.error && <p role="alert">{state.error}</p>}
  </form>
);
```

- The action receives `(previousState, payload)`; form data is the second argument.
- Call the returned action from a form `action`, a button `formAction`, or inside `startTransition`. Never during render.
- Return expected errors as state. A thrown error cancels the queued actions and goes to the Error Boundary.
- `useFormState` from `react-dom` is the old name; replace it.

Source: https://react.dev/reference/react/useActionState

## `useFormStatus`

Import it from `react-dom` and call it in a component rendered inside the `<form>`, such as a submit button. Called in the component that renders the form, `pending` is always false. Source: https://react.dev/reference/react-dom/hooks/useFormStatus

## `useOptimistic`

```js
const [optimisticComments, addOptimistic] = useOptimistic(
  comments,
  (current, text) => [...current, { id: `temp-${text}`, text, pending: true }],
);

async function addComment(formData) {
  const text = formData.get('text');
  addOptimistic(text);
  await postComment(text); // when it fails, the optimistic item disappears with the transition
}
```

- Call the setter only inside an Action or a transition.
- Prefer an update function, as above, over setting an absolute value.
- When the Action ends, the optimistic value converges to the real value; on failure it falls back to whatever the real value is, so show the error separately.

Source: https://react.dev/reference/react/useOptimistic

## Controlled inputs

- A `value` needs an `onChange` (or `readOnly`).
- Never switch between controlled and uncontrolled: initialize with `value={text ?? ''}`, not `undefined`.
- Update state synchronously from the unmodified `e.target.value`; async or transformed updates make the caret jump.
- Checkboxes use `checked` and `e.target.checked`.
- A button that should not submit needs `type="button"`.

Source: https://react.dev/reference/react-dom/components/input

## Labels and IDs

Associate every input with a `<label>`, by nesting or with `htmlFor`. Generate IDs for `htmlFor` and `aria-describedby` with `useId()`, never hard-coded strings in reusable components. Sources: https://react.dev/reference/react-dom/components/input, https://react.dev/reference/react/useId

## Form libraries

When the project already uses React Hook Form, TanStack Form, or Formik, follow it. These are community libraries; react.dev does not cover them.
