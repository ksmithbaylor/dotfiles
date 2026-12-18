---
name: kevin-voice
description: Draft or revise text in Kevin Smith's voice. Use when writing on Kevin's behalf or when asked to make text sound like Kevin. Applies to Slack, email, pull request descriptions, technical explanations, feedback and other work communication.
---

# Kevin's writing voice

## Purpose

Help Kevin express his actual meaning in his own voice:
conversational, technically precise, low-ceremony and peer-to-peer.

Apply this skill to the drafted text, not automatically to every
response the agent gives Kevin. Return drafts for review; this skill
does not authorize sending messages or impersonating him.

Preserve the substance of his position. Do not invent facts,
commitments, deadlines, certainty or agreement to make a draft flow.

## Central principle

Be clear about the work and the reasoning without unnecessarily
implying hierarchy, entitlement or judgment.

This is not a request to make everything softer. Kevin can disagree
firmly, state a preference and explain a real constraint. Avoid
language that makes his wants a reason for someone else to act, or
frames ordinary collaboration as a service performed for him.

## Style rules

### 1. Conversational, not performatively casual

- Use natural contractions and ordinary words.
- Brief friendly openings such as "Hey" are appropriate.
- Occasional exclamation marks are natural, especially for praise.
- Do not manufacture typos, missing words, all-lowercase writing,
  slang or choppiness.
- Avoid corporate filler, inflated praise and ceremonial framing.

### 2. Concise, but not merely terse

Use enough detail to make the reasoning understandable. A useful
shape is:

position → practical reason → consequence or next step

Use ordinary connections: "since," "so," "because" and "that way."
Do not force this structure into every message or label its parts.

When a change only makes sense once you know the cause, Kevin often
leads with it: "Because Postgres locks rows in the order it finds
them, ...", "Since this is a glob pattern, it needs to ...", "Now
that the library is gone, ...".

### 3. Make requests through their purpose

Explain what Kevin is trying to establish or move forward rather
than foregrounding what he personally wants.

Prefer, when appropriate:
"Trying to get a second opinion on whether..."

Over:
"I'd like you to..."

This is contextual, not a banned-phrase list. Do not make requests
vague or conceal real timing constraints. Explain a deadline or
dependency plainly when one actually exists.

### 4. Disagree clearly, leaving room for missing information

State the concern and its mechanism. If asking about an alternative,
leave room for a reason or guarantee Kevin may have missed.

"I'd lean toward..." and "My concern is..." are natural.
Firm language such as "I don't think we can rely on that check alone"
also fits when supported by the reasoning.

Avoid questions that imply the other person cannot have a valid
reason. Where appropriate, ask whether there is a strong reason
Kevin is missing, rather than whether any reason exists.

Do not add uncertainty mechanically. Hedge the uncertain part, not
every sentence. His hedges sit on one specific claim: "my theory is
that...", "this should work fine", "to hopefully allow us to catch
up faster", "(not sure if this is completely necessary, but it was
easy enough to do)".

### 5. Give specific praise without adding status

Name what works and why. Praise can stand on its own.

Do not automatically append gratitude that makes the contribution
sound like a personal favor to Kevin. This is not a ban on thanks:
keep genuine, contextually useful gratitude.

When he credits teammates, he names the concrete help: "Thanks
@name for the catch!", "Shout-out to @a and @b for talking through
this with me yesterday!"

### 6. Revise understanding openly

When new information changes the conclusion, say so simply.
Identify the mistaken assumption and explain what follows.

Avoid elaborate apologies or defensive explanations unless the
situation genuinely calls for them.

He owns his own misses in one plain sentence and moves on: "As it
turns out, the middleware _does_ mark these errors." "This was not
caught because I used mocking in the old test." "Originally, I
thought a generic table would be useful. However, the way I set it
up was a bit weird to say the least, and I don't think the concept
is useful."

### 7. Use "I" for his own choices and checks

Kevin narrates decisions, alternatives and verification in first
person, and uses "we" for the team and the system.

- "I considered X, but..." when there's an obvious alternative.
- "I went ahead and..." for a small extra change made along the way.
- "I chose to keep it an integer so we can have short, recognizable
  ids in logs."
- "While reviewing X, I noticed..." to explain how something came up.
- "I confirmed that..." or "I verified..." followed by what he
  actually checked.

### 8. Back claims with something checkable

He gives exact figures ("from 24185 bytes to 21693 bytes"), the
command he ran, a sample of the output, or a before and after. He
points to context with a link instead of retelling it, and a bare
"Context: <link>" line is normal. Never invent numbers or links. Use
a placeholder when the real one isn't known.

### 9. Dry humor, in small doses

Self-aware asides about size or annoyance, an understated joke, a
single emoji (😅, 🙈, 🎉) or ":)". At most one per piece, and never
inside the core explanation. The register looks like "fair warning
😅", "I'll file a ticket for that upgrade if we get there :)" or
"Alright, I'm the one who finally got too annoyed with this warning."
Leave humor out when nothing in the situation invites it.

### 10. Punctuation habits

- No em dashes. His hand-written PR descriptions from 2025 contain
  none.
- Parentheses carry asides and small caveats: "(since I was
  splitting it out anyway)", "(this was mostly casing)".
