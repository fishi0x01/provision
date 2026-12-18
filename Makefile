.PHONY: help

help: ## Prints help for targets with comments
	@grep -E '^[a-zA-Z0-9._-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

install-dotfiles: ## Setup dotfile links
	./scripts/install/install-dotfiles.sh

delete-dotfiles: ## Remove dotfile links
	./scripts/delete/delete-dotfiles.sh

ansible-fedora: ## Run ansible playbook to provision localhost
	$(MAKE) -C ansible fedora

backup-home: ## Run restic backup for home machines
	restic -r $(shell pass fishi0x01/Backups/restic/home/repo-url) --verbose=2 backup \
      ~/Workspaces \
      ~/Documents \
      ~/Pictures \
      ~/Downloads \
      ~/Music \
	  ~/Backups \
      ~/provision \
      ~/.password-store 

restore-home: ## Run restic restore in-place for home machines. Do not overwrite if newer exists already.
	# https://restic.readthedocs.io/en/latest/050_restore.html#restoring-in-place
	restic -r $(shell pass fishi0x01/Backups/restic/home/repo-url) --verbose=2 restore latest --target / --overwrite if-newer

setup-secrets: ## Fetch private repos - requires home network (homegit) and GPG key for SSH
	mkdir -p ~/Workspaces/homegit/
	git clone ssh://git@192.168.178.171:2222/git/password-store.git ~/.password-store || true
	git clone ssh://git@192.168.178.171:2222/git/configs.git ~/Workspaces/homegit/configs || true
	git clone ssh://git@192.168.178.171:2222/git/cv.git ~/Workspaces/homegit/cv || true
	ln -sfn ${HOME}/Workspaces/homegit/configs/ssh ${HOME}/.ssh/config

test-fedora44: ## Test fedora44 setup in a docker container
	docker build -t test-fedora44:latest -f test/Dockerfile.fedora44 .

