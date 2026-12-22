.DEFAULT_GOAL := help

# Modify these to 0 if you want a quicker build and don't
# need the features
USE_EMACS=1

CONTAINER_CMD ?= $(shell command -v podman >/dev/null 2>&1 && echo podman || echo docker)
CONTAINER_NAME = texexptopng-go

# Extra flags for every container `run`. Auto-set when running nested inside a
# runClaudeInContainer/runCrushInContainer sandbox (which exports NESTED_PODMAN=1,
# making --cgroups=disabled apply so podman-in-podman works); empty — and
# byte-identical behavior — on a normal host. Overridable:
#   make shell PODMAN_RUN_FLAGS='--cgroups=disabled --network=host'
# On `run` lines only, never `build` (podman build rejects --cgroups). Convention:
# runClaudeInContainer tasks/reference/nested-podman-design.md.
# Only where the cgroup tree is read-only (an older host stack); elsewhere a nested run keeps
# its cgroup, so --memory, --cpus, --pids-limit and podman stats work.
PODMAN_RUN_FLAGS ?= $(if $(filter 1,$(NESTED_PODMAN)),$(if $(shell test -w /sys/fs/cgroup/cgroup.subtree_control || echo ro),--cgroups=disabled))

TMUX_FILE := $(HOME)/.tmux.conf
TMUX_REAL_PATH := $(shell readlink -f $(TMUX_FILE))
TMUX_MOUNT := $(shell if [ -f $(TMUX_REAL_PATH) ]; then echo "-v $(TMUX_REAL_PATH):/root/.tmux.conf:Z" ; fi)


SOURCE_FILES_TO_MOUNT = \
     -v ./go.sum:/root/texExpToPng/go.sum:Z \
     -v ./main_test.go:/root/texExpToPng/main_test.go:Z \
     -v ./revive.toml:/root/texExpToPng/revive.toml:Z \
     -v ./staticcheck.conf:/root/texExpToPng/staticcheck.conf:Z \
     -v ./go.mod:/root/texExpToPng/go.mod:Z \
     -v ./main.go:/root/texExpToPng/main.go:Z \

SHELL_SCRIPTS_TO_MOUNT = \
    -v ./entrypoint/shell.sh:/usr/local/bin/shell.sh:Z \
    -v ./entrypoint/format.sh:/usr/local/bin/format.sh:Z \

FILES_TO_MOUNT = $(SOURCE_FILES_TO_MOUNT) \
                 $(SHELL_SCRIPTS_TO_MOUNT)

# USE_EMACS=1 (the default) bind-mounts the whole vendored .emacs.d/ into the
# container so an interactive `make shell` can *use* the vendored packages (:U
# chowns it to the container user, :z relabels for SELinux). Set USE_EMACS=0 to
# skip the mount. To *refresh* the vendored elpa packages, use `make
# update-emacs-packages` below.
ifeq ($(USE_EMACS), 1)
  ELPA_MOUNT= -v $(CURDIR)/entrypoint/dotfiles/.emacs.d/:/root/.emacs.d/:U,z
else
  ELPA_MOUNT=
endif


.PHONY: all
all: shell ## Build the image and get a shell in it

.PHONY: image
image: ## Build podman image (installs toolchain + gopls, then go-builds the CLI)
	# build the container
	$(CONTAINER_CMD) build \
                         -t $(CONTAINER_NAME) \
                         --build-arg USE_EMACS=$(USE_EMACS) \
                         $(ELPA_MOUNT) \
	                 $(TMUX_MOUNT) \
                         .

# --- shell / shell-exec share ONE container invocation, defined here so the
# two targets can never drift. Scoped to this pair ONLY. See runClaudeInContainer
# tasks/add-shell-exec-target.md. Selective mount (SOURCE_FILES_TO_MOUNT at
# REPO_MOUNT) -> CMD='...' always works; SCRIPT=path only for a mounted path.
SHELL_RUN_FLAGS = \
		--entrypoint /bin/bash \
		$(FILES_TO_MOUNT) \
		$(ELPA_MOUNT) \
		$(TMUX_MOUNT)

# In-container mount root (shell.sh cd's here; SOURCE_FILES_TO_MOUNT under it).
REPO_MOUNT = /root/texExpToPng

SHELL_EXEC_ARGS = -c 'cd $(REPO_MOUNT) && $(if $(CMD),$(CMD),exec bash $(SCRIPT))'

