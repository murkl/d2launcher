# Contributing

## Commands

Every task runs through `make`.

| Command | Does |
| --- | --- |
| `make deps` | Installs what the launcher needs, and the linter, on Arch Linux |
| `make run` | Starts the launcher against a home in `dist/` |
| `make lint` | Checks the scripts |
| `make checksums TWEAKS=d2gl` | Writes the sha256 of the downloads into a tweak, without `TWEAKS` into all |
| `make package VERSION=5.3.0` | Builds the AUR package and the release tarball for a tag |
| `make publish` | Pushes the package to the AUR |
| `make clean` | Deletes `dist/` |

**Note:** _`sudo make install` installs the launcher by hand, `sudo make uninstall` removes it again._

## Rules

Every change follows these rules.

- Keep `VERSION='{{VERSION}}'` in `src/d2launcher`. `make install` stamps the version of a release
- Change `WINE_TAG`, `WINE_SHA256` and `WINE_VERSION` in `src/d2launcher` together
- Describe a tweak in `src/tweaks/` in its head, with the keys of **[➜ Custom Tweaks](REFERENCE.md#custom-tweaks)** it needs, in their order
- Name the folder a tweak adds to the game folder in lowercase, without spaces. Files of the tool keep their names
- Keep a tweak to itself. Name another one only under `@conflicts`, in both, the launcher acts on it
- Give a tweak what it needs in the launcher through a key in its head. `src/d2launcher` names none, except to clean up after older releases
- Name each download of a tweak under `@download`, with its tested version under `@env`
- Update a tool in three steps: change the version under `@env`, run `make checksums`, test the tweak
- Put what repairs a fault of other software, and what the tool runs without, into `src/tweaks/fixes`, after **[➜ Fixes](REFERENCE.md#fixes)**. What the tool needs to run stays in the tweak
- Fill all columns of `fixes.csv` but `original_sha256` for a new file, and add the licenses of foreign files to the folder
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
