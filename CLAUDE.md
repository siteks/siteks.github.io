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
- `images/`: post images, shared across posts. Mounted as `assets/images` in `hugo.toml`; reference them as `/images/name.jpg`, in Markdown image syntax or the `figure` shortcode. Raw `<img>` tags and CSS cannot reach them, because only referenced images are published
- `layouts/_partials/image-src.html`: resolves image references and scales anything wider than `params.imageMaxWidth` (default 1440px) at build time. Used by the overridden image hook (`layouts/_markup/render-image.html`) and `figure` shortcode (`layouts/_shortcodes/figure.html`), which are otherwise copies of PaperMod's
- `themes/PaperMod`: git submodule. Never edit it. To change a template, copy the file to the same path under `layouts/` and edit the copy; for CSS, add `assets/css/extended/*.css`
- `public/`, `resources/`: build output, gitignored

## Things to know

- Posts with `draft = true` appear under `make serve` but are not published. A post goes live when it has `draft = false`, a date that is not in the future, and is pushed to `main`.
- The home page is PaperMod's default: the `homeInfoParams` intro block from `hugo.toml`, then the list of posts, newest first.
- `params.comments = true` only renders something if `layouts/_partials/comments.html` exists; PaperMod ships it empty.
