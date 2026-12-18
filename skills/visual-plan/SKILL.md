---
name: visual-plan
description: Add a full-width dependency graph, drawn in Mermaid and rendered to PNG, to the top of a multi-step plan document, with every step numbered (1.1, 2.3) and colored by state (done, can start now, another team's, waiting). Use for every multi-step plan written to a file, whether or not the user asked for a graph, including plans written by subagents and plan mode; when asked for a visual plan or to visualize dependencies; and when progress is reported on a plan that already has a graph. The graph is added on top of a fully detailed plan and never replaces any of its detail.
argument-hint: "<plan to write, or path to an existing plan>"
---

# Visual plans

Every multi-step plan written to a file gets a graph, whether or not anyone
asked for one. A request for a "visual plan" means the same full plan with the
graph added.

## The graph adds to the plan and replaces nothing

Write the plan exactly as fully as you would without a graph: every step with
its owner, what it waits on, what to do in enough detail to do it, and how to
check it's done, plus the facts, decisions and sources the plan relies on.
Then add the graph on top. Never shorten a step, merge steps, or leave detail
out because the graph shows the step, and never let the graph's short labels
stand in for the text. If the plan and the graph ever disagree, the text is
right and the graph gets fixed.

## Where the files go

The plan lives wherever the user puts it, and its graph lives right beside
it, in the same folder:

```
<wherever the plan is>/
  <name>.md              the plan
  <name>.mmd             the graph's Mermaid source
  <name>.<hash>.png      the rendered graph, named by a hash of its content
```

Nothing else goes there. The render script and the template stay in this
skill, and are run or copied from it:

- `scripts/render.sh`: renders the graph (see "Rendering").
- `assets/template.mmd`: the starting point for a new `.mmd`.

If the user hasn't said where the plan goes, ask, or put it where their other
plans are. When a plan moves, move its `.mmd` and PNG with it.

## The plan document

The graph goes first, directly under the title, at full page width:

```html
# <Ticket>: <what the plan delivers>

<img src="<name>.png" alt="<Ticket> step dependencies"
  style="display:block; width:calc(100vw - 32px); max-width:none; margin-left:calc(50% - 50vw + 16px);">
```

Write `<name>.png` the first time; `render.sh` rewrites it to the hashed name
on every render. The style breaks the image out of the preview's text column
so a wide graph stays readable.

Under the image, one paragraph explains how to read it: an arrow points from a
step to a step that waits on it, green steps can start now, blue dashed steps
are done, grey steps belong to other teams (name them and their owners), and
which chain is longest and why. Then one line naming the `.mmd` and saying
that the visual-plan skill redraws the PNG from it.

Then, in this order:

1. What the plan delivers and links to the ticket and sources.
2. **Where things stand (<date>)**: Done, In progress or In review, With
   another team, Open, Not started. Each entry names its step numbers and
   links its ticket or PR.
3. Facts the plan relies on, and Decisions (a table with D1, D2, ...), when
   the plan has them.
4. **Steps**, grouped into tracks (`### Track 1: <name>`). Each step starts
   with `**<n.m> <Title>.** Owner: <person or team>. Waits on: <step numbers,
   or nothing>.` and then says what to do and how to check it.

## Numbering

- A step's number is `<track>.<step>`: 1.1, 1.2, 2.1. The number in the graph
  node and in the plan's heading must match.
- Node IDs drop the dot: step 1.1 is `S11`, 3.2 is `S32`. A step 10 or higher
  in a track gets a separator: `S1_10`.
- Group nodes like decisions get short IDs (`DEC`) and a label naming their
  range ("D1-D6 decide values").
- Never renumber existing steps. A new step gets the next free number in its
  track, and a removed step's number is not reused.

## The graph

- `flowchart LR`. One `subgraph` per track, labeled with the track's name and
  its owner or system in parentheses when that helps: `subgraph okta["Okta
  (IT)"]`. Steps that fit no track sit outside any subgraph.
- Node labels are the step number and a short title, about 15-20 characters a
  line, broken with `<br/>`: `S21["2.1 Add agentvm<br/>profile"]`. Add a
  ticket or PR number in parentheses once there is one: `(#507)`,
  `(RITM0025870)`.
- Edges run from the prerequisite to the step that waits on it, one edge per
  dependency the plan's "Waits on" names. Don't draw edges the text doesn't
  state.
- The three classes are fixed; copy them from the template unchanged:

  | Class | Meaning | Look |
  | --- | --- | --- |
  | `done` | Finished | Blue fill, grey text, dashed border |
  | `now` | Not done, everything it waits on is done, and the plan's owner can start it | Green |
  | `external` | Another team's step that isn't done | Grey |
  | (none) | Waiting on something unfinished | White |

  Assign them with one `class` line each at the end of the file:
  `class S11,S31 done`.

## Keeping it current

Any time a step finishes, starts, changes owner, or the plan gains or loses a
step or dependency, update the graph in the same turn as the text:

1. Edit the `.mmd`: move the finished step to `done`, then recheck every step
   that waited on it and move each one whose prerequisites are now all done
   to `now` (or leave it `external` if another team owns it). Update labels,
   nodes and edges to match the plan's text.
2. Run `~/.claude/skills/visual-plan/scripts/render.sh <path>/<name>.mmd`. It
   prints the new PNG's path; npm may print engine warnings, which are
   harmless.
3. Look at the PNG before reporting: check that labels aren't clipped, edges
   match the text, and colors match each step's state.
4. Update the step's text and "Where things stand", with the date.

A stale graph is worse than none, so never report progress on a plan without
redrawing it.

## Rendering

`scripts/render.sh <graph.mmd> [...]` renders each graph it's given with
`@mermaid-js/mermaid-cli` pinned through `npx`, at 4x scale on white, into the
graph's own folder. It names the PNG by the first 8 hex digits of its SHA-256,
deletes older renders of the same graph, and rewrites references to it in the
`.md` files in that folder. Other plans' graphs in the same folder are left
alone. The changing name stops Markdown previews from showing a
cached image. It needs Node and network access to npm the first time.
