PACKAGE_NAME = nvidia-settings-sync
VERSION := $(shell cat VERSION 2>/dev/null || echo 1.1.0)
DEB_UPSTREAM := $(patsubst %-beta,%,$(VERSION))
DEB_VERSION = 5
FULL_VERSION = $(DEB_UPSTREAM)-$(DEB_VERSION)

# PPA / firma. Opcional: export SHARED_KEYS=/path/to/local-keys-dir
SHARED_KEYS ?=
DEBSIGN_KEYID ?= 5077A813F9AE818752168EA173140C59FF3EBE5D
LAUNCHPAD_PPA ?= ppa:alanjmrt94/ubuntu-tools

DIST_DIR = dist
DEBIAN_DIR = debian
PREFIX ?= /usr
DESTDIR ?=
PARENT_DIR = ..

# Series publicables en Launchpad PPA (plucky/questing obsolete para upload).
PPA_SERIES ?= focal jammy noble resolute stonking

.PHONY: help check test install uninstall install-system \
	clean clean-build deb deb-src sign upload ppa-release ppa-series ppa-series-upload \
	load-ppa-env gather-dist

help:
	@echo "Targets: check install uninstall deb deb-src sign ppa-series ppa-series-upload"
	@echo "upload / ppa-series-upload: solo con pedido explícito"

check:
	bash -n ./nvidia-settings-sync
	bash -n ./tests/run.sh
	bash -n ./scripts/ci-check-sanitized-docs.sh
	chmod +x ./nvidia-settings-sync ./tests/run.sh
	./nvidia-settings-sync --help >/dev/null
	./nvidia-settings-sync --version | grep -qx "$(VERSION)"
	./nvidia-settings-sync status >/dev/null
	./nvidia-settings-sync status | grep -q "$(VERSION)"
	UI_LANG=en ./nvidia-settings-sync --help | grep -q 'Usage:'
	UI_LANG=es ./nvidia-settings-sync --help | grep -q 'Uso:'
	UI_LANG=en ./nvidia-settings-sync --help | grep -q -- '--version'
	UI_LANG=es ./nvidia-settings-sync status | grep -q 'Versión'
	UI_LANG=en ./nvidia-settings-sync status | grep -q 'Version'
	UI_LANG=es ./nvidia-settings-sync status | grep -q 'Estado actual'
	UI_LANG=en ./nvidia-settings-sync status | grep -q 'Current status'
	./tests/run.sh
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck -x ./nvidia-settings-sync ./tests/run.sh; \
	fi
	man --warnings -E UTF-8 -l man/nvidia-settings-sync.1 >/dev/null
	man --warnings -E UTF-8 -l man/es/man1/nvidia-settings-sync.1 >/dev/null
	@echo "check OK"

test: check

install-system:
	install -d $(DESTDIR)$(PREFIX)/bin
	install -d $(DESTDIR)$(PREFIX)/share/$(PACKAGE_NAME)
	install -d $(DESTDIR)$(PREFIX)/share/man/man1
	install -d $(DESTDIR)$(PREFIX)/share/man/es/man1
	install -d $(DESTDIR)$(PREFIX)/share/doc/$(PACKAGE_NAME)
	install -m 755 nvidia-settings-sync $(DESTDIR)$(PREFIX)/bin/nvidia-settings-sync
	install -m 644 VERSION $(DESTDIR)$(PREFIX)/share/$(PACKAGE_NAME)/VERSION
	sed "s/@VERSION@/$(VERSION)/g" man/nvidia-settings-sync.1 \
		> $(DESTDIR)$(PREFIX)/share/man/man1/nvidia-settings-sync.1
	sed "s/@VERSION@/$(VERSION)/g" man/es/man1/nvidia-settings-sync.1 \
		> $(DESTDIR)$(PREFIX)/share/man/es/man1/nvidia-settings-sync.1
	chmod 644 $(DESTDIR)$(PREFIX)/share/man/man1/nvidia-settings-sync.1 \
		$(DESTDIR)$(PREFIX)/share/man/es/man1/nvidia-settings-sync.1
	install -m 644 README.md README-es.md LICENSE CHANGELOG.md CHANGELOG-es.md \
		$(DESTDIR)$(PREFIX)/share/doc/$(PACKAGE_NAME)/
	@if [ "$(PREFIX)" = "/usr" ]; then \
		install -d $(DESTDIR)/etc/apt/apt.conf.d; \
		printf '%s\n' \
			'// Align nvidia-settings after driver updates.' \
			'DPkg::Post-Invoke { "if [ -x /usr/bin/nvidia-settings-sync ]; then /usr/bin/nvidia-settings-sync apt-hook || true; elif [ -x /usr/local/bin/nvidia-settings-sync ]; then /usr/local/bin/nvidia-settings-sync apt-hook || true; fi"; };' \
			> $(DESTDIR)/etc/apt/apt.conf.d/99nvidia-settings-sync; \
		chmod 644 $(DESTDIR)/etc/apt/apt.conf.d/99nvidia-settings-sync; \
	fi

