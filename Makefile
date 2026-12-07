SKILL_DIRS := $(patsubst %/,%,$(wildcard betterplan-*/))
DIST        := dist/claude-desktop

.PHONY: desktop-skills clean-desktop-skills check-versions sync-versions

desktop-skills: check-versions
	@mkdir -p $(DIST)
	@for d in $(SKILL_DIRS); do \
		skill=$$(git show HEAD:$$d/SKILL.md); \
		name=$$(echo "$$skill" | sed -n 's/^name: *//p' | head -1); \
		version=$$(echo "$$skill" | sed -n 's/^  version: *"\(.*\)"/\1/p' | head -1); \
		if [ "$$name" != "$$d" ]; then \
			echo "error: $$d/SKILL.md declares name '$$name', expected '$$d'" >&2; \
			exit 1; \
		fi; \
		if [ -z "$$version" ]; then \
			echo "error: $$d/SKILL.md has no metadata.version" >&2; \
			exit 1; \
		fi; \
		git archive --format=zip -o $(CURDIR)/$(DIST)/$$d-$$version.zip HEAD -- $$d; \
		echo "built $(DIST)/$$d-$$version.zip"; \
	done

check-versions:
	@python3 scripts/sync_versions.py --check

sync-versions:
	@python3 scripts/sync_versions.py

clean-desktop-skills:
	rm -rf dist
