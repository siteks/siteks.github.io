# Retrofuture Fab blog

Hugo site using the PaperMod theme, published to GitHub Pages at https://siteks.github.io/ (repo `siteks/siteks.github.io`, a user site, so it is served from the domain root).

## Commands

Use the Makefile; `make` lists the targets.

- `make serve`: local server with drafts, opens a browser, live-reloads
- `make preview`: local server without drafts, i.e. what will be published
- `make build`: production build into `public/`
- `make new name=some-slug`: new draft post in `content/posts/`
- `make theme-init` / `make theme-update`: fetch / update the PaperMod submodule

## Deployment

Pushing to `main` deploys: `.github/workflows/hugo.yaml` builds with Hugo and publishes to Pages. There is no staging step, so do not push or commit unless asked.

The Hugo version is pinned in the workflow (`HUGO_VERSION`). Keep it in step with the local `hugo version`, since PaperMod needs a recent Hugo.

## Layout

- `hugo.toml`: all site configuration, including PaperMod options under `[params]` and the top menu under `[[menu.main]]`
- `content/posts/*.md`: posts, with TOML front matter (`+++`)
- `images/`: post images. Mounted as `static/images` in `hugo.toml`, so reference them as `/images/name.jpg`
- `themes/PaperMod`: git submodule. Never edit it. To change a template, copy the file to the same path under `layouts/` and edit the copy; for CSS, add `assets/css/extended/*.css`
- `public/`, `resources/`: build output, gitignored

## Things to know

- Posts with `draft = true` appear under `make serve` but are not published. A post goes live when it has `draft = false`, a date that is not in the future, and is pushed to `main`.
- The home page is PaperMod's default: the `homeInfoParams` intro block from `hugo.toml`, then the list of posts, newest first.
- `params.comments = true` only renders something if `layouts/_partials/comments.html` exists; PaperMod ships it empty.
