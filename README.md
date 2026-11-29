# SNAPTIC-modloader-mods

Mod repo for the SNAPTIC Modloader. This can be hosted anywhere static
(GitHub repo + raw URLs, GitHub Pages, any web server).

## Layout

```
index.json                          ← the whole catalog; the launcher only reads this
mods/<id>/<id>-<version>.zip        ← mod zips (keep old versions for rollback)
```

## index.json contract (schema 1)

```json
{
  "schema": 1,
  "repo": { "name": "SNAPTIC-modloader-mods", "maintainer": "cohen" },
  "games": { "snaptic-demo": { "builds": ["26094718"] } },
  "mods": [
    {
      "id": "snake_case_permanent_id",
      "name": "Pretty Name",
      "version": "1.0.0",
      "authors": ["you"],
      "description": "What it does.",
      "tags": ["movement"],
      "game": "snaptic-demo",
      "builds": ["26094718"],
      "file": "mods/<id>/<id>-1.0.0.zip",
      "sha256": "<64 hex chars of the zip>",
      "dependencies": [],
      "released": "2026-11-29",
      "screenshots": []
    }
  ]
}
```

Rules the launcher enforces:

- `id` — snake_case, never changes once published
- `version` — semver; the launcher shows "outdated" when it differs from an installed copy
- `sha256` — must match the zip byte-for-byte or the install aborts
- `builds` — known-good game builds (demo = `26094718`); mismatch shows a warning
- `file` — relative to this repo root (or an absolute https URL)

## Mod zip format (GDPatch)

The zip must contain exactly one top-level folder named = the mod id:

```
<id>-1.0.0.zip
└── <id>/
    ├── gdpatch_mod.toml      ← required by GDPatch
    ├── patcher.lua           ← optional: patches game scripts
    └── data/                 ← optional: loose files, or a data.pck instead
```

Publishing a new release: add the new zip, bump `version` + `file` + `sha256`
in `index.json`, commit, push.

## Included mod

- `anon_color` — spawns a startup window (the game's own WindowControl and
  click_button scenes) for picking Anon's color; tints the matcap via its
  `albedo` shader uniform, persists through GDPatch config.
