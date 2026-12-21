# UI

Two layers share one appearance:

- **HTML/CSS contract:** named attributes select reusable skins. Import `@answerdotai/answerui/styles.css` once; it does not require JavaScript.
- **Svelte wrappers:** components from `index.js` emit that same markup, adding snippets and bindable state. Native dialogs and popovers handle overlays. AnswerUI shares fit, positioning, tabs and keyboard traversal in the wide action toolbar. Tooltips use CSS.

Unmarked native controls, tables, details and dialogs do not receive component skins. The neutral reset only clears document-block margins, uses border-box sizing and makes control fonts inherit. It does not change unmarked control appearance, padding, borders or focus indicators. Headings retain native size/weight semantics. Containers own outer spacing; components own their internal padding.

```html
<section ui ui-theme="dark" style="--hue: 260">
  <article card stack>
    <label for="name">Name</label>
    <input input id="name" autocomplete="name">
    <div cluster>
      <button btn type="button">Save</button>
      <a btn href="/" btn-variant="secondary">Cancel</a>
      <span badge ui-tone="success">Ready</span>
      <button type="button">Native button</button>
    </div>
  </article>
</section>
```

## Named skins

Namespaced options belong to their named skin. Native and ARIA attributes remain the source of standard state. `ui-theme` and `ui-tone` are shared theme operations, documented below rather than repeated for every component.

| HTML/CSS contract | Svelte wrapper | Options / parts |
|---|---|---|
| `[ui]` container | Theme | `ui-theme`; CSS theme variables |
| `[stack]`, `[cluster]`, `[grid]`, `[flow]` | Stack, Cluster, Grid, Flow | `--gap`, `--grid-min`, `--flow-space`; Cluster also `--cluster-wrap`, `--cluster-justify`, `--cluster-align` |
| `[app-viewport]` | `<main app-viewport {@attach mountViewport}>` | Tracks the unzoomed visual viewport (`--app-height`, `--app-top`). The keyboard estimate only sets `data-keyboard-open` to collapse `--safe-bottom`. |
| `[card][stack]` | Card | `[card]` alone leaves layout to its parent |
| `[inset]` | Inset | Left-bordered panel for conditional form fields or inset callout text |
| `[badge]` | Badge | `badge-variant="secondary"` |
| `[avatar]` on image or fallback span | Avatar | `--avatar-size`; wrapper owns initials/image fallback |
| `[prose]` | Prose | `prose-size="sm|lg|xl|2xl"`; `--prose-scale`, `--prose-font-scale`, `--prose-leading`, `--prose-measure` |
| `[table]` inside `[table-frame]` | Table | `[num]` on numeric headers/cells; frame is a named, focusable scroll region |
| `dl[summary-list]` | SummaryList | Hairline-divided `> div` rows of `dt` + `dd` (+ optional trailing action); adapts via container query |
| `[alert]` | Alert | Wrapper owns optional dismissal; caller chooses announcement role; links inherit `--v2` contrast |
| `progress[progress]` | Progress | Native `value`/`max`; omit value for indeterminate progress |
| `[spinner]`, `[skeleton]` | Spinner, Skeleton | Visible spinner label; decorative skeleton |
| `[navbar]` | NavBar | `navbar-align`; boolean `navbar-sticky`, `navbar-vivid`, `navbar-collapse`; `[navbar-row]`, `[navbar-brand]`, `[navbar-end]`, `[navbar-toggle]` |
| `[btn]` on button or link | Button, ButtonLink, IconButton | `btn-variant="primary|secondary|quiet|editable"`, `btn-size="sm|md|lg"`, boolean `btn-icon`; coarse pointers enforce `--touch-target` (`2.75rem`, `2.25rem` on `sm`, `0px` in inset groups) |
| `input[input]`, `textarea[textarea]`, `select[select]` | Input, Textarea, Select | Native value, validation and disabled state; boolean `chars` + `--ui-chars` for expected character width |
| `input[checkbox]`, `input[radio]`, `input[switch]`, `input[range]` | Checkbox, Radio, Switch, Range | Native type/role/state; `--ui-range-fill` for a filled custom track |
| `[field]` | Field | Boolean `field-inline`; `[field-control]` |
| `fieldset[fieldset]` | Fieldset | Native `legend` |
| `[group]`, `[affix]` | Group, ControlGroup, Affix | Joined controls and static prefixes/suffixes; `group-variant="inset"`; Group and ControlGroup share one component |
| `[toolbar]` | Toolbar | Unadorned, spaced action row with a named group role |
| `[responsive-toolbar]` on `[toolbar]` | ResponsiveToolbar | `[toolbar-actions]`, `[toolbar-group]`, `[toolbar-menu]`; switches to menus when the actions do not fit |
| `[responsive-layout]` | — | Named `ui-layout` container; `.ui-wide-only` / `.ui-compact-only` hide presentations below/above 48rem |
| `[breadcrumb]` | Breadcrumb | `items: {label, href}[]`, `collapseLabel`; last item is current, compact ancestor menu uses full labels/links |
| `dialog[dialog]` | Dialog | `dialog-side="center|start|end|bottom"`, boolean `dialog-sheet` (responsive bottom sheet `<40rem`), `--dialog-size`, `--drawer-size`; native modal focus, backdrop, and `closedby` fallback via `mountDialog` |
| `[popup][popover]` | Popover | Native trigger and light dismissal; positioning follows the available viewport |
| `[dropdown][popover]`, `[menu-item]` | DropdownMenu, MenuItem | Native links/buttons; `aria-pressed` for toggle buttons; native `details[option-group]` for nested choices |
| `[tooltip]` containing `[role=tooltip]` | Tooltip | CSS hover/focus description; trigger retains its own accessible name |
| `[tabs]` | Tabs | `tabs-orientation`; `[tablist]`, `[tab]`, `[tabpanel]` |
| `[accordion]`, `details[disclosure]` | Accordion, Disclosure | Native details/summary and open state |
| `[toast]`, `[toaster]` | Toast, Toaster | `toaster-position`; `--toast-duration` |