.PHONY: shell
shell: format ## Get Shell into a ephermeral container made from the image
	$(CONTAINER_CMD) run -it --rm $(PODMAN_RUN_FLAGS) $(SHELL_RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh

.PHONY: shell-exec
# shell-exec depends on image (NOT format) so a batch run does not reformat the
# source as a side effect -- a runner must not mutate the tree.
# First line of a target that runs in the image and must not build it: say what to run
# when the image is absent.
REQUIRE_IMAGE = @$(CONTAINER_CMD) image exists $(CONTAINER_NAME) || \
	{ echo "no '$(CONTAINER_NAME)' image: run 'make image' first"; exit 2; }

shell-exec: ## Run a script/command in the container env (no TTY): make shell-exec SCRIPT=path | CMD='...'
	$(if $(strip $(SCRIPT)$(CMD)),,$(error usage: make shell-exec SCRIPT=<mounted path> | CMD="..."))
	$(REQUIRE_IMAGE)
	$(CONTAINER_CMD) run --rm $(PODMAN_RUN_FLAGS) $(SHELL_RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh $(SHELL_EXEC_ARGS)


# Refresh the vendored Emacs packages. Forces USE_EMACS=1 and rebuilds the image
# first. Then, in the container, wipes ONLY the elpa/ subtree (the rest of
# .emacs.d -- init.el, install-melpa-packages.el, helm.el, preferences.el -- is
# hand-written config, left untouched) and reinstalls from MELPA into the host's
# bind-mounted .emacs.d/elpa. Finally strips compiled *.elc/*.eln and force-stages
# just the elpa tree (git add -A -f overrides .gitignore) so it is ready to
# commit. Needs network access.
.PHONY: update-emacs-packages
update-emacs-packages: ## USE_EMACS=1: rebuild image, wipe+reinstall elpa, strip *.elc/*.eln, git add -f
	$(MAKE) image USE_EMACS=1
	$(CONTAINER_CMD) run --rm $(PODMAN_RUN_FLAGS) \
		-v $(CURDIR)/entrypoint/dotfiles/.emacs.d/:/root/.emacs.d/:U,z \
		--entrypoint /bin/bash \
		$(CONTAINER_NAME) \
		-c 'mkdir -p /root/.emacs.d/elpa; find /root/.emacs.d/elpa -mindepth 1 -delete; \
		    emacs --batch --load /root/.emacs.d/install-melpa-packages.el'
	mkdir -p $(CURDIR)/entrypoint/dotfiles/.emacs.d/elpa && cd $(CURDIR)/entrypoint/dotfiles/.emacs.d/elpa && \
		find . \( -iname '*.elc' -o -iname '*.eln' \) -delete && \
		git add -A -f .
	@echo "Done: reinstalled packages, stripped *.elc/*.eln, staged elpa -- review and commit."


.PHONY: format
format: image ## Format with gofmt, then run go vet, staticcheck, revive, exhaustive and go test
	$(CONTAINER_CMD) run --rm $(PODMAN_RUN_FLAGS) \
		--entrypoint /bin/bash \
		$(FILES_TO_MOUNT) \
		$(CONTAINER_NAME) \
		/usr/local/bin/format.sh

.PHONY: check
check: image ## Gate: the same, but fail on a gofmt diff instead of rewriting
	$(CONTAINER_CMD) run --rm $(PODMAN_RUN_FLAGS) \
		--entrypoint /bin/bash \
		$(FILES_TO_MOUNT) \
		$(CONTAINER_NAME) \
		/usr/local/bin/format.sh --check

.PHONY: example
example: image ## Render the sample expression to ./output/ (uses the image's prebuilt binary)
	$(CONTAINER_CMD) run --rm $(PODMAN_RUN_FLAGS) \
		-v ./output:/output/:Z \
		$(CONTAINER_NAME) '$$ E = 5 + m*c^2 $$' 800 output.png

.PHONY: image-export
image-export: ## export the OCI image to a timestamped tar in the repo root
	$(CONTAINER_CMD) save $(CONTAINER_NAME) -o $(CONTAINER_NAME)-$(shell date +%m-%d-%Y_%H-%M-%S).tar

.PHONY: image-import
image-import: ## import an OCI image tar: make image-import FILE=foo.tar
	$(CONTAINER_CMD) load -i $(FILE)

# Lists each target whose line carries a "## description" comment, such as
# "image: ## Build the image". The pattern matches a target name (letters, digits,
# "_", "-") and a colon, then "## " and the text; awk splits each match at
# ":...## " into the name and the description.
.PHONY: help
help:
	@grep --extended-regexp '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
