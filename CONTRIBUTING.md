# Contributing to RAVENO

This repository is shared by frontend and backend work. The rules below exist
so two people can move quickly without overwriting each other.

## 1. Branches

| Branch | Purpose | Who merges into it |
|---|---|---|
| `main` | Stable, demo-ready, always green | `develop` only, by pull request (merge commit) |
| `develop` | Integration of in-flight frontend work | feature branches, by pull request (squash) |
| `feat/<area>-<change>` | A new surface or capability | author deletes after merge |
| `fix/<area>-<change>` | A defect fix | author deletes after merge |
| `docs/<change>` | Documentation only | author deletes after merge |
| `chore/<change>` | Tooling, CI, dependency or asset changes | author deletes after merge |
| `hotfix/<change>` | Urgent fix from `main` | merged to `main`, then `develop` |

Examples: `feat/collection-viewing-room`, `fix/nav-label-clip`,
`docs/api-contract`, `chore/ci`.

Rules:

- Never commit directly to `main` or `develop`.
- Branch from the latest `develop`, not from an old local copy.
- One branch = one UI area or one contract change. Do not mix Home and nav in
  the same branch.
- Short-lived. If a branch is older than a few days, rebase it.
- Only the author force-pushes, and only with `--force-with-lease`. Never
  force-push `main` or `develop`.
- `main` and `develop` are protected: direct pushes from collaborators, force
  pushes and deletion are blocked, and the `Flutter checks` CI job must pass.

### Start a change

```bash
git switch develop
git pull --ff-only
git switch -c feat/collection-viewing-room
```

### Keep it current

```bash
git fetch origin
git rebase origin/develop
```

Resolve conflicts, `git add` the files, then `git rebase --continue`. Do not
merge `develop` into a feature branch; keep history linear.

### Finish a change

```bash
git push -u origin feat/collection-viewing-room
gh pr create --base develop --fill
```

After the pull request is squash-merged:

```bash
git switch develop
git pull --ff-only
git branch -d feat/collection-viewing-room
```

### Promote `develop` to `main`

Only when the app is demo-ready. Open a pull request from `develop` to `main`
and use a **merge commit**, not squash and not rebase:

```bash
gh pr create --base main --head develop --title "Release: <milestone>"
gh pr merge --merge          # keep develop in main's history
```

Why: squash-promoting an integration branch creates a new commit on `main` that
`develop` does not contain. The next release then looks like it is re-applying
work that already shipped. A merge commit preserves the shared ancestor and
keeps every later comparison honest. Do not delete `develop`.

Feature branches still squash into `develop`. That keeps the day-to-day history
linear and readable while the release history stays connected.

## 2. Commits

Use one line, one area, imperative:

```text
<Area>: <what changed>
```

Areas: `Home`, `Collection`, `Rooms`, `Index`, `Nav`, `Saved`, `Concierge`,
`Profile`, `Auth`, `API`, `Docs`, `Chore`.

```text
Collection: hang seventeen doors in three tiers
Nav: drop McLaren from the rotating mark
API: add saved works to the contract
```

The body explains *why*, not *what*. One logical change per commit. If a commit
needs the word "and" three times, split it.

## 3. Pull requests

Every change reaches `develop` through a pull request, even a small one.
`develop` reaches `main` only when the app is demo-ready.

A pull request is ready when:

- [ ] It touches one UI area (or one contract document).
- [ ] `flutter analyze` is clean.
- [ ] `flutter test --timeout 60s` passes.
- [ ] Shell, navigation or asset changes also pass `flutter build apk --debug`.
- [ ] Visual changes include before/after screenshots or a short recording.
- [ ] New assets are in `pubspec.yaml` and referenced by code.
- [ ] No secret, `.env`, token or private key is included.
- [ ] `docs/openapi.yaml` and `docs/API_CONTRACT.md` are updated together when a
      payload changes.

Squash-merge a feature pull request; delete the feature branch. Use a merge
commit for `develop` → `main`; keep `develop`. Never merge your own contract
change into `develop` without the backend owner seeing it.

## 4. Data safety

Accidental data loss usually comes from a handful of commands. Avoid them on
shared branches:

| Do not | Why |
|---|---|
| `git push --force` on `main` / `develop` | Rewrites history other people already pulled |
| `git reset --hard` with uncommitted work | Deletes local work with no recovery |
| `git clean -fdx` in this repo | Deletes `assets/cars/` and local references |
| `git checkout .` to "clean up" | Discards another person's edits |
| Commit `build/`, `.dart_tool/`, `.env`, `components/` | Noise or leaked references |

If you are unsure, commit a work-in-progress branch and ask. A temporary commit
is cheaper than a lost afternoon.

Before switching branches, check:

```bash
git status
```

If the working tree is dirty and the change is not yours, stop and ask.

## 5. Assets and secrets

- Add only the files the app actually references. `assets/cars/` holds a much
  larger archive; commit the selected plates, not the folder.
- Keep a single image under ~2 MB where possible. Ask before adding anything
  over 5 MB.
- Declare every asset in `pubspec.yaml`; a file that is not declared is not
  bundled.
- `.env` is not ignored yet. Do not create one in the repository root; if a
  secret is needed, pass it at build time:

  ```bash
  flutter run --dart-define=API_BASE_URL=https://api.example.com/v1
  ```

- Never paste a token into a comment, a test, or a screenshot.

## 6. Working with the backend

The backend lives in a separate repository. This repository owns the contract:

- `docs/openapi.yaml` is normative.
- `docs/API_CONTRACT.md` explains intent, screen mapping and migrations.
- The frontend may not depend on an undocumented field.
- A payload change is a pull request that updates both documents and the
  frontend in the same review cycle.

Do not hard-code an API host. Read it from `String.fromEnvironment` with a
local fallback so the app still runs offline.

## 7. Definition of done

```bash
flutter analyze
flutter test --timeout 60s
flutter build apk --debug   # when shell, nav or bundled assets change
```

Then update `docs/STATUS.md` if a surface moved from mocked to real, or from
prototype to working.
