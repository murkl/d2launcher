SHELL       := bash
.SHELLFLAGS := -eu -o pipefail -c

# Set by a release. Every other build is a pre-release of the next patch, as the
# launcher reports it from a checkout.
VERSION ?= $(shell ./d2launcher --version)

# d2launcher and the stubs carry no extension, so the lint names them.
SCRIPTS := d2launcher tweaks/*.sh tools/*.sh tests/stub/*

.PHONY: all test lint fmt dist run clean

all: lint test

test:
	bats tests

lint:
	shellcheck $(SCRIPTS) tests/*.bats tests/helper.bash

fmt:
	shfmt -w $(SCRIPTS)

# What a release ships, as target/d2launcher-$(VERSION).tar.gz: the launcher with
# its version stamped and read back, its menu entry, icon, tweaks and license.
# Owner and times come from no one's machine, so a rerun writes the same bytes.
dist:
	rm -rf target/dist
	mkdir -p target/dist/d2launcher-$(VERSION)
	cp -R d2launcher d2launcher.desktop d2launcher.svg tweaks LICENSE target/dist/d2launcher-$(VERSION)/
	sed -i "s/^VERSION='{{VERSION}}'$$/VERSION='$(VERSION)'/" target/dist/d2launcher-$(VERSION)/d2launcher
	[ "$$(target/dist/d2launcher-$(VERSION)/d2launcher --version)" = "$(VERSION)" ]
	tar --sort=name --mtime=@$$(git -c safe.directory='$(CURDIR)' log -1 --format=%ct) \
		--owner=0 --group=0 --numeric-owner -C target/dist -cf - d2launcher-$(VERSION) | \
		gzip -9n >target/d2launcher-$(VERSION).tar.gz

# The launcher against a home in target/, so nothing of yours changes.
run:
	mkdir -p target/home
	HOME="$(CURDIR)/target/home" XDG_CACHE_HOME="$(CURDIR)/target/home/.cache" \
		XDG_DATA_HOME="$(CURDIR)/target/home/.local/share" ./d2launcher

clean:
	rm -rf target
