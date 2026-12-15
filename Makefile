SHELL       := bash
.SHELLFLAGS := -eu -o pipefail -c

.PHONY: deps run

# What the AUR package depends on.
deps:
	source aur/PKGBUILD && sudo pacman -S --needed --noconfirm "$${depends[@]}"

# The launcher against a home in target/, so nothing of yours changes.
run:
	mkdir -p target/home
	HOME="$(CURDIR)/target/home" XDG_CACHE_HOME="$(CURDIR)/target/home/.cache" \
		XDG_DATA_HOME="$(CURDIR)/target/home/.local/share" src/d2launcher