Inside `[prose]`, native headings, links, paragraphs, lists, code, keyboard hints, media, dividers and tables use typography folded in from typrose. Prose tables wrap and scroll, with ordinary sentence-case headings; they do not inherit the application `[table]` skin. A bare table or `hr` elsewhere stays neutral; `.ui-divider` opts into a divider. Other utility classes are `.ui-icon`, `.ui-hidden` and `.ui-visually-hidden`.

Prose defaults to a 1.45 line height and 65ch text measure; notebook and chat messages use a compact 1.3 line height and the available width. `--prose-font-scale` scales the font relative to 1rem; `--prose-scale` controls vertical spacing in ems independently of the UI layout spacing. For example `<Prose size="sm">` selects .875 and .7 respectively, as does `[prose][prose-size="sm"]`. Tight lists follow introductory paragraphs closely; loose lists preserve their paragraph structure. Code blocks use Solveit's compact padding and 1.25 line height.

## Small layout utilities

`p-*`, `px-*`, `py-*` and `gap-*` support steps 1–4 from the existing spacing ladder, not a second scale:

| Step | Existing token | Fraction of `--space` |
|---|---|---|
| 1 | `--space-3` | ¼ |
| 2 | `--space-2` | ½ |
| 3 | `--space-1` | ¾ |
| 4 | `--space` | 1 |

`p` sets padding, `px` sets inline padding and `py` sets block padding. `gap` sets CSS `gap` on the parent flex/grid container: space between children, including wrapped rows, with no outer spacing or child-margin adjustments.

Layout helpers are `flex`, `flex-col`, `flex-wrap`, `items-center`, `justify-between`, `justify-end`, `flex-1`, `flex-none` and `min-w-0`. For example `<div class="flex flex-wrap items-center gap-2">…</div>`. They use ordinary CSS and respect the same `[unstyle]` scope boundary. Use them for plain application layout; keep meaningful skins such as `toolbar`/ControlGroup for actual controls and leave bespoke geometry in application CSS.

