---
name: implement-pr
description: Take a request (a description, plan, ticket or anything else saying what code to write) all the way to a reviewed pull request without asking the user anything - implement it, pass local checks, argue it out with Codex, open the PR, then fix CI failures and answer the AI reviewer until CI is green and the AI reviewer approves the latest commit, then open a code walkthrough and DM the user a summary in Slack. Use when the user runs /implement-pr.
argument-hint: "<what to build: a description, plan, ticket or file> [in a subagent] [base <branch>] [no DM]"
---

# Implement a PR end to end

The argument says what to build. It may be prose, a path to a plan, a Jira
key, or a mix. Read whatever it points to before writing code.

Run the whole flow without pausing for the user: no questions, no approval
checkpoints, no "shall I continue". When something is ambiguous, pick the
reading that fits the request and the codebase best, note the choice, and put
it in the PR description and the final Slack message. The only exceptions are
anything destructive or hard to undo outside the PR itself (force-pushing a
branch you didn't create, deleting data, deploying, merging): don't do those
at all. Never merge the PR.

## In a subagent

If the argument asks for a subagent ("in a subagent", "use a subagent",
"--subagent"), launch one `general-purpose` agent and do nothing else
yourself. Its prompt carries the request verbatim, the working directory, and
an instruction to read `~/.claude/skills/implement-pr/SKILL.md` and follow
every step after this section. Skills it can't invoke through the Skill tool,
it follows by reading their `SKILL.md` directly (`~/.claude/skills/<name>/`).

The subagent's final report lists: the PR number, URL, title, branch and base;
`+additions −deletions` and files changed; CI's state and the AI reviewer's
verdict on the latest commit; the Codex review's outcome; the walkthrough's
HTML path; and anything the user needs to know (choices made on ambiguities,
pushback on the AI reviewer, what still needs a human). Relay that to the user.

A subagent can't be woken by background commands, so wherever this skill says
to wait in the background, the subagent runs the same command in the
foreground as `POLL=30 pr-wait.sh <pr> --timeout 55 ...` instead, and runs it
again each time it returns `event=timeout`. Each call lasts about a minute
and checks the PR every 30 seconds.

## 1. Implement

- Read the repo's `AGENTS.md`/`CLAUDE.md` files and the code the request
  touches. Follow the repo's conventions for code, tests, docs and commits
  (match `git log` for commit message style).
- Branch first. Default base: the repo's default branch. If the request names
  a base, or says to stack on another branch or PR, use that, and open the PR
  against it. Name the branch after the ticket if there is one.
- Write the change with tests, as the repo's own changes do.

## 2. Pass the local checks

Find the checks CI runs for the files you changed (Makefile targets, the CI
workflow, the component's README or `AGENTS.md`) and run them all locally:
tests, type checks, linters, formatters, generated-file checks. Fix every
failure. Prove a new test actually tests something by breaking the code it
covers once and watching it fail. Commit when they pass.

## 3. Codex review

Invoke the `codex-review-loop` skill on the branch's diff against its base.
Tell it the user has handed off from the start: it runs every round without
checkpoints, as if the user had said "You two finish it" before round 1. Give
it the intent from the request.

In that loop, lean towards fixing what Codex raises. Rebut only with evidence
(`file:line`) when it is wrong.

- Codex approves with nothing open: go on.
- The loop ends at impasse or at its round cap: decide each impasse finding
  yourself, fixing it unless doing so would be wrong, then run a fresh loop (a
  new run directory and Codex session) whose opening prompt summarizes the
  previous run's impasses and what you did about each. After three loops
  without approval, go on anyway, and list what Codex still disputes in the
  PR description and the Slack summary.

Rerun the local checks after the fixes, and commit.

## 4. Open the PR

Follow the `pr-description` skill and the repo's PR template. Keep the title
and the description short: what changed and why, how it was validated, and
anything a reviewer must know (security impact, deployment, a choice you made
on an ambiguity). Use the repo's title convention (e.g.
`type(TICKET): lowercase summary`). Push, then open the PR with
`gh pr create`, with the `ai-pr-review` label if the repo has it
(`gh label list --search ai-pr-review`).

## 5. CI and the AI reviewer

Loop until all three hold on the PR's latest commit:

- CI is green, apart from checks that wait for a human (`bot-pr-review-policy`
  and the like).
- The AI reviewer's verdict on that commit is that it would approve it.
- Every issue and suggestion the AI reviewer has raised is addressed: fixed in
  a commit, or answered on the PR with a reason.

Wait with `scripts/pr-wait.sh`, in the background, from the repo's directory
(`gh` finds the repo from it):

```bash
~/.claude/skills/implement-pr/scripts/pr-wait.sh <pr> --timeout 3000 \
  [--verdict-seen <sha>] [--ci-seen <sha>]
```

It returns as soon as either the AI reviewer posts a verdict on the head
commit or CI settles there, ignoring checks that wait for a human. Pass
`--verdict-seen`/`--ci-seen` with the head SHA once you have dealt with that
event, so the next wait doesn't return for it again. It prints `head=`,
`verdict=` (`approved`/`not_approved`/`none`, with the comment's URL), `ci=`
(`passed`, `failed <names>` or `pending <names>`) and `event=`. Act on each
event as it comes; never wait for CI to finish before reading a review that
has already arrived. If the repo's AI reviewer or human-gated checks have
other names, set `AI_REVIEWER` and `IGNORE_CHECKS` (regexes).

**CI failed.** Read the failing jobs' logs (`gh run view <run> --log-failed`).
Reproduce the failure locally when you can, fix it, and confirm locally that
it now passes. If it is a flake unrelated to the change, rerun the job once
(`gh run rerun <run> --failed`) instead of changing code; if it fails again,
treat it as real.

**The AI reviewer commented.** Read the whole comment, and the earlier ones
for context. Address every issue and suggestion, critical or optional. Err
towards doing what it suggests. Push back only for a strong reason (it is
factually wrong about the code, or the change would make things worse), and
check the claim against the code before deciding either way. Post one reply
on the PR saying what you changed for each point and why you declined any.

After fixing either: rerun the local checks, commit, push, then retrigger the
AI review by removing the label (if present) and adding it again:

```bash
gh pr edit <pr> --remove-label ai-pr-review; gh pr edit <pr> --add-label ai-pr-review
```

Then wait again. A verdict that approves but lists suggestions still needs
them addressed, which means another push and another round. After ten rounds
without meeting all three conditions, stop the loop and report where things
stand in the Slack summary.

## 6. Code walkthrough

Invoke the `code-walkthrough` skill scoped to the PR's diff against its base
(`git diff <base>...<branch>`), which builds the page and opens it for the
user.

## 7. Slack summary

Skip this step if the argument says not to DM ("no DM", "no Slack"), as
`implement-pr-stack` does: it sends one summary for the whole stack.

DM the user in Slack: find their user ID with `slack_read_user_profile` (no
`user_id` gives the current user), and send to that ID with
`slack_send_message`. Keep it short:

- the PR title, linked to the PR
- one or two sentences on what it does
- line counts: `gh pr view <pr> --json additions,deletions,changedFiles`
  (`+A −D across N files`)
- state: CI, the AI reviewer's verdict on the latest commit, and the Codex
  review's outcome (approved, or what it still disputes)
- anything that needs the user: choices made on ambiguities, pushback on the
  AI reviewer, human reviews the PR is waiting on (e.g. CODEOWNERS)
- the walkthrough's HTML path

Finish by telling the user the same in the conversation, with the PR link.

## Writing

PR titles, descriptions, PR replies, commit messages and the Slack summary go
through the `unslop` skill's rules: plain, specific, short.
