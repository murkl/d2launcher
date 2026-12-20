# Contributing

## Commands

Every task runs through `make`.

| Command | Does |
| --- | --- |
| `make deps` | Installs what the launcher needs, and the linter, on Arch Linux |
| `make run` | Starts the launcher against a home in `dist/` |
| `make lint` | Checks the scripts |
| `make package VERSION=5.3.0` | Builds the AUR package and the release tarball for a tag |
| `make publish` | Pushes the package to the AUR |
| `make clean` | Deletes `dist/` |

**Note:** _`sudo make install` installs the launcher by hand, `sudo make uninstall` removes it again._

## Rules

Every change follows these rules.

- Keep `VERSION='{{VERSION}}'` in `src/d2launcher`. `make install` stamps the version of a release
- Change `WINE_TAG`, `WINE_SHA256` and `WINE_VERSION` in `src/d2launcher` together
- Describe a tweak in `src/tweaks/` in its head, with the keys of **[➜ Custom Tweaks](REFERENCE.md#custom-tweaks)** it needs
- Name the folder a tweak adds to the game folder in lowercase, without spaces. Files of the tool keep their names
- Keep a tweak to itself. Name another one only under `@conflicts`, in both, the launcher acts on it
- Give a tweak what it needs in the launcher through a key in its head. `src/d2launcher` names none, except to clean up after older releases
- Pin each download of a tweak to a tested version with its sha256. Name the version under `@env`, which `tweak_env` replaces
- Name a tweak from the `tweaks.db` of D2Launcher 4.x under `@replaces` in the one that stands in for it
- List a fix no release contains in `src/tweaks/fixes/fixes.csv`, after **[➜ Fixes](REFERENCE.md#fixes)**, with all columns. Pack the files and their licenses with `tar --owner=0 --group=0 --numeric-owner`
- Keep a heading in `docs/REFERENCE.md` for each menu, its help button opens it

## Workflow

Every pull request lands on `main` as one squash commit under its title.

- `make lint` runs on every pull request and on `main`
- Titles follow **[Conventional Commits](https://www.conventionalcommits.org)** as a short phrase a user understands, such as `fix: saves survive an import`
- The release notes list these titles

## Releasing

Push a version tag on an up-to-date `main` to release. The release workflow runs `make lint`, `make package` and `make publish`, then creates the GitHub release with generated notes and the tarball for copies unpacked by hand.

```sh
git tag 5.3.0 && git push origin 5.3.0
```

- Choose the version by the titles since the last tag: `fix:` raises the patch, `feat:` the minor, `feat!:` the major version
- Restart a failed release with **Re-run failed jobs**
- Tags never move. A fix after a release gets a new version