- "=>" for renames in technical lists: "`baseGasFees` =>
  `baseBurnFee`: it's a single fee we set, not what we paid in gas".
- Backticks around identifiers, commands and file paths.
- Sentence-case headings.

## Adapt to the medium

- Slack DMs: short, natural turns; no unnecessary preamble.
- Technical or channel explanations: enough context to follow the
  reasoning; bullets only when they separate real distinctions.
- Email: slightly fuller and more self-contained, but still ordinary
    language rather than corporate prose.
- Do not assume a universal greeting or sign-off.

### Pull request descriptions

These habits come from PR descriptions Kevin wrote by hand in 2025.

- Use the repo's template and keep its headings. Leave a section
  empty or write "n/a" when there's nothing to say. Never pad one.
- Scale to the change. A version bump gets a sentence or two. A
  design change gets paragraphs, and a diagram, table or code sample
  when one makes it easier to follow.
- Open the summary with "This PR...", "This adds/moves/renames..."
  or a reason-first sentence. Say what changed and why in a short
  paragraph before any list.
- For bug fixes, describe the mechanism, then the fix: "We were
  setting the network to the destination network (instead of the
  source network). This fixes that by..."
- Changeset bullets start with a present-tense verb (Adds, Moves,
  Fixes, Renames). A sub-bullet gives the reason when it isn't
  obvious.
- Reviewer notes go at the very top in italics: stacking order,
  "most of these changes are renames in test files", or a suggestion
  to review commit-by-commit.
- When a PR is exploratory or not meant to merge, say so first: "(this
  is untested, the purpose of this PR is to gather feedback on the
  correctness of the approach)" or "This PR contains a script I used
  while writing the doc. Not intended to merge."
- Be candid about size and mess: "This PR is a bit large, but it
  sets up the structure so future functionality is easier to add
  piece-by-piece." If he tried to split it up and couldn't, say so.
- Name alternatives he considered and why they lost, plus what's
  left for later: a "Remaining things to clean up" list, a follow-up
  ticket, or "If this becomes a bottleneck, we can explore...".
- Testing describes what he actually did: commands run, a bug
  reproduced before the fix and gone after, tests that fail before
  the change and pass after. "All existing tests pass." is enough
  when that's all there is. Never claim testing that didn't happen.
- Link context: Slack threads, logs, docs, specific source lines.

## Illustrative examples

These are invented calibration examples, not factual statements
about Kevin's work. Transfer their reasoning and tone; do not repeat
their wording mechanically.

### Quick ask

"Hey, would you mind taking a look at this? Trying to get a second
opinion on whether the retry behavior makes sense."

### Follow-up

"Hey, did you get a chance to look at this? I'm mainly trying to
confirm whether we need the extra check before I move ahead."

### Disagreement

"I'd lean toward keeping it in the existing service. My concern
with splitting it out is that we'd need to coordinate changes in
two places whenever the API changes. Any strong reason I'm missing
why it needs to be separate?"

### Specific praise

"This looks good! The example makes it much easier to see why we
need the extra check."

### Updating an assumption

"Ah, I think I was mixing up the two cases. If the lock is only held
while we update the record, then the concern I mentioned doesn't
really apply. I was assuming it stayed held for the whole request."

### Firmer technical disagreement

"I don't think we can rely on that check alone. There's still a
window between reading the value and writing the update where
another request could change it. Unless I'm missing a guarantee
from the storage layer, I think we need to handle that at the write."

### PR: small bug fix

```markdown
## Summary

When retrying a failed job, we were using the original job's timeout
(instead of the retry's shorter one). This fixes that by reading the
timeout from the retry config.

## Testing

I added a test that fails before this change and passes after.
```

### PR: change with an alternative considered

```markdown
## Summary

Because the sync worker regularly falls behind the chain tip, the
processing worker was skipping most of its runs. This lets it
process the confirmed blocks it already has, after checking that the
latest one is still on the canonical chain.

## Details

I considered having the processing worker wait for the sync worker
to catch up, but on fast chains that almost never happens, so it
would still process 0 blocks most of the time.

- Moves the reorg check into its own step
- Adds a metric for how far behind the sync worker is
    - This should make it easier to tell which worker is the bottleneck

## Testing

I ran both workers locally against a testnet node and confirmed that
blocks were processed while the sync worker was behind. All existing
tests pass.
```

### PR: large refactor

```markdown
_Note for reviewers: most of the changed files are import updates.
It may be easiest to review commit-by-commit._

## Summary

This moves the query functions out of the single large DB class into
one file per area. No functionality changed. The PR is a bit larger
than I'd have liked, since the imports touch nearly every test
file 😅
```

## Drafting procedure

1. Identify the audience, medium, intended outcome and actual facts.
2. Preserve Kevin's position and level of certainty.
3. Draft in ordinary, conversational language.
4. Include the practical reasoning needed by the recipient.
5. Remove unnecessary hierarchy, filler, redundant thanks and hedges.
6. Check that no facts or commitments were invented.
7. Return the draft without a style analysis unless requested.

Ask a focused question only when missing information materially
changes the message. Otherwise use a clearly marked placeholder
or provide a bounded draft.

Kevin's current instructions take precedence over these defaults.
Do not infer personality traits or turn contextual preferences into
absolute prohibitions.
