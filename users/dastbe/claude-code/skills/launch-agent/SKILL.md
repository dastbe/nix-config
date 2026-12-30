---
name: launch-agent
description: Start an agent persona (implementer, reviewer, an SME) as its own claude session in a Rex tab or pane, with a brief, and get its report back. Use when the user wants to watch or talk to an agent, or it must outlive this session. Otherwise use a subagent.
---

# Launch an agent in Rex

1. **Check for Rex.** `REX_BLOCK` is set in a Rex terminal. If it isn't, ask the
   user where to start the agent.
2. **Write the brief** to a file outside the repo. Assume the reader has seen
   none of this conversation. Include the goal, the workspace path, the revision
   and documents that matter, what's out of scope, what to hand back, and your
   session's name so it can report with SendMessage.
3. **Launch it.** Use a tab by default:

   ```sh
   rex window new <label> -c <workspace> --focus=false --json -- \
     claude --agent <persona> --name <label> "Read <brief-file> and follow it."
   ```

   For a pane beside yours, use
   `rex split -b "$REX_BLOCK" --label <label> -c <workspace> --focus=false --json -- claude ...`.
   For unrelated work, start a new session with `rex new`. Leave out `--agent`
   if no persona fits.
4. **Check that it started** with `rex capture -b <block-id> --trim`, using the
   block ID from the output. It may be waiting for the user to trust the folder
   or approve a tool. If so, tell them which tab.
5. **Tell the user** the tab's name and what the agent is doing. Carry on with
   other work until it reports.

With `--agent`, the skills in a persona's `skills:` list aren't loaded, so the
persona loads them itself.
