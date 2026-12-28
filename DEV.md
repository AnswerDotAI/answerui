# AnswerUI source

The notebooks in `ship/` own the CSS and Python components. The first five derive the palette, typography, layout, controls and interactions. The following notebooks add the FastHTML registry, browser adapter, previews and Python constructors. Read them in sidebar order.

A `#| layer components` cell contains CSS rules for the components layer. `ship-export` groups these cells by `answerui.registry.LAYERS`, keeping notebook and cell order within each layer. It adds the `@layer` and `@scope` wrappers. The palette notebook writes `ship/palette.css` after fitting the colour ladders. `#| layer tokens palette.css` includes that file without repeating the calculations.

The authored vanilla modules live in `answerui/assets/`. The behaviors notebook exports `#| asset browser.js` cells to that same directory. FastHTML includes `browser.js` automatically. Plain HTML apps can import `@answerdotai/answerui/browser.js`. Svelte components mount the individual controllers through their own lifecycle instead.

Run `npm run build` to export the styles and Python modules using fastship from your Python environment. `answerui/assets/` is the asset directory for the Python and npm distributions. The npm package `@answerdotai/answerui` contains CSS, optional fonts, dependency-free browser modules and Svelte 5 wrappers in `svelte/` (`@answerdotai/answerui/svelte`). The Python distribution `answerui-py` contains those assets, FastHTML constructors and the app registry. The Swift package in `Package.swift` and `swift/` exposes `FastTags` and `AnswerUI`; `ship-export` also writes `styles.css` and pre-inlined `browser.js` into `swift/Sources/AnswerUI/Resources/` alongside `idiomorph.min.js`. No JavaScript bundler is needed to build the library.

Shared styles use the cascade layers `reset`, `tokens`, `base`, `layout`, `components`, `app` and `utilities`. Python app rules normally use `app`. Direct foundation rules stay inside `@scope (:root, [ui]) to ([unstyle])`; opaque widgets can stop the skin with `[unstyle]`. In a rule for every element, write `:where(:scope, *)::before`, not `::before`. Inside `@scope`, a bare `::before` means a descendant of the scope, so Chrome searches every element's ancestors for it, which slows down drawing long pages. Components own padding; layout containers own gaps.

The HTML lessons use `answerui.preview.preview` to show a markup string in an isolated frame with the built stylesheet. The Python lessons use `demo(page)` with the registry's current app rules and browser adapter. Both keep readable markup in saved notebook outputs rather than repeated copies of the stylesheet. Run `ship-test` on changed notebooks and `ship-readme` after updating `ship/index.ipynb`.

In a fastws workspace, include `AnswerDotAI/answerui[dev]` in the repo list. `ws-sync` installs the Python development dependencies, links the npm package and exports its assets before building dependent apps. Consumers declare an ordinary `@answerdotai/answerui` dependency without sibling paths or aliases. Outside the workspace, use the published package or a built package artifact.

## Formatting HTML builders

Format Python HTML-builder calls in notebooks and examples using width-driven line breaks and Lisp-style closing parentheses:

1. Keep a call on one line when the full line (including indentation and any attached closing parentheses) fits within 90-100 characters and has no multi-line argument.
2. When a call exceeds that width or contains a multi-line argument, break after `(` with 4-space indentation and put each positional child on its own line.
3. Group trailing keyword attributes together on one line after the last positional child. Wrap the attributes only when they exceed the line width.
4. Never put `)` on a line by itself. Omit trailing commas and attach all closing parentheses to the end of the last argument line (`))))`).

```python
page = Card(
    Stack(
        H2('Profile'),
        Field('Name', Input(name='name', id='profile-name')),
        Cluster(Btn('Save'), Btn('Cancel', variant='secondary'))))
```

```python
Form(
    Field('Email', Input(type='email', name='email')),
    Btn('Sign in', type='submit'),
    hx_post=signin, stack=True)
```

To keep attributes at the top of a container instead of at the end, pass them in a first call and chain the children onto the returned `FT` element (`Div(attrs...)(children...)`). Format the children call with the same rules:

```python
Div(id='profile', stack=True)(
    H2('Profile'),
    Field('Name', Input(name='name', id='profile-name')),
    Cluster(Btn('Save'), Btn('Cancel', variant='secondary')))
```

## Release

Fastship keeps `project.version` in `pyproject.toml` in sync with the npm version in `package.json`. `ship-release` tags the current version. The tag workflow exports the assets, publishes `@answerdotai/answerui` to npm and `answerui-py` to PyPI, and creates the GitHub release; SwiftPM resolves the Swift package directly from those same `v*` GitHub tags. Fastship advances both version files for the next release.

Before the first npm release, publish the reviewed package once with normal authenticated `npm publish`, then configure npm's trusted publisher for owner `AnswerDotAI`, repository `answerui` and workflow `ci.yml`, with **Allow npm publish** selected. Configure PyPI trusted publishing for `answerui-py` with the same repository and workflow. The workflow uses no registry tokens or GitHub environment. Advance both version files with `ship-bump` before the first tag-driven release when that bootstrap npm version already exists.
