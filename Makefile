SKILL_DIRS := $(patsubst %/,%,$(wildcard betterplan-*/))
DIST        := dist/claude-desktop

.PHONY: desktop-skills clean-desktop-skills

desktop-skills:
	@mkdir -p $(DIST)
	@for d in $(SKILL_DIRS); do \
		name=$$(git show HEAD:$$d/SKILL.md | sed -n 's/^name: *//p' | head -1); \
		if [ "$$name" != "$$d" ]; then \
			echo "error: $$d/SKILL.md declares name '$$name', expected '$$d'" >&2; \
			exit 1; \
		fi; \
		git archive --format=zip -o $(CURDIR)/$(DIST)/$$d.zip HEAD -- $$d; \
		echo "built $(DIST)/$$d.zip"; \
	done

clean-desktop-skills:
	rm -rf dist
