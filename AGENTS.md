# AGENTS.md

Conventions for agents developing *this* repository — adding or editing
skills, scripts, and release tooling. Not to be confused with
`betterplan-workflow`, which holds the conventions for agents *using* the
skills to operate Betterplan.

## Versioning

`metadata.version` in a skill's `SKILL.md` frontmatter is the single source
of truth. Bump it whenever that skill's behavior changes — a wording fix
(`0.0.x`), a new capability (`0.x.0`). `.claude-plugin/marketplace.json`
mirrors these versions but is generated, never hand-edited:

```bash
make sync-versions   # after bumping a SKILL.md version, regenerate marketplace.json
make check-versions  # fails if they've drifted — also the CI gate
```

See README → Releasing for the full release flow.

## Adding or changing a skill

A new skill needs manual registration in **two** places beyond its own
folder — both have been forgotten before (`3f2ae39`, `c3f1d97`):

- a plugin entry in `.claude-plugin/marketplace.json` (description, version,
  author, homepage, repository, license, category, keywords — `make
  sync-versions` only ever touches the `version` field)
- an entry in `package.json`'s `pi.skills` array

`name:` in `SKILL.md` frontmatter must equal the containing folder name —
`make desktop-skills` enforces this at build time, but check it yourself when
renaming a skill.

## Testing

Prefer the standard library (`unittest`) over pytest, like
`betterplan-storymap/scripts`: a `pyproject.toml` with a pytest dev-dependency
creates a `.venv`, and the `skills` CLI ships whatever it finds in a skill's
folder — that `.venv` would travel with every install.

Reach for `uv` + a `pyproject.toml` only when a script genuinely needs
external packages, like `betterplan-transform` (`python-docx`, `openpyxl`).
Keep `pytest` in a separate `dependency-groups.dev` there so it never ships.

```bash
# stdlib style (storymap)
cd betterplan-storymap/scripts && python3 -m unittest discover tests

# uv-managed style (transform)
cd betterplan-transform/scripts && uv run pytest
```

## Script placement

A skill's own scripts live under `<skill>/scripts/` and ship with it.
Repo-maintenance scripts that aren't part of any skill (e.g.
`scripts/sync_versions.py`) live in the top-level `scripts/` — never inside a
`betterplan-*/` directory, or `git archive` bundles them into that skill's
release zip.

## Commit messages

Conventional-commit prefix — `feat(scope):`, `fix(scope):`, `test(scope):`,
`docs:`, `chore:`, `refactor(scope):`. Scope is the skill name without the
`betterplan-` prefix (`workflow`, `storymap`, `transform`, …), or omitted for
changes that aren't about one skill (`release`, `versions`).

The subject is a short, specific narrative of what changed or what was
wrong — not a changelog bullet. Examples from this repo's own history:

- `the map checker comes home, with a generator bug it exposed`
- ``a task has two identifiers, and `id` is one we set``
- `both scripts get tests, proven by mutation`

Avoid generic subjects ("fix bug", "update SKILL.md"). A body is optional but,
when present, explains *why* — the prior wrong belief, the incident, the cost
of leaving it as-is. See `44de97a` or `3e8e60d` for the shape.

## Language

No enforced rule today. The Story-Map bootstrap pipeline
(`betterplan-transform` → `betterplan-goal` → `betterplan-extract` →
`betterplan-storymap`) is written in German; `betterplan-workflow` and all
`create-*` / `betterplan-implement-story` skills are written in English.
Match whichever a skill already uses; raise it with the maintainer before
changing the split.

## Third-party skills

`.agents/skills/*` are vendored via the `skills` CLI (see README → Third-party
skills). Never hand-edit — re-running the CLI overwrites them.
