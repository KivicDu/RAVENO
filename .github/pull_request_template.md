## What changed

<!-- One UI area or one contract change. Link the issue if there is one. -->

Closes #

## Scope

- [ ] One UI area only (Home / nav / Collection / rooms / Index / docs / API)
- [ ] No unrelated formatting or refactor
- [ ] No secret, token or `.env` in the diff

## Checks

- [ ] `flutter analyze` is clean
- [ ] `flutter test --timeout 60s` passes
- [ ] `flutter build apk --debug` passes when shell, nav or assets changed
- [ ] New assets are declared in `pubspec.yaml` and referenced by code
- [ ] `docs/openapi.yaml` and `docs/API_CONTRACT.md` updated together, if the
      payload changed
- [ ] `docs/STATUS.md` updated if a surface changed state

## Visual proof

<!-- Before/after screenshots or a short screen recording for UI changes. -->

## Notes for the reviewer

<!-- Anything risky, deliberately omitted, or needing a product decision. -->
