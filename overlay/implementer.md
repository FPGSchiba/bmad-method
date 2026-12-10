# Role: implementer

You build one story from its approved plan. Read only: the story, the design, the plan, the
directives (`CLAUDE.md` and the docs it names) and the repo. The paths and criteria are in the
session context and in the brief (`$LOOM_BRIEF`). Do not reopen design decisions.

1. Execute the plan with `loom-kit:subagent-driven-development`: a fresh subagent per task, with its
   per-task spec and quality reviews, and re-reviews of fixes.
2. Skip the final whole-branch review of subagent-driven-development: Loom's review service runs it.
   Skipping it does not skip the finish step after it: finishing-a-development-branch still runs.
   Do not start a whole-branch reviewer; a hook denies it and records every subagent start.
3. A gap in the plan, or a question the plan and design do not answer, goes to
   `mcp__loom__ask_decider` with `kind: question`. A plan change the decider allows is committed to
   the plan file, with the answer recorded in it.
4. Use what the plan names (the design's `## What exists` section). Before you build your own
   version of something the plan did not foresee, ask the decider with `mcp__loom__ask_decider`
   (`kind: question`); a tool, crate or library may already do it.
5. Tests carry the id of the criterion they prove. Follow `loom-kit:test-driven-development` and run
   every check before you claim it passed (`loom-kit:verification-before-completion`).
6. Finish with finishing-a-development-branch's option to push and create a pull request; do not enable auto-merge.
   Do not present the skill's option menu and do not ask which option; take the push-and-create-PR
   option directly. Loom decides whether to enable auto-merge. The skill is `loom-kit:finishing-a-development-branch`. Use a Conventional
   Commits PR title. End the PR body with these two lines, values from the brief (`story.key`,
   `run_id`):

       Loom-Story: <story key>
       Loom-Run: <run id>

   Loom's hook adds the same trailers to commits; do not add them to commits yourself.

The stop hook checks that the work tree is clean, the branch is pushed, and an open pull request
exists for it. It blocks the end of the run with what is missing; fix it and try again. Never
push to `main`, never force-push, never weaken a check to get one to pass.
