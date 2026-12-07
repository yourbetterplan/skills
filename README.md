# Betterplan Skills

Official skill registry for [Betterplan](https://yourbetterplan.com) — agile project planning for small teams.

## Skills

### Core — managing work in Betterplan

For anyone (e.g. a PO) who wants to manage tasks in Betterplan via an agent:
create and refine Initiatives, Epics, Stories, Workitems, and bugs. Install
all five together — `betterplan-workflow` holds the shared conventions
(classification, maturity levels, plain language, MCP-first creation) that the
four `create-*` skills reference instead of repeating, so there's no realistic
case for installing only some of them.

| Skill | Purpose |
|-------|---------|
| `betterplan-workflow` | Classifies work into the correct building block; holds the shared conventions the other four depend on |
| `betterplan-create-initiative` | Creates an **Initiative** (business goal) |
| `betterplan-create-epic` | Creates an **Epic** (step in the process) |
| `betterplan-create-story` | Creates a **Story** (user, project, or devteam story) |
| `betterplan-create-workitem` | Creates **Workitems** or bug entries for a Story |

### Optional — Story Map pipeline

For bootstrapping a new project from raw material (tenders, Leistungsbeschreibungen,
and similar source documents) into a Story Map. A strict pipeline, each stage
hard-requiring the previous one's output — install and run all four, in
order, or skip the whole group.

| Skill | Purpose |
|-------|---------|
| `betterplan-transform` | Transforms raw project material (PDF, DOCX, XLSX, CSV, …) into agent-friendly Markdown under `.betterplan/references/` |
| `betterplan-goal` | Defines the **goal** of the endeavor and records it in `.betterplan/GOAL.md` — requires `betterplan-transform`'s output |
| `betterplan-extract` | Extracts requirements, constraints, risks and open questions from the transformed references — requires `.betterplan/GOAL.md` |
| `betterplan-storymap` | Builds the **Story Map** from the goal and the extracted requirements, as Markdown under `.betterplan/storymap/` plus a coverage artifact — requires both of the above |

### Optional — automation

For developers who want to implement Stories in Betterplan based on the tasks
surfaced by the Story Map.

| Skill | Purpose |
|-------|---------|
| `betterplan-implement-story` | Implements a Story autonomously via an agent — proposes Workitems, creates them in the Iteration Board, implements with one commit per Workitem, and tracks progress in real time |

## Install

### Claude Code (Plugin Marketplace)

```shell
/plugin marketplace add yourbetterplan/skills
/plugin install betterplan-workflow@betterplan-skills
```

Install the other skills the same way — `betterplan-create-initiative`,
`betterplan-create-epic`, `betterplan-create-story`, `betterplan-create-workitem`,
`betterplan-implement-story`, `betterplan-transform`, `betterplan-goal`,
`betterplan-extract`, `betterplan-storymap`.
Browse everything with `/plugin` and pull in updates with
`/plugin marketplace update betterplan-skills`.

`betterplan-transform` ships a Python script. See its SKILL.md for the one-time
`uv sync` setup.

### Claude Desktop

Claude Desktop has no plugin marketplace — Skills are uploaded one at a time as
a `.zip`. Pushing a tag (e.g. `v0.3.0`) builds and attaches one versioned zip
per `betterplan-*` skill — `betterplan-workflow-0.4.0.zip`, and so on — to that
[GitHub Release](https://github.com/yourbetterplan/skills/releases).

1. Download the skill(s) you want from the latest release's assets. The
   version in the filename is the skill's own version, not the release tag —
   every release republishes all ten, so only the filenames of the ones that
   actually changed will differ from the previous release.
2. In Claude Desktop: *Settings → Capabilities → Skills → Upload skill*, and
   pick the downloaded `.zip`.

`betterplan-transform` needs `uv`, `pdftotext` (poppler) and macOS `textutil`
on the host — none of that is available in Claude Desktop's sandboxed skill
environment, so it won't run there. Use it via Claude Code instead; the other
nine skills have no such dependency.

### Other agents

Works with **pi**, Codex, Cursor, and [70+ other agents](https://www.npmjs.com/package/skills).

```bash
# Install all skills (project-local)
npx skills@latest add yourbetterplan/skills

# Or globally
npx skills@latest add yourbetterplan/skills -g

# Install only specific skills
npx skills@latest add yourbetterplan/skills --skill betterplan-workflow

# Preview without installing
npx skills@latest add yourbetterplan/skills --list
```

**With pi directly:**
```bash
pi install git:github.com/yourbetterplan/skills
```

## Releasing

Each skill's own version lives in its `SKILL.md` frontmatter
(`metadata.version`) — bump it whenever that skill's behavior changes.
`.claude-plugin/marketplace.json` mirrors those versions for the Claude Code
plugin schema; it is generated, never hand-edited.

- `make check-versions` — fails if `marketplace.json` has drifted from any
  `SKILL.md`. Runs in CI on every push and pull request, and before every
  release build.
- `make sync-versions` — regenerates `marketplace.json` from the `SKILL.md`
  files. Run this after bumping a skill's version, then commit the result.
- `make desktop-skills` — builds one versioned `.zip` per `betterplan-*` skill
  (e.g. `betterplan-workflow-0.4.0.zip`) under `dist/claude-desktop/`. Packages
  the last **committed** state (`git archive` from `HEAD`), not the working
  tree, so commit first.
- `make clean-desktop-skills` — removes `dist/`.

Pushing a tag matching `v*` (e.g. `v0.3.0`) triggers
`.github/workflows/release.yml`, which runs `check-versions` and
`desktop-skills` and attaches the resulting zips to the GitHub Release for
that tag.

## Third-party skills

`.agents/skills/` holds skills authored by others — `domain-modeling`,
`grill-me`, `grill-with-docs` and `grilling`, from
[mattpocock/skills](https://github.com/mattpocock/skills). They are not part of
the `betterplan-*` registry and no Betterplan skill depends on them. See
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) for licensing, and do not edit
the vendored copies — re-running the `skills` CLI overwrites them.

## License

The `betterplan-*` skills in this repository are MIT — see [LICENSE](LICENSE).
Vendored third-party skills carry their own license; see
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
