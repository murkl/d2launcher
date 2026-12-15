# Contributing

Every change comes back to `main` as one squash commit, its pull request title in **[Conventional Commits](https://www.conventionalcommits.org)** as a phrase a user understands, such as `fix: the launcher finds Wine on Fedora`. The release notes list these titles.

## Commands

```
make test         # bats: saves, store and updates
make lint         # shellcheck
make fmt          # shfmt
make run          # the launcher against a throwaway home in target/
```

```
sudo pacman -S --needed bats jq shellcheck shfmt unzip zip
```

## Rules

- `d2launcher` is one file and runs as it is, from a checkout too. A release stamps its version
- Every request leaving the machine goes through `fetch`, bound to https
- Every Wine call goes through `with_wine`, every line of output through `log`
- A job of `ui_progress` runs in a bash of its own and reads only what `job` hands it
- `tests/` covers saves, store and updates, with zenity, Wine and the web as stubs
- The bundled Wine is pinned with its sha256 and version

**Note:** _Nothing is tested automatically. Start the game once before a merge._

## Releasing

A version tag on an up-to-date `main` releases. The run publishes the release with the notes GitHub generates and the tarball of `make dist`, then pushes the AUR package with `AUR_SSH_KEY` of the environment `aur`.

```
git tag 4.2.0 && git push origin 4.2.0
```

**Note:** _The social preview `docs/banner.png` goes up by hand under **Settings › General › Social preview**, GitHub has no API for it._
