# Contributing

## Commands

Every task runs through `make`.

| Command | Does |
| --- | --- |
| `make deps` | Installs the launcher dependencies and the linter on Arch Linux |
| `make run` | Starts the launcher with its home in `dist/` |
| `make lint` | Checks the scripts and translations |
| `make pot` | Writes the template of the translations, after a change of a text |
| `make checksums TWEAKS=d2gl` | Writes the download checksums into a tweak, into all without `TWEAKS` |
| `make package VERSION=5.3.0` | Builds the AUR package and the release tarball for a tag |
| `make publish` | Pushes the package to the AUR |
| `make clean` | Deletes `dist/` |

**Note:** _`sudo make install` installs the launcher by hand, `sudo make uninstall` removes it again._

## Launcher

The launcher is the single script `src/d2launcher`.

- Keep `VERSION='{{VERSION}}'`. `make install` sets the release version
- Change `WINE_TAG`, `WINE_SHA256` and `WINE_VERSION` together
- Name no tweak, except to clean up after older releases
- Comment each workaround for a bug in other software with its cause and the release that fixes it
- Keep a heading in `docs/REFERENCE.md` for each menu, since its help button opens it

## Tweaks

Each built-in tweak is a script in `src/tweaks/`.

- Describe the tweak in its header, with the keys from **[➜ Custom Tweaks](REFERENCE.md#custom-tweaks)** it needs, in the same order
- Add a header key when a tweak needs something from the launcher
- Keep tweaks independent. Name another tweak only under `@conflicts`, in one of the two tweaks
- Name each download under `@download`, with its tested version under `@env`
- To update a tool, change the version under `@env`, run `make checksums` and test the tweak
- Put the files of a tweak into `src/tweaks/<id>`, with the licenses of third-party files
- Name the folder a tweak adds to the game folder in lowercase, without spaces. Files of the tool keep their names

## Translating

Each language is a file `po/<language>.po`. Request a new one on **[➜ Weblate](https://hosted.weblate.org/engage/d2launcher/)** and translate there. Weblate opens the pull request.

To work without Weblate, copy the template:

```sh
cp po/d2launcher.pot po/fr.po
```

Set `Language` in its head, translate and look at the result with `make run`.

Keep each placeholder such as `{version}`. Its place in the sentence is free.

In the scripts, the texts are in English:

- Write each text of the interface as `$(t 'Play {version}' version "$tag")`, in the markup of a dialog with `tm`. Log messages stay plain
- Use whole sentences, with a placeholder for each value
- Print messages of a tweak as `echo 'Label: text'` without variables

## Workflow

Every pull request lands on `main` as one squash commit under its title.

- `make lint` runs on every pull request and on `main`
- Titles follow **[Conventional Commits](https://www.conventionalcommits.org)**, as a short phrase users understand, such as `fix: saves survive an import`

## Releasing

Push a version tag on an up-to-date `main` to release. The release workflow runs `make lint`, `make package` and `make publish`, then creates the GitHub release with generated notes and the tarball for copies unpacked by hand.

```sh
git tag 5.3.0 && git push origin 5.3.0
```

- Choose the version from the titles since the last tag: `fix:` raises the patch, `feat:` the minor, `feat!:` the major version
- Tags never move. A fix after a release gets a new version
