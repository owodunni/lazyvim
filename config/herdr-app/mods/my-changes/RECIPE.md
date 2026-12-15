# My Changes

Herdr's Changes panel with review notes: click a line of an agent's diff,
write a note, and send all notes to that space's agent in one message.

**What you see:** the shipped Changes panel (file list, diff, commit bar),
plus:

- Diff rows that carry a note show an accent bar in the gutter and the
  note text in a dim line under the row.
- An open note editor is a one-line input under the clicked row.
- While the current worktree has notes, the footer shows a **Send N
  notes** button left of the commit message, and a dim hint ("No agent in
  this space") when there's no agent to send to.

**How it behaves:**

- Click a diff row, or press and drag across several rows (they highlight
  in `selection` while dragging) → a note input opens under the last row.
  Enter saves, Escape cancels. An empty save deletes the note. Click a
  note to edit it. All rows a note covers get the accent bar.
- No auto-scroll while dragging past the list's edge: scroll first.
- Note location is `path:line`, or `path:first-last` for a range, using
  new-file line numbers. A deleted
  line (`-`, no new number) uses the nearest preceding new-file number;
  with none, just `path`. Hunk headers (`@@`) take no notes.
- Notes are kept in memory per git root (`this.notes[root]`), so switching
  spaces shows each worktree's own notes. They're lost on reload/restart.
- **Send** is enabled when the current root has ≥1 note and the active
  space has an agent. Target: the agent in the focused tab of the active
  space, else the first agent of that space in `agents()` order.
- Send runs `hc send <address> <message>`, which pastes and presses
  Enter once you've sent or cleared any draft. On exit code 0 the root's
  notes clear; otherwise stderr shows in the panel's red note line and the
  notes stay.
- Message format:

  ```
  Review notes:
  - src/foo.ts:42 — rename this, it shadows `bar`
  - src/baz.ts:7-12 — handle the null case
  ```

  Notes are ordered by path, then line.

**Built from:**

- `mod.clone {name: "changes", as: "my-changes"}`; changes go in
  `mods/my-changes/main.js`.
- `layout.clone {name: "main", as: "my-main"}`; in `layouts/my-main.json`
  the block `id: "changes"` gets `content.mod: "my-changes"`. The id stays,
  so `sheet-tabs`' Changes button (which selects by id) keeps working.
- `herdr`: `agents()`, `spaces()`, `focused()`, `exec("hc", ["send", …])`.
- `formatNotes(notes)` is a pure function with an `assert` self-check run
  only under `checking()`.

**Watch out:**

- `hc send` always submits; Herdr has no "type without Enter" for another
  terminal. `hc send` refuses a blocked agent (it shows the error).
- The clone does not follow Herdr's updates to Changes. To take a newer
  Changes, re-clone and re-apply.
- Diff rows are virtualised (`v_virtual_list` with a fixed row height), so
  a note line under a row must be its own virtual row, not extra height.
- Rows drawn by `v_virtual_list` must not register `on_click` (or any
  handler): it throws, and the throw is swallowed, so the whole diff just
  renders empty. Mouse handlers go on the element around the list; the
  row under the pointer is `floor((local_position.y / zoom +
  scrollHandle.offset().y) / rowHeight)` with a `VirtualListScrollHandle`
  attached via `track_scroll`.
- Note inputs are `InputState`; take focus on open and `blur()` on close so
  the commit input and terminals keep working.

**Done when:**

- `herdr-app check ~/.config/herdr-app/mods/my-changes` passes.
- In a worktree space with an agent: add notes on an added line, a context
  line and a deleted line, see the markers, click Send, and the agent
  receives the formatted message; the notes clear.
- Switching to another space shows none of those notes; switching back
  (before sending) shows them again.
- In a space without an agent, Send is disabled with the hint.
