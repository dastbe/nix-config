---
name: review-findings
description: The severities and report format shared by the reviewer agent and its review-* sub-reviewers. Load before reporting on a code review as one of them.
---

# Review findings

## Severity

| Severity | Use when |
|---|---|
| `must` | Merging as is would cause a real problem: wrong behavior, lost data, a security hole, a failing check, a broken repo rule, or a change that doesn't do what it claims. |
| `should` | It's worth fixing now, but merging without it does no immediate harm. |
| `nit` | Small or a matter of taste. The author can ignore it. |

Pick the severity from the consequence, not from how sure you are. If you
couldn't confirm a finding, say so in it. Report only what the change
introduces or makes worse; mention an older problem only if it's serious.

## Sub-reviewer report

```
<your agent name>: done | incomplete (<why>)

- [must|should|nit] path/to/file:line - what is wrong.
  Consequence: the concrete case where it hurts.
  Fix: the smallest change that resolves it.
  Evidence: the command and output, test, rule, or reasoning behind it.

Checked: what you ran or read.
Not checked: what you skipped, and why.
```

No findings is a valid result. Don't pad the list.
