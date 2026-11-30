# Entry point for common blog tasks. Run `make` for the list.

LIVE_URL := https://siteks.github.io/

.DEFAULT_GOAL := help
.PHONY: help serve preview build clean new theme-init theme-update live

help: ## Show this list
	@awk 'BEGIN {FS = ":.*## "} /^[a-z-]+:.*## / {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

serve: ## Serve locally with drafts and future posts, open the browser, live-reload
	hugo server --buildDrafts --buildFuture --openBrowser --navigateToChanged

preview: ## Serve locally exactly as it will be published (no drafts)
	hugo server --environment production --openBrowser

build: ## Production build into ./public, as CI does
	hugo --gc --minify

clean: ## Remove build output
	rm -rf public resources .hugo_build.lock

new: ## Create a draft post: make new name=my-post-slug
	@test -n "$(name)" || { echo "usage: make new name=my-post-slug"; exit 1; }
	hugo new content posts/$(name).md

theme-init: ## Fetch the PaperMod submodule (after a fresh clone)
	git submodule update --init --recursive

theme-update: ## Move PaperMod to its latest upstream commit
	git submodule update --remote --merge themes/PaperMod

live: ## Open the published site
	open $(LIVE_URL)
