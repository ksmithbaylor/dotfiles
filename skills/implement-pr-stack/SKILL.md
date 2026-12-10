---
name: implement-pr-stack
description: Take a multi-PR stack plan or a multi-step implementation request all the way to a GitHub stack of reviewed pull requests without asking the user anything. Runs /implement-pr for each PR in order, each in its own subagent and based on the one before, then links the PRs into a GitHub stack and DMs the user a summary of the whole stack in Slack. Use when the user runs /implement-pr-stack.
argument-hint: "<a stack plan, or a multi-step request: prose, a plan file, tickets> [base <branch>]"
---

# Implement a PR stack end to end

The argument describes several changes meant to land as a stack of PRs: a
stack plan, a plan file with numbered items, a list of tickets, or a
multi-step request. Each PR goes through the `implement-pr` skill, one at a
time, each in its own subagent. This skill plans the stack, hands each PR
off, links the finished PRs into a GitHub stack, and sends one summary.

Run without pausing for the user, as `implement-pr` does: no questions, no
checkpoints. Never merge anything.

## 1. Plan the stack

Read the request and everything it points to (plan files, tickets, the code
involved). Split it into an ordered list of PRs, bottom of the stack first.
Where the request already orders them, keep that order. Otherwise order them
so each PR builds only on the ones below it.

For each PR, write a brief that `implement-pr` can run from on its own:

- what this PR does, quoting or pointing to the plan item it comes from
- what is out of scope because a later PR in the stack does it
- what the PRs below it already did, if it builds on them

Leave out plan items that aren't code (meetings, decisions to settle with
people, work that only someone else's credentials can do). List them for the
final summary instead. If an item is partly code, do the code part and note
the rest.

The stack's trunk is the base the request names, or the repo's default
branch.

## 2. Implement each PR, in order

For each PR in turn, invoke the `implement-pr` skill with an argument made
of:

- the PR's brief
- `in a subagent`
- `base <branch>`: the trunk for the first PR, and the previous PR's branch
  for every later one
- `no DM`, since this skill sends one summary for the whole stack

Each invocation runs its own subagent, so every PR gets a fresh one. Wait for
it to report back before starting the next: a PR goes on top of the one below
only once that one is fully done, with green CI and the AI reviewer's
approval of its latest commit. Keep each report (PR number, URL, title,
branch, line counts, CI, verdicts, walkthrough path and notes) for the
summary.

If a PR finishes without meeting all its conditions (one of `implement-pr`'s
round caps was hit), still build the next PR on it, and carry the open points
into the summary. If a subagent fails outright and opens no PR, stop: the
PRs above it would have nothing to build on. Link what exists and report
where it stopped.

## 3. Link the stack on GitHub

From the repo's directory, link the PRs bottom to top with the `gh stack`
extension (install it with `gh extension install github/gh-stack` if `gh
stack` is missing):

```bash
gh stack link [--base <trunk>] <pr1> <pr2> ... <prN>
```

Pass `--base` only when the trunk isn't the repo's default branch. Take the
stack's link from the command's output. If it prints none, give the first
PR's URL as the stack link, since GitHub shows the stack on each of its PRs.

## 4. Slack summary

DM the user: find their user ID with `slack_read_user_profile` (no `user_id`
gives the current user), and send to that ID with `slack_send_message`.
Include:

- the stack's link, and one or two sentences on what the stack does
- a table with one row per PR, bottom first: the PR's title linked to it,
  `+additions`, `−deletions` and files changed, from
  `gh pr view <pr> --json additions,deletions,changedFiles`, and a last row
  with the totals
- each PR's state, in a column of the table or a line under it: CI, the AI
  reviewer's verdict on its latest commit, and the Codex review's outcome
- anything the user needs to know: choices made on ambiguities, pushback on
  the AI reviewer, open points from a PR that hit a round cap, plan items left
  out because they aren't code, and the human reviews the PRs wait on (e.g.
  CODEOWNERS)
- each PR's walkthrough HTML path

Finish by telling the user the same in the conversation, with the stack
link.

## Writing

The Slack summary goes through the `unslop` skill's rules: plain, specific,
short.
