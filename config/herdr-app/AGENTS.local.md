# Local setup notes

- Active layout is `my-main`, a clone of `main`. Its only change: the
  `changes` block uses the `my-changes` mod instead of `changes`.
- `mods/my-changes` is the shipped Changes panel plus review notes: click
  or drag over diff lines, write a note, "Send N notes" runs `hc send` to
  the space's agent. See `mods/my-changes/RECIPE.md`.
- Because it's a clone, Herdr updates to Changes don't reach it; re-clone
  and re-apply the recipe if the shipped panel gains something wanted.
