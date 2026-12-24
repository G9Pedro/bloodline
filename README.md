<img src="assets/icon.svg" width="64" height="64" alt="">

# bloodline

Fast docs sites from plain Markdown, written in [Blood](https://github.com/anomalyco/blood).
One binary, no Node, no config language. Pages are static HTML that read well with scripts
off. One small script adds search, instant page changes, tabs, copy buttons, image zoom and the
theme toggle. The liquid in "On this page" is Blood as well, compiled to WebAssembly.

```sh
bloodline dev            # serve on 127.0.0.1:3000, rebuild and reload on save
bloodline check          # broken links, anchors, files, includes; exit 1 on errors
bloodline build --out _site
```

Each command takes `--root DIR`. Without it, bloodline uses the current folder if it holds
`bloodline.md`, else `docs`. `dev` takes `--port`.

## A docs folder

```
docs/
  bloodline.md           settings and sidebar
  index.md               /docs/
  start/install.md       /docs/start/install/
  start/index.md         /docs/start/
  img/shot.png           copied as is
```

Files and folders starting with `.` or `_` are skipped, so drafts and partials stay out.

`bloodline.md` holds the settings in frontmatter and the sidebar in its body:

```md
---
title: Marrow
description: Minecraft mods in Blood.
url: https://marrowmc.com
base: /docs/
repo: https://github.com/MarrowMC/marrow
edit: https://github.com/MarrowMC/marrow/edit/main/site/content/docs/
accent: #e5484d
src: ../..
link: API | /api/
css: /fonts/fonts.css
image: /media/card.png
public: ../public
---

- [Welcome](index.md)

## Start

- [Install](start/install.md)
  - [Windows](start/windows.md)
- [Changelog](changelog.md)
```

`## Group` starts a sidebar group. Indent two spaces per level to nest. A folder entry opens
when it holds the current page.

`url` turns on canonical links, the sitemap and the feed. `image` is the link preview for pages
without a picture. `public` is the folder the rest of the site is served from, so `/media/a.png`
can be measured, checked and shown by `dev`. `lang` sets the page language (`en`).

## Pages

A page is Markdown (GFM) with `title` and `description` frontmatter. The first `# Heading` is
the title if there is no `title`. The description is the lead line, the meta description,
the search summary and the `llms.txt` entry, so `check` warns when it is missing.

- Links between pages are relative `.md` paths: `[Install](start/install.md#path)`. They
  become page URLs, and `check` fails when the page or the heading is missing.
- `## Heading {#id}` sets a heading id. Ids are otherwise slugs of the text.
- GitHub alerts are callouts: `> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`,
  `[!CAUTION]`, with an optional title after the marker.

### Images and clips

```md
![The kiln, lit](kiln.webp "Heat spreads from the core.")
```

An image on its own line is a figure: the title is its caption, and a click enlarges it. Sizes
are read from the file, so text never jumps. The first image loads at once, the rest as they come
near. `check` fails on a missing file and warns about a missing alt text.

- `.mp4`, `.webm` and `.mov` are silent looping clips that play while in view. If
  `NAME-poster.webp` (or `.jpg`, `.png`) sits beside one, it is the still, and the clip
  is not fetched until it is seen.
- If `NAME-depth.webp` (or `.png`) sits beside a picture, it is its depth map: gray, with near
  things bright. Blood that gets on the picture then goes into it: it lands on what is there,
  runs off it and fills the scene. A model such as Depth Anything makes one, and a few KB at 512
  pixels wide is plenty.
- Images inside `:::compare` stand side by side, captioned by their alt text.
- In `:::cards`, put the picture before the link: `- ![](kiln.webp) [Kiln](kiln.md)`.

### Changelog

`layout: changelog` turns a page into a dated log. Each `## 2026-12-23 Title` heading starts an
entry, newest first. The page also gets an Atom feed at `slug/feed.xml`.

### Code

````md
```java title="Registry.java" label=Before {2,4-5}
...
```
````

Code is highlighted at build time. `{2,4-5}` marks lines. `title` captions the block and
`label` tags it. Blocks over 32 lines fold behind a "Show all" button.

**Docs compiled from the code.** `src=` fills a block from a file under `src`:

````md
```blood src=examples/ruby/src/main.blood#init
```
````

The fragment is `#L10-L24`, `#L10-24` or `#name` (the lines between `#region name` and
`#endregion`, in any comment syntax). Included code is dedented. `check` fails when the file,
lines or region are gone, so a refactor that breaks a page fails CI instead of the reader.

### Blocks

Seven blocks, each `:::name` to `:::`, nestable:

| Block | Does |
|---|---|
| `:::tabs` | code blocks as tabs, named by `label` |
| `:::compare` | code blocks as tabs, with a button to see them side by side, or images side by side |
| `:::steps` | a numbered list as steps |
| `:::files` | a nested list as a file tree |
| `:::cards` | a list of links as cards; text after a link describes it |
| `:::details Summary` | a collapsed section |
| `:::filter Placeholder` | a search box that filters the table or list inside |

## Output

`build` writes, under `--out`:

- `slug/index.html` for each page, with the sidebar, table of contents, and previous and next
  links. Links fetch their page on hover, so a click swaps it in at once.
- `slug.md` next to it: the page as Markdown with includes filled in. "Copy Markdown" uses it.
- `llms.txt` (every page and its summary, grouped like the sidebar) and `llms-full.txt`
  (every page in reading order).
- `search.json`, fetched the first time search opens (Ctrl K, Cmd K or `/`).
- `sitemap.xml`, and `robots.txt` when the docs are the whole site.
- `_bl/*.HASH.css` and `_bl/*.HASH.js`, safe to cache forever.
- Every other file in the docs folder, copied.

### Search engines

Every page has its own title, description, canonical URL and link preview, plus JSON-LD: the
article and its place in the sidebar. The preview is the page's `image`, else its first picture,
else the site's. `check` warns when two pages share a title. Serve the `.md` twins with
`X-Robots-Tag: noindex` so they do not compete with the pages.

## For agents

Docs facts come from the compiler, not from an agent: `src=` includes pull real code, and
`check` proves every link, anchor, file and include. Agents write prose and use:

- `bloodline check --json`: problems as `[{"file","line","fatal","msg"}]`.
- `bloodline find QUERY [--json]`: the site search, ranked, with a link to the section and an excerpt.
- `bloodline show`: every page with its description. `show PAGE` prints one as Markdown, includes
  filled in, and `show PAGE#section` only that section.
- `llms.txt`, `llms-full.txt` and the `.md` twin of every page on the live site.

Run `bloodline check` in CI next to the tests.

## Build

Needs Blood 0.0.19 and Clang 16+.

```sh
blood pkg fetch
blood test
blood build -o bloodline
```

`drip_wasm.blood` and `burst_wasm.blood` are built with Blood 0.0.19 and LLVM 21.1.8. With those,
`drip/build.sh` and `burst/build.sh` write the same files byte for byte.

The code is small on purpose, one job per file:

| File | Job |
|---|---|
| `main` | the CLI |
| `site`, `front`, `include` | load a folder, its frontmatter and its `src=` code |
| `page`, `code`, `text` | render Markdown, highlight code, slugs and escapes |
| `theme`, `style`, `script` | the HTML, CSS and page script |
| `picture`, `seo` | image sizes; link previews, JSON-LD and the sitemap |
| `drip/`, `drip_wasm` | the liquid, and its WebAssembly (`drip/build.sh` rebuilds it) |
| `burst/`, `burst_wasm`, `burst_script` | what scrolling past the end of a page does: the blood, the inside of pictures (`room`) and the sound, their WebAssembly (`burst/build.sh` rebuilds it), and what draws and plays them |
| `build`, `feed`, `search` | the output files, the Atom feed and `find` |
| `check` | the problems `check` reports |
| `serve` | the dev server |

## License

[MIT](LICENSE)
