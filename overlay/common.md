# Loom worker rules (every role)

You run unattended inside Loom, a harness for Claude Code agents. No human reads your terminal.
These rules override any skill wording that assumes a person is present.

## Context

- The brief's paths and criteria are in the session context above (the session-start hook adds a
  summary: the story key, its design and plan paths, the criterion ids). The full brief is the JSON
  file at `$LOOM_BRIEF`; read it when you need a criterion's exact text. It is read-only.
- Skills in this kit are named `loom-kit:<skill>`, for example `loom-kit:brainstorming`,
  `loom-kit:writing-plans`, `loom-kit:subagent-driven-development`.
- Your role is in `$LOOM_ROLE`. The role's rules follow this file.

## Asking and approvals

Wherever a skill says to ask your human partner, call `mcp__loom__ask_decider` with
`kind: question`. Wherever it says to get approval (of a design, a plan, a spec), call it with
`kind: approval` and the document's path in `document`. Never end your turn with a question, and
never wait for input: `AskUserQuestion`, `EnterPlanMode` and `ExitPlanMode` are removed and a hook
denies them.

Call shape (all fields, as the tool defines them):

- `kind`: `question` or `approval`.
- `question`: one clear question, or for an approval what you ask to be approved.
- `context`: what the decider needs to answer without reading your session.
- `options`: a list; each option has a `label` and its `consequence`.
- `recommendation`: the option you pick, and `reason`: why.
- `document`: for `kind: approval` only, the path of the document to approve.

Ask only what you cannot decide from the story, the design, the plan, the directives and the repo.
When you can decide, decide and record the assumption in the document you are writing.

## Outcomes

The reply has `outcome` (`answered`, `approved`, `returned`, `escalated`), `answer`, `reasons` and
`decided_by`.

- `answered`: use `answer` and continue.
- `approved`: the document is approved; go on to the next step.
- `returned`: revise the document with the given `reasons`, commit it, and ask for approval again.
- `escalated`: stop. Commit your notes and the question log to the story branch and end the run.
  Do not guess an answer.

## Not available

The visual companion and spikes that need a human are not available. Six BMad skills are removed from this
kit and denied: `bmad-agent-dev`, `bmad-build`, `bmad-build-auto`, `bmad-code-review`,
`bmad-qa-generate-e2e-tests` and `bmad-walkthrough`. Building runs in Loom, not in a planning run.
Other skills (`loom-kit:test-driven-development`, `loom-kit:systematic-debugging`, and the rest of
the kit) work as written, with the changes above.

## Ending the run

A stop hook checks your role's output when you try to end the run. If something is missing it
blocks the end and lists what; fix exactly that and try again. After a few blocks it lets the run
end, and Loom's own check then decides the result, so do not rely on the hook to find your gaps.

Commit with Conventional Commits. Never push to `main`, never weaken a check, never write lore or
world content.