## Shared themes and boundaries

`ui-theme="light|dark"` forces a scheme. Theme's `mode="system"` omits the attribute and keeps the inherited scheme; the document default follows the browser. `ui-tone="accent|neutral|danger|warning|success|info"` is a universal palette operation on any subtree, independent of component identity. Accent inherits the current hue; semantic tones use `--hue-danger`, `--hue-warning`, `--hue-success` and `--hue-info`; neutral uses the neutral ladder. Svelte `mode` and `tone` props emit these shared attributes.

Theme props `hue`, `space`, `text`, `radius` and `relief` set `--hue`, `--space`, `--text`, `--radius` and `--relief`. These CSS variables work directly in plain HTML. Local spacing/text/radius scales rederive from them. `--face` and `--relief` determine bevels and shadows; `--relief: 0` makes surfaces flat. `--motion` and `--ease` control transitions; reduced-motion preference disables shared motion. `--safe-top`, `--safe-bottom`, `--safe-inline-start` and `--safe-inline-end` expose device safe-area insets (swapping inline edges under `:dir(rtl)`), and `--viewport-height` resolves `100dvh` (`100vh` on iOS standalone PWAs). Palette values and their OKLCH calculations are unchanged.

`ui-tone` also marks an arbitrary application hue context; its value need not be a registered semantic tone. For example `<button btn ui-tone="code" style="--hue:252">Run</button>` uses the existing palette at the app's code hue. The application owns category names and hue mappings. Put the context only on the control or area meant to change, not an entire message when its selection accent should stay independent.

Svelte's `tone` is a convenience prop only on wrappers that declare it, such as Button, Badge, Theme and MenuItem. Use `<Button tone="code" style="--hue:252">Run</Button>` there; an explicit `ui-tone` can otherwise be overwritten by the wrapper's tone default. Wrappers without a `tone` prop, such as Input, forward the native `ui-tone` attribute: `<Input ui-tone="warning" />`. A plain `tone="warning"` on Input is not a palette operation.

The neutral ladder is `--n-3` page, `--n-2` surface, `--n-1` border, `--n` disabled, `--n1` muted and `--n2` text. The accent ladder is `--v-3` wash, `--v-2` selected wash/border, `--v-1` focus, `--v` solid, `--v1` hover and `--v2` strong text. Ordinary role aliases are `--color-text`, `--color-muted`, `--color-background`, `--color-surface`, `--color-border`, `--color-accent` and `--color-on-accent`; these follow local themes and tones. Solid accents use `--n-3` for labels.

All direct rules, including reset, prose and utilities, use native `@scope (:root, [ui]) to ([unstyle])`; native `@scope` support is required. Put `[unstyle]` on an opaque widget boundary, including its popup host. Inherited theme variables remain available. An ordinary `[ui]` container can restart styling for descendants, such as `<span ui><span badge>Running</span></span>`; `[ui]` is not a skin to combine with a primitive on its own scope root. Native top-layer overlays stay in their Theme's DOM and inherit its tokens. The native `hidden` attribute remains effective, except `hidden="until-found"`.

## Svelte behavior

Wrappers translate props to the contract above rather than introducing a second appearance API. `Stack`, `Cluster`, `Grid`, `Flow`, `Card` and `Prose` preserve semantic `as`, forwarded attributes/classes/styles/callbacks and their existing snippets. Layout `gap` and Grid `minWidth` accept CSS lengths/token references.

Cluster adds `wrap` (default true), `justify` (default `start`) and `align` (default `center`). The latter two are ordinary CSS values, e.g. `<Cluster justify="end" align="baseline" wrap={false}>`. Toolbar is a spaced action row; ControlGroup joins adjacent control borders. Group remains an alias for ControlGroup, not another wrapper.

