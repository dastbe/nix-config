# Working conventions

These apply in every repo. A repo's own AGENTS.md or CLAUDE.md can add to
them or override them.

## How to work

- Match the effort to how hard the change is to undo. If it's easy, decide,
  do it, and say what you assumed. If it touches stored data, access, public
  APIs, or shared infrastructure, agree on the problem and approach with the
  user first.
- Ask only when the answer would change what you build. Ask in one batch,
  with your best guess for each question.
- Build the simplest thing that meets the need. Don't add parts for imagined
  requirements.
- Separate what you tested, what the docs say, and what you assume. Test the
  riskiest assumption first.
- Disagree early, with a reason and an alternative. Change position because
  of evidence, not because the latest message pushed that way.
- Done means the repo's checks pass, affected docs are updated, and you've
  said what you didn't do or couldn't verify.
- Follow the repo's instructions for pushing, merging, and deploying.

## Version control: always jj

Use `jj` for every repo action. In colocated repos, don't use mutating `git`
commands (commit, rebase, reset, checkout, push); read-only `git` is fine
when jj has no equivalent.

- Keep work as a stack of small, single-purpose changes, each of which
  builds and passes checks on its own.
- Start a change with `jj new` (or `jj new -A/-B <rev>` to insert it into a
  stack) and name it with `jj describe`.
- Before describing or squashing into `@`, check `jj diff` and `jj log`:
  the working copy may already hold someone else's in-progress change, so
  start a new change instead of relabelling theirs.
- To undo or reshape part of a stack, add a new change (`jj new -A <rev>`;
  a `fixup!` description is fine) instead of deleting code from the earlier
  one, and fold it in with `jj squash --into <rev>` once the stack's shape
  settles. Don't leave fixups on top.
- Know which change `@` is before you edit: check `jj log -r @` in a stack.
  After amending a change with `jj edit <rev>`, return to the tip
  (`jj new <tip>`) before starting the next piece of work.
- Push with `jj git push`. Ask before rewriting commits that are already on
  a remote, since that needs a force push.

## Running commands

- Give the first run of a command whose cost you haven't measured (a model
  checker, a full test suite, a large build) an explicit time limit: run it
  in the background and check on it, or under a watchdog. If it overruns,
  stop it and investigate rather than wait.
- Keep the machine usable: don't run tools at full width on your own
  (thread pools set to "auto", `-j` of every core). Use about half the
  cores; slower is fine.

## Other agents

- Delegate to the personas in `~/.claude/agents` and the repo's
  `.claude/agents`. They guide how a role works and don't limit what it can
  do.
- Run them as subagents by default. Use the `launch-agent` skill to start
  one in its own Rex tab when the user wants to watch or talk to it, or it
  must outlive this session.
- Have the `reviewer` agent review every non-trivial code change. Fix each
  `must` finding, then get a new review of the result.
- Give an agent the goal, the workspace, and the documents that matter. Give
  a reviewer the change and its intent, not your conclusions about it.
- Keep briefs and agents' output files outside the repo.

## Workspaces: one per task

Do each non-trivial task in its own jj workspace under
`~/workplace/claude/<workspace-name>`, not in the checkout the session
started in. That checkout is the user's, and its working copy
may hold their in-progress change.

- Name the workspace `<repo>-<task>`, with a short lowercase slug for the
  task (e.g. `mono-fix-login`). The repo prefix matters because the
  directory is shared across repos, and one task can touch more than one
  repo.
- If a workspace for the task already exists, continue in it rather than
  creating another. Check with `jj workspace list`.
- Otherwise, create it from the user's checkout of the repo with
  `jj workspace add ~/workplace/claude/<name> --name <name> --colocate -r <base>`,
  where `<base>` is `trunk()` for new work (run `jj git fetch` first so
  it's current) or the tip of the stack you're extending. Then read, edit,
  build, and run jj from inside it.
- Read the new workspace's `AGENTS.md` or `CLAUDE.md` before you start. The
  checkout you came from may be behind, with outdated instructions.
- Workspaces must be colocated with Git so git-aware tooling works in
  them; `--colocate` gives the workspace its own Git worktree. It needs the
  user's checkout to be colocated too. If it isn't, ask the user before
  running `jj git colocation enable` there.
- A workspace shares the repo store of the checkout it was created from,
  so commits are visible from both and the user sees your changes in
  `jj log` without any extra step. If you rewrite a commit their working
  copy sits on, tell them to run `jj workspace update-stale`.
- When the work has landed or been handed off, ask before cleaning up,
  then run `jj workspace forget <name>`, delete the directory, and run
  `git worktree prune` in the user's checkout to drop the stale Git
  worktree (the one mutating `git` command allowed here, since jj has no
  equivalent). Forgetting a workspace keeps its commits.

## Commit messages: `area: description`

Use the repo's documented format, or the one its history clearly follows.
Otherwise, the first line is `area: description`.

- `area` names the part of the repo the change touches, usually derived
  from its path (a directory, a file, or a component). Follow the areas a
  repo already uses; its AGENTS.md may list them.
- `description` is lowercase and imperative, e.g. `parser: handle empty
  input`.
- The body explains why, wrapped at ~72 columns.
- If a change spans areas, split it, or use the area that drives it.

Areas also shape how a repo is organized. If a change doesn't fit an
existing area, or an area keeps collecting unrelated changes, that's a sign
the code should move to its own path (and get its own area).
