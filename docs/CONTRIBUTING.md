# Contributing

## Commands

Every task runs through `make`.

| Command | Does |
| --- | --- |
| `make deps` | Install what the launcher needs, and the linter |
| `make run` | Start the launcher against a home in `dist/` |
| `make lint` | Check the scripts |
| `make package VERSION=5.3.0` | Build the AUR package and the release tarball for a tag |
| `make publish` | Push the package to the AUR |

**Note:** _`sudo make install` installs the launcher by hand, `sudo make uninstall` removes it again._

## Rules

Every change follows these rules.

- Keep `VERSION='{{VERSION}}'` in `src/d2launcher`. `make install` stamps the version of a release
- Change `WINE_URL`, `WINE_SHA256` and `WINE_VERSION` in `src/d2launcher` together
- Start a tweak in `src/tweaks/` with a comment line that says what it does
- Keep a heading in `docs/REFERENCE.md` for each menu, its help button opens it

## Workflow

Every pull request lands on `main` as one squash commit under its title.

- Titles follow **[Conventional Commits](https://www.conventionalcommits.org)** as a short phrase a user understands, such as `fix: saves survive an import`
- The release notes list these titles

## Releasing

Pushing a version tag on an up-to-date `main` releases. The release workflow runs `make package` and `make publish`, then creates the GitHub release with generated notes and the tarball, which copies unpacked by hand update from.

```
git tag 5.3.0 && git push origin 5.3.0
```

- Choose the version by the titles since the last tag: `fix:` raises the patch, `feat:` the minor, `feat!:` the major version
- Restart a failed release with **Re-run failed jobs**
- Tags never move. A fix after a release gets a new version