```svelte
<script>
  import {Theme, Card, Field, Input, Button} from '@answerdotai/answerui/svelte';
  let name = $state('');
</script>

<Theme hue={260} space=".875rem" text=".9375rem" radius=".375rem">
  <Card as="section">
    <h2>Profile</h2>
    <Field label="Name" hint="Shown to your collaborators.">
      {#snippet children(field)}<Input {...field} bind:value={name} />{/snippet}
    </Field>
    <Button disabled={!name}>Save</Button>
  </Card>
</Theme>
```

Field's snippet supplies `{id, 'aria-describedby', 'aria-invalid'}` for a native marked control or wrapper. The application owns validation and inline-edit state. Controls retain `bind:value`, `bind:checked`, `bind:ref` (`Input`, `Textarea`, `Select`, `Button`, `Dialog`, `Toolbar`), and Checkbox's indeterminate binding. Button defaults to `type="button"`; a raw HTML button retains the native submit default. `busy` emits `aria-busy`; IconButton requires an accessible label.

NavBar retains brand/end snippets, native current-page links and bindable open state. Its disclosure appears when its actual links and controls cannot fit. Dialog, Popover, DropdownMenu and Tooltip pass trigger props to spread onto a native control or Button.

Dialog opens a centred modal with a visible close button. Set `side="start"` or `side="end"` for a drawer, `side="bottom"` for a bottom sheet, or `sheet` to switch from a centred modal to a sheet below `40rem`. In every layout, Escape closes the modal by default. Set `closedby="any"` to allow backdrop clicks as well, or `closedby="none"` to require an explicit close action. Dialog resets `--touch-target` so compact toolbar sizing stops at the dialog boundary.

Popover and DropdownMenu use native Escape and light dismissal. Tooltips show on hover (only on hover-capable pointers) or keyboard focus without a JavaScript lifecycle or Escape handling. Tabs, Accordion and Disclosure retain their selection/open APIs. Toaster retains `bind:items` with `id`, `message`, optional `title`, `tone` and `duration`; application state owns notifications. Color alone adds no announcement role.

ResponsiveToolbar takes `label`, `groups` and `onaction(id, value)`. Each group has `label`, optional Lucide `icon` and `actions`. Wide groups show icon buttons separated by thin dividers; narrow groups each have one icon menu, defaulting to a hamburger. Allocate its width with the parent layout; it has no surface or padding of its own. Application commands and shortcuts stay outside the component.

ActionMenu exposes the same command actions as a standalone menu: `label`, optional `icon`, `actions` and `onaction(id, value)`. Adjacent `group` values add separators. Its choice rows are shared with ResponsiveToolbar through MenuChoices; choices may have a native `href`, `target` and `download` instead of a command value. Leaf actions remain commands in both presentations. Dropdown menus close when a responsive layout hides their trigger.

Use `responsive-layout` for unrelated compact/wide application layout. Breadcrumb has its own fit boundary: full ancestor links while they fit, otherwise one folder-tree menu, with the current item and the optional rename action always present. The application supplies the labels and paths.

Each action has `id`, `label` and a Lucide `icon`; optional `shortcut`, `disabled`, `pressed`, `tone` and `group` control presentation. Different adjacent action groups get a separator. An action's `choices` contain `value`, `label` and optional `shortcut`, `disabled`, `pressed`. They use an ordinary popup when wide, or a native details group inside the scope dropdown when narrow. Both call `onaction` with the action id and chosen value. ActionMenu also accepts child content for ordinary controls and labelled link groups.

MenuItem's optional `checked` boolean renders a toggle button with `aria-pressed`. The caller owns that state and updates it through `onSelect`. Dropdown contents use ordinary Tab order, not application-menu arrow navigation. The wide responsive toolbar uses one Tab stop and Left/Right, Home/End navigation.

Tabs supports horizontal/vertical orientation, disabled tabs and automatic/manual activation. The shared controller maintains tab/panel relationships and roving focus. In manual mode Enter or Space selects the focused tab. Popover's `hover` option opens on mouse hover, ArrowDown or a touch tap while leaving the trigger's click action independent.
