# Contributing

Every change comes back to `main` as one squash commit, its pull request title in **[Conventional Commits](https://www.conventionalcommits.org)** as a phrase a user understands: `fix: the launcher finds Wine on Fedora` becomes `* The launcher finds Wine on Fedora` in the release notes.

## Commands

```
make check        # the gate CI runs
make run          # the launcher against a throwaway home in target/
make distro-check # the bundled Wine on Arch, Debian, Ubuntu, Fedora and openSUSE, the depends on SteamOS, in docker
make banner       # docs/banner.png out of the launcher's windows, in docker
```

```
sudo pacman -S --needed docker $(make -s packages)
```

## Rules

- `d2launcher` is one file and runs as it is, from a checkout too. A release stamps its version
- Every request leaving the machine goes through `fetch`, bound to https
- Every Wine call goes through `with_wine`, every line of output through `log`
- A job of `ui_progress` runs in a bash of its own and reads only what `job` hands it
- A change comes with its test in `tests/`, where zenity, Wine and the web are stubs
- The bundled Wine is pinned with its sha256 and version. After a change of it, of `aur/PKGBUILD` or of the lines in README.md, `make distro-check` runs. CI runs it monthly

## Releasing

A version tag on an up-to-date `main` releases. The run publishes the release with its notes and the tarball of `make dist`, then pushes the AUR package. The notes and their checks come from **[murkl/workflows](https://github.com/murkl/workflows)**, checked out next to this project:

```
../workflows/notes/notes.sh 4.2.0 && git tag 4.2.0 && git push origin 4.2.0
```

- `AUR_SSH_KEY` from `tools/aur.sh key`, whose public half goes into the AUR account. Only version tags may use it

`make github` applies `.github/settings/` to the repository, which keeps every tag from moving.

**Note:** _The social preview `docs/banner.png` goes up by hand under **Settings › General › Social preview**, GitHub has no API for it._
