# Contributing

## Commands

Every task runs through `make`.

| Command | Does |
| --- | --- |
| `make deps` | Installs the launcher dependencies and the linter on Arch Linux |
| `make run` | Starts the launcher with its home in `dist/` |
| `make lint` | Checks the scripts |
| `make checksums TWEAKS=d2gl` | Writes the download checksums into a tweak, into all without `TWEAKS` |
| `make package VERSION=5.3.0` | Builds the AUR package and the release tarball for a tag |
| `make publish` | Pushes the package to the AUR |
| `make clean` | Deletes `dist/` |

**Note:** _`sudo make install` installs the launcher by hand, `sudo make uninstall` removes it again._

## Rules

Every change follows these rules.

- Keep `VERSION='{{VERSION}}'` in `src/d2launcher`. `make install` sets the release version
- Change `WINE_TAG`, `WINE_SHA256` and `WINE_VERSION` in `src/d2launcher` together
- Describe each tweak in `src/tweaks/` in its header, with the keys from **[➜ Custom Tweaks](REFERENCE.md#custom-tweaks)** it needs, in the same order
- Name the folder a tweak adds to the game folder in lowercase, without spaces. Files of the tool keep their names
- Keep tweaks independent. Name another tweak only under `@conflicts`, in one of the two tweaks
- Add a header key when a tweak needs something from the launcher. `src/d2launcher` names no tweak, except to clean up after older releases
- Name each download of a tweak under `@download`, with its tested version under `@env`
- To update a tool, change the version under `@env`, run `make checksums` and test the tweak
- Put the files of a tweak into `src/tweaks/<id>`, with the licenses of third-party files
- Comment each workaround for a bug in other software with its cause and the release that fixes it
- Keep a heading in `docs/REFERENCE.md` for each menu, since its help button opens it

## Workflow

Every pull request lands on `main` as one squash commit under its title.

- `make lint` runs on every pull request and on `main`
- Titles follow **[Conventional Commits](https://www.conventionalcommits.org)**, as a short phrase users understand, such as `fix: saves survive an import`
- The release notes list these titles

## Releasing

Push a version tag on an up-to-date `main` to release. The release workflow runs `make lint`, `make package` and `make publish`, then creates the GitHub release with generated notes and the tarball for copies unpacked by hand.

```sh
git tag 5.3.0 && git push origin 5.3.0
```

- Choose the version from the titles since the last tag: `fix:` raises the patch, `feat:` the minor, `feat!:` the major version
- Restart a failed release with **Re-run failed jobs**
- Tags never move. A fix after a release gets a new version
