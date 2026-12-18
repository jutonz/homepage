# Issue tracker: hprb

Issues and specs for this repo live in the `HOMEP` project of the
homepage-rb app, at https://app.jutonz.com. Do not use Linear for this
repo, GitHub Issues, or markdown TODO lists. TodoWrite is fine as the
checklist of a single turn, but it is not project state.

Tooling: the `hprb` CLI. Run `hprb <command> --help` for flags, and read
`cli/README.md` in the homepage-rb repo for the full behavior of each
command. Run `hprb whoami` to check your login.

## Schema

- **Identifier** — `HOMEP-123`. Write it in any letter case.
- **Title** — the issue title.
- **Status**: `backlog` → `ready` → `in_progress` → `in_review` → `done`.
  `cancelled` also exists. Give a status to a command by its short name,
  such as `in_progress`.
- **Labels**: `Bug`, `Feature`, `Improvement`, `needs-triage`,
  `perf-audit`, `ready-for-agent`, and `ready-for-human`. All projects
  share one set of labels. Confirm the current list with
  `hprb label list`.
- **Triage**: a ticket ready for an agent carries `ready-for-agent`. Add it
  with `hprb issue update HOMEP-123 --add-label ready-for-agent`, and keep
  the ticket's status. See `docs/agents/triage-labels.md`.
- **PR URL** — the link to the pull request of the issue.

## Conventions

- **Create an issue**: `hprb issue create --project HOMEP --title "<title>"
  --description-file <path> --status backlog --label <label>`. The command
  prints the new identifier on its first line. Prefer `--description-file`
  over `--description` for Markdown bodies. A label must exist before you
  use it; create one with `hprb label create <name>`.
- **Read an issue**: `hprb issue view HOMEP-123`, and
  `hprb issue comment list HOMEP-123` for its comments. Add `--json` for
  machine-readable output; it nests the fields under an `issue` key, as
  in `{"issue": {"identifier": ..., "description": ...}}`.
- **List / search issues**: `hprb issue list --project HOMEP --all`.
  Add `--search <text>` to match the title, description, or identifier.
  Without `--all` or `--status`, the list leaves out `done` and
  `cancelled` issues.
- **Update status or labels**: `hprb issue update HOMEP-123 --status
  in_progress`. Use `--add-label` / `--remove-label` to change labels; each
  flag keeps the other labels.
- **Replace the description**: `hprb issue update HOMEP-123
  --description-file <path>`. The command replaces the whole description,
  so read it first and edit a copy.
- **Comment**: `hprb issue comment add HOMEP-123 --body-file <path>`. Write
  `-` as the path to read the body from stdin.
- **Edit a comment**: `hprb issue comment edit HOMEP-123 42 --body-file
  <path>`. The `#42` at the start of each `comment list` header is the
  comment id. The command replaces the whole body.
- **Parent Issue**: give a new issue its parent with `hprb issue create
  --project HOMEP --title "<title>" --parent HOMEP-100`, or set it on an
  existing issue with `hprb issue update HOMEP-123 --parent HOMEP-100`.
  Write `--parent ""` to clear it. The parent must be in the same
  project and must not make a loop.
- **Dependencies**: `hprb issue link add HOMEP-123 blocked_by HOMEP-456`.
  The link types are `blocks`, `blocked_by`, `related`, `duplicate_of`,
  and `duplicated_by`.
- **Duplicate**: `hprb issue link add HOMEP-123 duplicate_of HOMEP-456`.
  The server moves an open duplicate to `cancelled`.
- **Close**: set the status to `done`, but only after the PR merges.

## Status transitions

- **Starting implementation**: set the status to `in_progress` before you
  write any code for the ticket, with
  `hprb issue update HOMEP-123 --status in_progress`. Do this as the first
  step of the work, not retroactively.
- **Opening a PR**: set the status and the PR URL in one command:
  `hprb issue update HOMEP-123 --status in_review --pr-url <url>`.
- **Review asks for changes**: move the issue back to `in_progress`.
- **PR merges**: set the status to `done`. Nothing goes straight from
  `in_progress` to `done`.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a parent issue with the label
`wayfinder:map`. Its description holds the Notes, Decisions-so-far, and
Fog sections. The **tickets** are its child issues, each with one of the
labels `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`,
or `wayfinder:task`. Create these labels with `hprb label create` before
the first use. Block a ticket with
`hprb issue link add <blocked> blocked_by <blocker>`. Resolve a ticket
with a comment that holds the answer, then set it to `done`, then add a
context pointer to the description of the map.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats
GitHub PRs as feature requests; `/triage` reads this flag.)_

When the flag is `yes`, read the request with `gh pr list/view/diff/comment`
against `jutonz/homepage`, then copy it into an HOMEP issue and triage it
there. The issue is the system of record, not the PR.

## When a skill says "publish to the issue tracker"

Create an issue in the HOMEP project with
`hprb issue create --project HOMEP`, and report the returned identifier.

## When a skill says "fetch the relevant ticket"

`hprb issue view <id>` and `hprb issue comment list <id>`, or
`hprb issue list --project HOMEP --all --search <text>` and match on title
if you have only a name.

## Git policy

Do not run `git commit`, `git push`, or open a PR unless the user asks.
Report what changed and what you would run next, then wait. See "Session
Completion" in `CLAUDE.md`.

## History

The issues moved from Linear to `hprb`. Each issue kept its Linear
identifier and its status; the Linear `Todo` state became `ready`.

Linear still serves stale copies of the HOMEP issues, so
`linear issue view HOMEP-12` succeeds and shows old data. Read and write
HOMEP issues only with `hprb`.
