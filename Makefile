PREFIX ?= /usr/local
DESTDIR ?=
VERSION := 2.1.0

BINDIR := $(DESTDIR)$(PREFIX)/bin
SHAREDIR := $(DESTDIR)$(PREFIX)/share/racrail

.PHONY: all install uninstall check dist

all:
	@echo "racrail $(VERSION) — targets: install, uninstall, check, dist"

install:
	install -d "$(BINDIR)" "$(SHAREDIR)" "$(SHAREDIR)/plugin/.claude-plugin" "$(SHAREDIR)/plugin/rules" "$(SHAREDIR)/scripts"
	install -m 0755 bin/racrail "$(BINDIR)/racrail"
	install -m 0644 LICENSE docs/THIRD_PARTY_NOTICES.md "$(SHAREDIR)/"
	cp -a .agents/skills "$(SHAREDIR)/skills"
	cp -a rules "$(SHAREDIR)/rules"
	cp -a presets "$(SHAREDIR)/presets"
	cp -a prompts "$(SHAREDIR)/prompts"
	cp -a enforcement "$(SHAREDIR)/enforcement"
	cp -a template "$(SHAREDIR)/template"
	install -m 0755 scripts/init-project.sh "$(SHAREDIR)/scripts/init-project.sh"
	install -m 0755 scripts/sync-skills.sh "$(SHAREDIR)/scripts/sync-skills.sh"
	install -m 0644 .agents/plugin/plugin.json "$(SHAREDIR)/plugin/plugin.json"
	install -m 0644 .agents/plugin/.claude-plugin/plugin.json "$(SHAREDIR)/plugin/.claude-plugin/plugin.json"
	ln -sfn ../skills "$(SHAREDIR)/plugin/skills"
	ln -sfn ../../rules/workflow-defaults.md "$(SHAREDIR)/plugin/rules/AGENTS.md"

uninstall:
	rm -f "$(BINDIR)/racrail"
	rm -rf "$(SHAREDIR)"

check:
	./scripts/validate.sh

dist:
	./packaging/build-packages.sh
