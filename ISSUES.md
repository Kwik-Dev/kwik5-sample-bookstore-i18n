# Known issues

## i18n-1 — the library page renders almost blank in the Simulator

**Status:** open, not reproduced in the single-language sample (`kwik5-sample-bookstore`).

**What you see.** `kwik run` on this project reaches `libraryEn` (`libraryEn.lua onInit` in
`.kwik/logs/simulator.log`), the store initialises (`-------bookstore init -------------`,
`MainMap.ThumbnailDisplayed`), and there is **no Lua error** — but the page draws as a blank white
sheet with one stray cyan block in the top-left corner. The library's grid, the `book01_en` /
`book01_jp` thumbnails, the purchase/restore plates and the status line are all missing, though
`kwik layer list --book bookTOC` and `kwik asset check bookTOC` report them present.

**What is intact.**

- `Photoshop/bookTOC/{libraryEn,libraryJP,dialogEn,dialogJP}.psd` and the four
  `Photoshop/{book01en,book01jp,book02en,book02jp}` page PSDs.
- `Solar2D/App/bookTOC/{libraryEn,libraryJP,dialogEn,dialogJP}.lua` page models, each listing its
  layers and `page = { "bookstore" }`.
- `components/<page>/layers/*.lua` (one per PSD layer, `layerProps` in PSD pixels) and
  `assets/images/<page>/<layer>.png|@2x|@4x`.
- `BookServer/bookshop/{book01en,book01jp,book02en,book02jp}` — packed and served fine.

**What was ruled out.**

- Not the status layer: the same blank page renders with and without the `statusTxt` layer, which
  was removed again.
- Not the assets: the files exist at the sizes the layers declare (480×320 / 960×640 / 1920×1280).
- Not the page model: it lists every layer file that exists on disk.
- Not an error: nothing is raised, and `config.lua` matches the single-language sample (480×320,
  `@2x`/`@4x`).

**Where to look next.** The same *class* of problem appeared in the single-language sample while
adding a runtime overlay: objects created from the page adapter did not appear in the editor preview
at all while rectangles did, and the page itself is drawn into the top-left of the editor canvas
rather than filling it. So the suspicion is the transform between PSD pixels, the page's scene group
and the editor preview — the layer `x`/`y` are centres in PSD pixels, and `kwikGlobal.scale` /
`getContentNormalizedPosition` decide where they land. First experiment to run: load `libraryEn`
alone with a single `bg` layer and print each created object's `obj.x`, `obj.y`, `obj.width`,
`obj.height` next to `layerProps`, and compare with the same run in `kwik5-sample-bookstore` (where
the grid does draw).

## i18n-1 — what the 2026-12-14 session established

**Resolved: it was the editor scale, not the page geometry.**

`Solar2D/main.lua` set `scale = 1` in its development `env.props`, where
`kwik5-sample-bookstore` sets `scale = 2`. The pages compose into 1920x1280 PSD pixels, i.e. 480x320
content, so with `scale = 1` the whole page was drawn at half size in the middle of the editor
window — and in the 590x960 portrait window the previous session was looking at (see the skin note
below), it was drawn at half size *and* clipped, which is the "white sheet with one cyan block". It
is `scale = 2` here now, and the page renders as `libraryEn.psd` designs it: the four book covers,
their `New` banners, the `dummy` block with Saving../Saved/Purchase/Download, and `Restore` at the
top right.

The geometry was never at fault. A probe on both projects printed the objects the layer class
creates for the same plate (457x227 PSD px at 431.5, 226.5):

```
kwik5-sample-bookstore      bg 480x320 @ (480,320)   bookFreeIcon 114.25x56.75 @ (347.875,216.625)
kwik5-sample-bookstore-i18n bg 480x320 @ (480,320)   book01_en    114.25x56.75 @ (347.875,216.625)
```

Identical, and correct: 457 / 4 = 114.25 content px, and the position is the PSD centre / 4 plus the
half-window offset that centres the page. So `setProps` normalises fine (`M.width`/`M.x` are nil
afterwards because the normalised values live on the instance, not on the module table), and the
single-language and versioned projects use the same exporter output after all.

Two things still look different from the PSD in the running app, and both are the preview, not the
page: the `New` banners render washed out (they are `pixel` layers whose plate is a pale green
shape), and the store positions the Saving../Saved/Purchase/Download plates itself, so they do not
sit exactly where the mock drew them inside `dummy`.

**Editor window, for the record:** the two installed Kwik skins are mislabelled —
`kwikEditorLandscape` (declares 590x960) opens as the **960x590 landscape** window, while
`kwikEditorLandscape960x590` opens as a **590x960 portrait** window that crops a 480x320 page. The
Simulator remembers the skin in `defaults read com.coronalabs.Corona_Simulator skin` and ignores
`-skin` afterwards. Use `kwikEditorLandscape`, or install the sample's 960x640 skin
(`kwik script run --script Scripts/editor_skin.py editor_skin` in `kwik5-sample-bookstore`).

**Workaround.** `kwik5-sample-bookstore` — same store, one language — renders correctly; use it
until this is fixed.

## i18n-2 (general) — `dynamictext` layer text does not draw in the editor preview

**Status:** open. Found while building the table view in `kwik5-sample-bookstore`, so it is not
specific to this project.

A layer added with `kwik layer add <name> --class dynamictext` creates two files: the plate
(`layers/<name>.lua`, a shape) and the class (`layers/<name>_dynamictext.lua`). The class reads its
string from the page variable named in `properties.variable`
(`layer_dynamictext:create` → `UI:getVariable(props.variable)`), and the page component supplies it
in `init()`, which runs before the layers are created. With all of that in place:

- the variables are set (checked: the component's `init` runs and `UI.variables` holds the values),
- the plates exist on the scene group (`sceneGroup[name] ~= nil` for every cell),
- no Lua error is raised,

and yet nothing is drawn: a table page with 22 such layers renders as a blank sheet with only its
`bg` layer. The library page's own `statusTxt` (same class) *did* render its line in
`kwik5-sample-bookstore`, so the failure is not universal — something about the page/scale/state in
which the classes are created decides it. That is the same shape as `i18n-1`.

**Suspicion.** `layer_dynamictext:create` positions the text from `sceneGroup[layerName]`
(`targetObj.x/.y`) and creates a *separate* `display.newText`, so its position depends on the plate
having been created first and on the group transform. Both issues point at the transform between
the page's layer coordinates and what the editor preview shows.

**Consequence.** Until this is fixed, do not build UI out of `dynamictext` layers; image layers
(what the store itself uses for its buttons and thumbnails) render reliably.
