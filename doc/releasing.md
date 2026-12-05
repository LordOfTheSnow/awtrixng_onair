# Releasing a new version

Versions follow [Semantic Versioning](https://semver.org): `MAJOR.MINOR.PATCH`.

- **PATCH** (1.0.1): bug fixes, no visible change to settings.
- **MINOR** (1.1.0): new animations, settings or features. Existing settings keep working.
- **MAJOR** (2.0.0): a setting is renamed or removed, so users' saved values are lost.

The version lives in two places, which must match:

1. The `# @version` line at the top of [onair.be](../onair.be).
2. The Git tag `vX.Y.Z` and the GitHub release of the same name.

## Steps

1. Move the entries under `## [Unreleased]` in [CHANGELOG.md](../CHANGELOG.md) into a new
   `## [X.Y.Z]` section, and add its compare link at the bottom.
2. Set `# @version X.Y.Z` in `onair.be`.
3. Commit: `git commit -am "Release X.Y.Z"`.
4. Tag and push: `git tag vX.Y.Z && git push && git push origin vX.Y.Z`.
5. Create the GitHub release with that version's changelog section as notes:

   ```sh
   awk '/^## \[X.Y.Z\]/{f=1;next} /^## \[/{f=0} /^\[/{f=0} f' CHANGELOG.md > /tmp/notes.md
   gh release create vX.Y.Z --title "X.Y.Z" --notes-file /tmp/notes.md onair.be
   ```

6. Update the script on the AWTRIX Hub with the new `onair.be`.