install: install-system

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/nvidia-settings-sync
	rm -f $(DESTDIR)$(PREFIX)/share/man/man1/nvidia-settings-sync.1
	rm -f $(DESTDIR)$(PREFIX)/share/man/es/man1/nvidia-settings-sync.1
	rm -rf $(DESTDIR)$(PREFIX)/share/$(PACKAGE_NAME)
	rm -rf $(DESTDIR)$(PREFIX)/share/doc/$(PACKAGE_NAME)
	@if [ -n "$(DESTDIR)" ] || [ "$(PREFIX)" = "/usr" ]; then \
		rm -f $(DESTDIR)/etc/apt/apt.conf.d/99nvidia-settings-sync; \
		rm -f $(DESTDIR)/etc/sudoers.d/nvidia-settings-sync; \
		rm -f $(DESTDIR)/usr/local/share/nvidia-settings-sync/sudo-nopasswd; \
		rm -f $(DESTDIR)/usr/local/libexec/nvidia-settings-sync; \
		rm -f $(DESTDIR)/usr/local/libexec/VERSION; \
	fi

gather-dist:
	@mkdir -p $(DIST_DIR)
	@moved=0; \
	for f in $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)* \
		$(PARENT_DIR)/$(PACKAGE_NAME)-dbgsym_$(VERSION)*; do \
		[ -e "$$f" ] || continue; \
		mv -f "$$f" $(DIST_DIR)/; \
		moved=1; \
	done; \
	if [ "$$moved" -eq 0 ]; then \
		echo "No se encontraron artefactos en $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*"; \
		exit 1; \
	fi; \
	echo "Artefactos en $(DIST_DIR)/:"; \
	ls -1 $(DIST_DIR)/$(PACKAGE_NAME)_$(VERSION)* 2>/dev/null || true

clean-build:
	rm -rf build
	rm -f *.deb
	rm -f $(PACKAGE_NAME)_*.deb
	rm -f $(PACKAGE_NAME)_*.tar.gz
	rm -f $(PACKAGE_NAME)_*.tar.xz
	rm -f $(PACKAGE_NAME)_*.dsc
	rm -f $(PACKAGE_NAME)_*.changes
	rm -f $(PACKAGE_NAME)_*.build
	rm -f $(PACKAGE_NAME)_*.buildinfo
	rm -f $(PACKAGE_NAME)_*.upload
	rm -f $(PACKAGE_NAME)_*.ddeb
	rm -f $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*.tar.*
	rm -f $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*.dsc
	rm -f $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*.changes
	rm -f $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*.buildinfo
	rm -f $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*.upload
	rm -f $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*.deb
	rm -f $(PARENT_DIR)/$(PACKAGE_NAME)_$(VERSION)*.ddeb
	rm -rf $(DEBIAN_DIR)/$(PACKAGE_NAME) $(DEBIAN_DIR)/.debhelper
	rm -f $(DEBIAN_DIR)/files $(DEBIAN_DIR)/debhelper-build-stamp
	rm -f $(DEBIAN_DIR)/$(PACKAGE_NAME).substvars

