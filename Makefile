BINARY_NAME := gotools
BUILD_DIR := bin
MAIN_FILE := ./cmd/gotools
EXAMPLES := $(patsubst %/,%,$(wildcard _examples/*/))

BUMP ?= patch
TAG ?=

.PHONY: build format examples test release

# Build the Go binary
build:
	@echo "Start building $(BINARY_NAME)..."
	@mkdir -p $(BUILD_DIR)
	@go build -o $(BUILD_DIR)/$(BINARY_NAME) $(MAIN_FILE)
	@chmod +x $(BUILD_DIR)/$(BINARY_NAME)
	@echo "Finished building $(BINARY_NAME)."

# Run the format command
format:
	@echo "Start formatting code..."
	@$(BUILD_DIR)/$(BINARY_NAME) format
	@echo "Finished formatting code."

# Type-check the runnable examples: `./_examples/...` matches nothing,
# because Go ignores directories starting with "_" even in explicit patterns.
examples:
	@echo "Checking examples..."
	@for d in $(EXAMPLES); do echo "== $$d"; go vet ./$$d || exit 1; done
	@echo "Finished checking examples."

test:
	@go test ./...

# Create the next semver tag and push it; GitHub Actions then creates the Release.
# Usage: make release [BUMP=patch|minor|major] [TAG=vX.Y.Z]
release:
	@set -e; \
	if [ -n "$$(git status --porcelain)" ]; then echo "working tree is not clean"; exit 1; fi; \
	git fetch --tags origin; \
	if [ -n "$(TAG)" ]; then next="$(TAG)"; else \
		last=$$(git tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -n1); \
		last=$${last:-v0.0.0}; v=$${last#v}; \
		major=$${v%%.*}; rest=$${v#*.}; minor=$${rest%%.*}; patch=$${rest#*.}; \
		case "$(BUMP)" in \
			major) major=$$((major+1)); minor=0; patch=0;; \
			minor) minor=$$((minor+1)); patch=0;; \
			patch) patch=$$((patch+1));; \
			*) echo "BUMP must be patch, minor or major"; exit 1;; \
		esac; \
		next="v$$major.$$minor.$$patch"; \
	fi; \
	if git rev-parse -q --verify "refs/tags/$$next" >/dev/null; then echo "tag $$next already exists"; exit 1; fi; \
	echo "Releasing $$next"; \
	git push origin HEAD; \
	git tag -a "$$next" -m "Release $$next"; \
	git push origin "$$next"
