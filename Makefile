SHELL       := bash
.SHELLFLAGS := -eu -o pipefail -c

.PHONY: all deps run checksums pot lint install uninstall package publish clean

# The tag a release builds.
VERSION ?=
# The IDs of the tweaks checksums updates, all by default.
TWEAKS  ?= *
PREFIX  ?= /usr/local

share     := $(DESTDIR)$(PREFIX)/share
languages := $(basename $(notdir $(wildcard po/*.po)))

all: lint

# What the AUR package depends on, and the linter.
deps:
	source aur/PKGBUILD && sudo pacman -S --needed --noconfirm "$${depends[@]}" shellcheck

# The launcher against a home in dist/, the real home stays untouched. It is installed
# there first, as src/ holds no catalogs.
run:
	$(MAKE) DESTDIR="$(CURDIR)/dist/run" install
	mkdir -p dist/home
	HOME="$(CURDIR)/dist/home" XDG_CACHE_HOME="$(CURDIR)/dist/home/.cache" \
		XDG_DATA_HOME="$(CURDIR)/dist/home/.local/share" "dist/run$(PREFIX)/share/d2launcher/d2launcher"

# The sha256 of each download of the tweaks, after a change of a version.
checksums:
	src/d2launcher --checksums $(TWEAKS:%=src/tweaks/%.sh)

xgettext := xgettext --from-code=UTF-8 --no-location --no-wrap -o -

# Prints the template of the translations under the head it has: the texts of the scripts,
# the names, descriptions and messages of the tweaks, and the menu entry. xgettext marks no
# {name} in a shell script, so sed adds the flag msgfmt and Weblate check it by.
define template
{ \
	sed '/^$$/q' po/d2launcher.pot; \
	sed -nE -e 's/["$$`\]/\\&/g' -e 's/^# @(name|description) (.*)/t "\2"/p' \
		-e "s/^.*echo '(! )?([^':]+): ([^']+)'.*/t \"\2\"\nt \"\3\"/p" src/tweaks/*.sh | \
		$(xgettext) -L Shell -k -kt -ktm src/d2launcher - | \
		sed -E -e '1,/^$$/d' -e '/^msgid ".*\{[a-z]+\}/i #, python-brace-format'; \
	echo; \
	$(xgettext) -L Desktop -k -kGenericName -kComment src/d2launcher.desktop | sed '1,/^$$/d'; \
}
endef

# The template of the translations, after a change of a text.
pot:
	$(template) >po/d2launcher.pot.part
	mv po/d2launcher.pot.part po/d2launcher.pot

lint:
	shellcheck src/d2launcher src/tweaks/*.sh aur/*.sh
	$(template) | diff -u po/d2launcher.pot -
	for po in po/*.po; do msgfmt --check-format -o /dev/null "$$po"; done

# The launcher keeps its files beside it, as a copy unpacked by hand does.
# VERSION, when given, is stamped into it. The catalogs lie in tweaks/, the only folder that
# a copy of 5.3 or older takes over when it updates itself.
install:
	install -Dm755 src/d2launcher -t "$(share)/d2launcher"
	install -Dm644 src/d2launcher.desktop src/d2launcher.svg LICENSE -t "$(share)/d2launcher"
	cp -R src/tweaks "$(share)/d2launcher/"
	for lang in $(languages); do \
		mkdir -p "$(share)/d2launcher/tweaks/locale/$$lang/LC_MESSAGES"; \
		msgfmt -o "$(share)/d2launcher/tweaks/locale/$$lang/LC_MESSAGES/d2launcher.mo" "po/$$lang.po"; \
		msgfmt --desktop -l "$$lang" --template="$(share)/d2launcher/d2launcher.desktop" \
			-o "$(share)/d2launcher/desktop.part" "po/$$lang.po"; \
		mv "$(share)/d2launcher/desktop.part" "$(share)/d2launcher/d2launcher.desktop"; \
	done
	chmod -R u=rwX,go=rX "$(share)/d2launcher/tweaks"
	$(if $(VERSION),sed -i "s/^VERSION='{{VERSION}}'$$/VERSION='$(VERSION)'/" "$(share)/d2launcher/d2launcher")
	install -d "$(DESTDIR)$(PREFIX)/bin"
	ln -sf "$(PREFIX)/share/d2launcher/d2launcher" "$(DESTDIR)$(PREFIX)/bin/d2launcher"
	install -Dm644 "$(share)/d2launcher/d2launcher.desktop" -t "$(share)/applications"
	install -Dm644 src/d2launcher.svg -t "$(share)/icons/hicolor/scalable/apps"
	install -Dm644 LICENSE -t "$(share)/licenses/d2launcher"

uninstall:
	rm -rf "$(share)/d2launcher" "$(share)/licenses/d2launcher"
	rm -f "$(DESTDIR)$(PREFIX)/bin/d2launcher" "$(share)/applications/d2launcher.desktop" \
		"$(share)/icons/hicolor/scalable/apps/d2launcher.svg"

# The AUR package of the pushed tag VERSION. Read back: it answers with VERSION
# and holds the files of src and a catalog per language. Its launcher folder becomes the
# release tarball, which a copy unpacked by hand updates itself from, read back against
# that folder.
package:
	aur/release.sh package "$(VERSION)"
	test "$$(dist/aur/root/usr/share/d2launcher/d2launcher --version)" = "$(VERSION)"
	diff -r -x d2launcher -x d2launcher.desktop -x locale -x LICENSE src dist/aur/root/usr/share/d2launcher
	for lang in $(languages); do \
		msgfmt -o - "po/$$lang.po" | cmp - "dist/aur/root/usr/share/d2launcher/tweaks/locale/$$lang/LC_MESSAGES/d2launcher.mo"; \
	done
	tar --sort=name --owner=0 --group=0 --numeric-owner --transform 's,^d2launcher,d2launcher-$(VERSION),' \
		-C dist/aur/root/usr/share -cf - d2launcher | gzip -9n >"dist/d2launcher-$(VERSION).tar.gz"
	rm -rf dist/check
	mkdir dist/check
	tar -xzf "dist/d2launcher-$(VERSION).tar.gz" -C dist/check
	diff -r dist/aur/root/usr/share/d2launcher "dist/check/d2launcher-$(VERSION)"

publish:
	aur/release.sh publish

clean:
	rm -rf dist