clean: clean-build
	rm -rf $(DIST_DIR)

load-ppa-env:
	@if [ -n "$(SHARED_KEYS)" ] && [ -f "$(SHARED_KEYS)/launchpad/ubuntu-tools.env" ]; then \
		echo "Usando $(SHARED_KEYS)/launchpad/ubuntu-tools.env"; \
	else \
		echo "Aviso: SHARED_KEYS no apunta a ubuntu-tools.env; usando defaults del Makefile"; \
	fi

deb: clean-build load-ppa-env
	@echo "Construyendo paquete binario $(FULL_VERSION)..."
	dpkg-buildpackage -b -us -uc
	@$(MAKE) gather-dist

deb-src: clean-build load-ppa-env
	@echo "Preparando paquete fuente para $(LAUNCHPAD_PPA)..."
	dpkg-buildpackage -S -us -uc
	@$(MAKE) gather-dist

sign: load-ppa-env
	@key="$(DEBSIGN_KEYID)"; \
	if [ -n "$(SHARED_KEYS)" ] && [ -f "$(SHARED_KEYS)/launchpad/ubuntu-tools.env" ]; then \
		set -a; . "$(SHARED_KEYS)/launchpad/ubuntu-tools.env"; set +a; \
		key="$$DEBSIGN_KEYID"; \
	fi; \
	changes="$(DIST_DIR)/$(PACKAGE_NAME)_$(FULL_VERSION)_source.changes"; \
	if [ ! -f "$$changes" ]; then \
		changes="$(DIST_DIR)/$(PACKAGE_NAME)_$(FULL_VERSION)_amd64.changes"; \
	fi; \
	if [ ! -f "$$changes" ]; then \
		echo "No existe .changes en $(DIST_DIR)/ — ejecutá 'make deb-src' o 'make deb' primero."; \
		exit 1; \
	fi; \
	echo "Firmando $$changes con $$key ..."; \
	debsign -k "$$key" "$$changes"

# Subir al PPA — SOLO con pedido explícito del mantenedor
upload: load-ppa-env
	@ppa="$(LAUNCHPAD_PPA)"; \
	if [ -n "$(SHARED_KEYS)" ] && [ -f "$(SHARED_KEYS)/launchpad/ubuntu-tools.env" ]; then \
		set -a; . "$(SHARED_KEYS)/launchpad/ubuntu-tools.env"; set +a; \
		ppa="$$LAUNCHPAD_PPA"; \
	fi; \
	changes="$(DIST_DIR)/$(PACKAGE_NAME)_$(FULL_VERSION)_source.changes"; \
	if [ ! -f "$$changes" ]; then \
		echo "No existe $$changes — ejecutá 'make deb-src' y 'make sign' primero."; \
		exit 1; \
	fi; \
	echo "Subiendo a $$ppa ..."; \
	dput "$$ppa" "$$changes"

ppa-release: deb-src sign upload

# Requiere scripts/ppa-release-series.sh (firma multi-serie; upload solo con UPLOAD=1).
ppa-series:
	@test -f scripts/ppa-release-series.sh || { \
		echo "Falta scripts/ppa-release-series.sh"; \
		exit 1; \
	}
	@chmod +x scripts/ppa-release-series.sh
	@SERIES="$(PPA_SERIES)" VERSION="$(VERSION)" DEB_VERSION="$(DEB_VERSION)" \
		SHARED_KEYS="$(SHARED_KEYS)" ./scripts/ppa-release-series.sh

# SOLO con pedido explícito del mantenedor
ppa-series-upload:
	@test -f scripts/ppa-release-series.sh || { \
		echo "Falta scripts/ppa-release-series.sh"; \
		exit 1; \
	}
	@chmod +x scripts/ppa-release-series.sh
	@SERIES="$(PPA_SERIES)" VERSION="$(VERSION)" DEB_VERSION="$(DEB_VERSION)" \
		SHARED_KEYS="$(SHARED_KEYS)" UPLOAD=1 ./scripts/ppa-release-series.sh
