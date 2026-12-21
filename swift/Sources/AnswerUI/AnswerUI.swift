import Foundation
@_exported import FastTags

public enum UITone: String, Sendable { case neutral, accent, info, success, warning, danger }
public enum UIThemeMode: String, Sendable { case system, light, dark }
public enum BtnVariant: String, Sendable { case primary, secondary, quiet, editable }
public enum UISize: String, Sendable { case sm, md, lg }
public enum DialogSide: String, Sendable { case center, start, end, bottom }
public enum ClusterJustify: String, Sendable { case start = "justify-start", center = "justify-center", between = "justify-between", end = "justify-end" }

public extension FT {
    func tone(_ value: UITone?) -> FT { attr("ui-tone", value?.rawValue) }
    func grow(_ on: Bool = true) -> FT { flag("grow", on) }
    func chars(_ n: Int?) -> FT { n.map { flag("chars").cssVar("--ui-chars", "\($0)") } ?? self }
    func action(_ cmd: String, _ params: [String: String] = [:]) -> FT {
        params.sorted(by: { $0.key < $1.key }).reduce(data("cmd", cmd)) { $0.data($1.key, $1.value) }
    }
    func preserveValue(_ on: Bool = true) -> FT { flag("data-preserve", on) }
    func clearOnSubmit(_ on: Bool = true) -> FT { flag("data-clear-on-submit", on) }
}

private func uiEl(
    _ tag: Tag, _ marker: String, vars: [(String, String?)] = [], tone: UITone? = nil,
    cls: String? = nil, _ attrs: Attrs = [:], _ kids: [HTMLNode] = [], _ build: (FT) -> FT = { $0 }
) -> FT {
    var e = FT(tag.name, [:], kids, void: tag.isVoid).flag(marker).tone(tone)
    for (k, v) in vars.reversed() { e = e.cssVar(k, v) }
    return build(e).cls(cls)(attrs)
}

private func controlEl(
    _ tag: Tag, _ marker: String, name: String?, chars: Int?, disabled: Bool,
    cls: String?, _ attrs: Attrs, _ kids: [HTMLNode] = [], _ build: (FT) -> FT = { $0 }
) -> FT {
    uiEl(tag, marker, cls: cls, attrs, kids) { e in
        let b = build(e.attr("name", name).chars(chars))
        return disabled ? b.flag("disabled") : b
    }
}

private func checkEl(
    _ marker: String, type: String, role: String? = nil, name: String?, checked: Bool,
    label: String?, disabled: Bool, cls: String?, _ attrs: Attrs, _ build: (FT) -> FT = { $0 }
) -> FT {
    uiEl(.input, marker, cls: cls, attrs) { e in
        var b = build(e.attr("type", type).attr("role", role).attr("name", name).aria("label", label))
        if checked { b = b.flag("checked") }
        if disabled { b = b.flag("disabled") }
        return b
    }
}

private func noticeEl(
    _ marker: String, tone: UITone?, dismissible: Bool, dismissAttrs: Attrs,
    cls: String?, _ attrs: Attrs, _ kids: [HTMLNode], _ build: (FT) -> FT = { $0 }
) -> FT {
    let body: [HTMLNode] = [
        .element(Stack { kids }),
        dismissible ? .element(IconBtn(Icon("x"), label: "Dismiss", variant: .quiet, size: .sm, dismissAttrs).flag("dismiss")) : nil,
    ].compactMap { $0 }
    return uiEl(.div, marker, tone: tone, cls: cls, attrs, body, build)
}

private func autoID(_ prefix: String = "aui") -> String { "\(prefix)-\(UUID().uuidString.prefix(8).lowercased())" }

private func jsString(_ s: String) -> String {
    let encoded = (try? JSONEncoder().encode(s)).flatMap { String(data: $0, encoding: .utf8) } ?? "\"\""
    return encoded
        .replacingOccurrences(of: "\u{2028}", with: "\\u2028")
        .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
}

// MARK: - Theme & Layout

public func Theme(
    as tag: Tag = Div, mode: UIThemeMode = .system, hue: Int? = nil, tone: UITone? = nil,
    space: String? = nil, text: String? = nil, radius: String? = nil, relief: String? = nil,
    cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]
) -> FT {
    uiEl(tag, "ui", vars: [
        ("--hue", hue.map { "\($0)" }), ("--space", space), ("--text", text), ("--radius", radius), ("--relief", relief),
    ], tone: tone, cls: cls, attrs, children()) { $0.attr("ui-theme", mode == .system ? nil : mode.rawValue) }
}

public func Stack(as tag: Tag = Div, gap: String? = nil, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(tag, "stack", vars: [("--gap", gap)], cls: cls, attrs, children())
}

public func Cluster(
    as tag: Tag = Div, gap: String? = nil, justify: ClusterJustify? = nil, wrap: Bool? = nil,
    cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]
) -> FT {
    uiEl(tag, "cluster", vars: [("--gap", gap)], cls: cls, attrs, children()) {
        $0.cls(justify?.rawValue, wrap == false ? "flex-nowrap" : nil)
    }
}

public func Grid(as tag: Tag = Div, gap: String? = nil, minWidth: String? = nil, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(tag, "grid", vars: [("--gap", gap), ("--grid-min", minWidth)], cls: cls, attrs, children())
}

public func Flow(as tag: Tag = Div, gap: String? = nil, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(tag, "flow", vars: [("--flow-space", gap)], cls: cls, attrs, children())
}

// MARK: - Controls

public func Btn(
    variant: BtnVariant = .primary, size: UISize? = nil, tone: UITone? = nil, href: String? = nil,
    type: String = "button", icon: Bool = false, busy: Bool = false, disabled: Bool = false,
    cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]
) -> FT {
    let kids = children()
    let body: [HTMLNode] = busy ? [.element(FT("span", [:], kids))] : kids
    return uiEl(href != nil ? .a : .button, "btn", tone: tone, cls: cls, attrs, body) { e in
        var b = e.attr("btn-variant", variant.rawValue).attr("btn-size", size == .md ? nil : size?.rawValue)
        if let href { b = b.attr("href", href) } else { b = b.attr("type", type) }
        if icon { b = b.flag("btn-icon") }
        if busy { b = b.aria("busy", "true") }
        if disabled { b = b.flag("disabled") }
        return b
    }
}

public func Btn(
    _ label: String, variant: BtnVariant = .primary, size: UISize? = nil, tone: UITone? = nil,
    href: String? = nil, type: String = "button", busy: Bool = false, disabled: Bool = false,
    cls: String? = nil, _ attrs: Attrs = [:]
) -> FT {
    Btn(variant: variant, size: size, tone: tone, href: href, type: type, busy: busy, disabled: disabled, cls: cls, attrs) { label }
}

public func IconBtn(
    _ icon: HTMLConvertible, label: String, variant: BtnVariant = .secondary, size: UISize? = nil,
    tone: UITone? = nil, disabled: Bool = false, busy: Bool = false, cls: String? = nil, _ attrs: Attrs = [:]
) -> FT {
    Btn(variant: variant, size: size, tone: tone, icon: true, busy: busy, disabled: disabled, cls: cls) { icon }
        .aria("label", label).attr("title", label)(attrs)
}

public func CopyBtn(
    _ label: String? = nil, copy: String? = nil, copyFor: String? = nil, copiedLabel: String = "Copied",
    variant: BtnVariant = .secondary, size: UISize? = nil, cmd: String? = nil, cls: String? = nil, _ attrs: Attrs = [:]
) -> FT {
    var base: Attrs = ["copy": AttrVal(copy), "copyfor": AttrVal(copyFor), "data-copy-cmd": AttrVal(cmd)]
    if label == nil && attrs.string("aria-label") == nil { base["aria-label"] = "Copy" }
    base.merge(attrs)
    return Btn(variant: variant, size: size, icon: label == nil, cls: cls, base) {
        Icon("copy", "check")
        if let label {
            Span(label, cls: "aui-copy-idle")
            Span(copiedLabel, cls: "aui-copy-done")
        }
    }
}

public func Input(
    type: String? = nil, name: String? = nil, value: String? = nil, placeholder: String? = nil,
    chars: Int? = nil, disabled: Bool = false, required: Bool = false, cls: String? = nil, _ attrs: Attrs = [:]
) -> FT {
    controlEl(.input, "input", name: name, chars: chars, disabled: disabled, cls: cls, attrs) { e in
        let b = e.attr("type", type).attr("value", value).attr("placeholder", placeholder)
        return required ? b.flag("required") : b
    }
}

public func Textarea(
    _ text: String = "", name: String? = nil, placeholder: String? = nil,
    chars: Int? = nil, disabled: Bool = false, cls: String? = nil, _ attrs: Attrs = [:]
) -> FT {
    controlEl(.textarea, "textarea", name: name, chars: chars, disabled: disabled, cls: cls, attrs, text.isEmpty ? [] : [.text(text)]) {
        $0.attr("placeholder", placeholder)
    }
}

public func Select(name: String? = nil, chars: Int? = nil, disabled: Bool = false, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ options: () -> [HTMLNode]) -> FT {
    controlEl(.select, "select", name: name, chars: chars, disabled: disabled, cls: cls, attrs, options())
}

public func Switch(name: String? = nil, checked: Bool = false, label: String? = nil, disabled: Bool = false, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    checkEl("switch", type: "checkbox", role: "switch", name: name, checked: checked, label: label, disabled: disabled, cls: cls, attrs)
}

public func Checkbox(name: String? = nil, checked: Bool = false, label: String? = nil, disabled: Bool = false, reveals: String? = nil, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    checkEl("checkbox", type: "checkbox", name: name, checked: checked, label: label, disabled: disabled, cls: cls, attrs) { $0.attr("reveals", reveals) }
}

public func Radio(name: String, value: String, checked: Bool = false, label: String? = nil, disabled: Bool = false, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    checkEl("radio", type: "radio", name: name, checked: checked, label: label, disabled: disabled, cls: cls, attrs) { $0.attr("value", value) }
}

public func RangeInput(name: String? = nil, value: String? = nil, min: String? = nil, max: String? = nil, label: String? = nil, disabled: Bool = false, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    uiEl(.input, "range", cls: cls, attrs) { e in
        let b = e.attr("type", "range").attr("name", name).attr("value", value).attr("min", min).attr("max", max).aria("label", label)
        return disabled ? b.flag("disabled") : b
    }
}

public func Group(inset: Bool = false, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.div, "group", cls: cls, attrs, children()) { $0.attr("group-variant", inset ? "inset" : nil) }
}

public func Affix(_ text: String, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    uiEl(.span, "affix", cls: cls, attrs, text.isEmpty ? [] : [.text(text)])
}
public func Affix(cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.span, "affix", cls: cls, attrs, children())
}

public func Toolbar(label: String? = nil, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.div, "toolbar", cls: cls, attrs, children()) { $0.attr("role", "toolbar").flag("group").aria("label", label) }
}

/// Wires `id`/`for`, `aria-invalid`, and `aria-describedby` onto the inner control (including inside `Group`).
public func Field(_ label: String, control: FT, hint: String? = nil, error: String? = nil, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    let controlTags: Set<String> = ["input", "textarea", "select"]
    let isGroup = control.tag == "div" && control.attrs["group"]?.isPresent == true
    let targetID = (isGroup ? control.find(tags: controlTags).first?.id : control.id) ?? autoID("fld")
    var descNodes: [HTMLNode] = [], descIDs: [String] = []
    if let hint { let id = autoID("hint"); descIDs.append(id); descNodes.append(.element(Small(hint, id: id))) }
    if let error { let id = autoID("err"); descIDs.append(id); descNodes.append(.element(Small(error, id: id).tone(.danger))) }
    var isInline = false
    func patch(_ el: FT) -> FT {
        var e = el
        if e.id == nil { e.id = targetID }
        if error != nil { e = e.aria("invalid", "true") }
        if !descIDs.isEmpty {
            let ids = ([e.attrs.string("aria-describedby")] + descIDs.map(Optional.some)).compactMap { $0 }.filter { !$0.isEmpty }
            e = e.aria("describedby", ids.joined(separator: " "))
        }
        isInline = ["checkbox", "radio"].contains(e.attrs.string("type") ?? "")
        return e
    }
    var patched = false
    let wired = isGroup ? control.transform { el in
        guard !patched, controlTags.contains(el.tag) else { return el }
        patched = true; return patch(el)
    } : patch(control)
    let kids: [HTMLNode] = [.element(Label(label, ["for": .str(targetID)])), .element(Div { wired }.flag("field-control"))] + descNodes
    return uiEl(.div, "field", cls: cls, attrs, kids) { isInline ? $0.flag("field-inline") : $0 }
}

public func Fieldset(_ legend: String? = nil, stack: Bool = true, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    let kids = (legend.map { [.element(Legend($0))] } ?? []) + children()
    return uiEl(.fieldset, "fieldset", cls: cls, attrs, kids) { stack ? $0.flag("stack") : $0 }
}

// MARK: - Surfaces & Data

public func Card(as tag: Tag = Section, stack: Bool = true, gap: String? = nil, tone: UITone? = nil, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(tag, "card", vars: [("--gap", gap)], tone: tone, cls: cls, attrs, children()) { stack ? $0.flag("stack") : $0 }
}

public func Badge(_ text: String, tone: UITone? = nil, variant: String? = nil, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    uiEl(.span, "badge", tone: tone, cls: cls, attrs, text.isEmpty ? [] : [.text(text)]) { $0.attr("badge-variant", variant) }
}

public func Avatar(_ name: String, src: String? = nil, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    if let src { return uiEl(Img, "avatar", cls: cls, attrs) { $0.attr("src", src).attr("alt", name) } }
    let parts = name.split(whereSeparator: \.isWhitespace)
    let initials = parts.isEmpty ? "?" : (parts.count == 1 ? String(parts[0].prefix(1)) : "\(parts[0].prefix(1))\(parts.last!.prefix(1))").uppercased()
    return uiEl(.span, "avatar", cls: cls, attrs, [.text(initials)]) { $0.attr("role", "img").aria("label", name.isEmpty ? "Unknown" : name) }
}

public func Inset(stack: Bool = true, tone: UITone? = nil, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.div, "inset", tone: tone, cls: cls, attrs, children()) { stack ? $0.flag("stack") : $0 }
}

public func Disclosure(_ summary: String, name: String? = nil, open: Bool = false, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    let kids: [HTMLNode] = [.element(Summary(summary)), .element(Div { children() })]
    return uiEl(Details, "disclosure", cls: cls, attrs, kids) { e in
        let b = e.attr("name", name)
        return open ? b.flag("open") : b
    }
}

public func Accordion(cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.div, "accordion", cls: cls, attrs, children())
}

public func SummaryList(cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ rows: () -> [HTMLNode]) -> FT {
    uiEl(.dl, "summary-list", cls: cls, attrs, rows())
}

public func SummaryRow(_ term: String, _ value: HTMLConvertible, action: HTMLConvertible? = nil, valueCls: String? = nil) -> FT {
    Div { Dt(term); Dd(cls: valueCls) { value }; if let action { Dd { action } } }
}

public func DataTable(label: String? = nil, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.div, "table-frame", cls: cls, attrs, [.element(Table { children() }.flag("table"))]) {
        $0.attr("role", label != nil ? "region" : nil).attr("tabindex", label != nil ? "0" : nil).aria("label", label)
    }
}

// MARK: - Status & Overlays

public func Alert(tone: UITone = .info, dismissible: Bool = false, dismissAttrs: Attrs = [:], cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    noticeEl("alert", tone: tone, dismissible: dismissible, dismissAttrs: dismissAttrs, cls: cls, attrs, children())
}

public func Alert(_ text: String, tone: UITone = .info, dismissible: Bool = false, dismissAttrs: Attrs = [:], cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    Alert(tone: tone, dismissible: dismissible, dismissAttrs: dismissAttrs, cls: cls, attrs) { text }
}

public func Toast(tone: UITone? = nil, lifeMs: Int? = 5000, dismissible: Bool = true, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    noticeEl("toast", tone: tone, dismissible: dismissible, dismissAttrs: [:], cls: cls, attrs, children()) {
        $0.cssVar("--toast-duration", lifeMs.map { "\($0)ms" })
    }
}

public func Toaster(cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode] = { [] }) -> FT {
    uiEl(.div, "toaster", cls: cls, attrs, children()) {
        $0.attr("popover", "manual").attr("role", "status").aria("live", "polite").aria("atomic", "false").aria("relevant", "additions text")
    }
}

public func Spinner(_ label: String = "Loading…", cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    uiEl(.span, "spinner", cls: cls, attrs, label.isEmpty ? [] : [.text(label)])
}

public func Progress(value: Double? = nil, max: Double? = nil, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    uiEl(.progress, "progress", cls: cls, attrs) { $0.attr("value", AttrVal(value)).attr("max", AttrVal(max)) }
}

public func Skeleton(cls: String? = nil, style: String? = nil, _ attrs: Attrs = [:]) -> FT {
    uiEl(.span, "skeleton", cls: cls, attrs) { $0.style(style).aria("hidden", "true") }
}

public func Popover(id: String, mode: String = "auto", side: String = "bottom", align: String = "start", sideOffset: Int = 6, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.div, "popup", cls: cls, attrs, children()) {
        $0.id(id).attr("popover", mode).data("side", side).data("align", align).data("side-offset", "\(sideOffset)")
    }
}

public func Dialog(id: String, side: DialogSide = .center, sheet: Bool = false, cls: String? = nil, _ attrs: Attrs = [:], @HTMLBuilder _ children: () -> [HTMLNode]) -> FT {
    uiEl(.dialog, "dialog", cls: cls, attrs, children()) { $0.id(id).attr("dialog-side", side.rawValue).flag("dialog-sheet", sheet) }
}

// MARK: - Lucide SVG Sprites

public struct IconDef: Sendable, Equatable {
    public let name: String, body: String
    public init(_ name: String, _ body: String) { self.name = name; self.body = body }
}

public func Icon(_ names: String..., size: Int? = nil, cls: String? = nil, _ attrs: Attrs = [:]) -> FT {
    let uses = names.map { HTMLNode.element(Use(["href": .str("#icon-\($0)")])) }
    var el = FT("svg", ["class": "lucide-icon", "viewBox": "0 0 24 24", "aria-hidden": "true"], uses)
    if let size { el = el.style("width:\(size)px;height:\(size)px") }
    return el.cls(cls)(attrs)
}

public func IconSprite(_ defs: [IconDef]) -> [HTMLNode] {
    guard !defs.isEmpty else { return [] }
    return [
        .element(Style("""
        .lucide-icon { stroke: currentColor; fill: none; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }
        [btn]:is([copy], [copyfor]) .aui-copy-done { display: none; }
        [btn]:is([copy], [copyfor])[copied] .aui-copy-idle { display: none; }
        [btn]:is([copy], [copyfor])[copied] .aui-copy-done { display: inline; }
        """)),
        .element(Svg(style: "display:none") {
            Defs { for d in defs { Symbol(id: "icon-\(d.name)", ["viewBox": "0 0 24 24"]) { RawHTML(d.body) } } }
        }),
    ]
}

// MARK: - Live WKWebView Page Shell

private func bridgeScript(handler: String, rootID: String) -> String {
    """
    (() => {
      const H = \(jsString(handler)), R = \(jsString(rootID));
      const post = m => window.webkit?.messageHandlers?.[H]?.postMessage(m);
      const payload = el => {
        const out = {};
        for (const [k, v] of Object.entries(el.dataset)) if (!['preserve', 'clearOnSubmit', 'copyCmd'].includes(k)) out[k] = v;
        return out;
      };
      document.addEventListener('click', e => {
        const copyBtn = e.target.closest('button[data-copy-cmd]');
        if (copyBtn) {
          e.stopImmediatePropagation();
          const text = copyBtn.getAttribute('copy') ?? document.getElementById(copyBtn.getAttribute('copyfor'))?.textContent ?? '';
          post({cmd: copyBtn.dataset.copyCmd, text});
          copyBtn.toggleAttribute('copied', true);
          clearTimeout(copyBtn._auiCopied);
          copyBtn._auiCopied = setTimeout(() => copyBtn.removeAttribute('copied'), 2000);
          return;
        }
        const el = e.target.closest('[data-cmd]:not(input):not(select):not(textarea):not(form)');
        if (!el || el.disabled) return;
        if (el.tagName === 'A') e.preventDefault();
        post(payload(el));
      }, true);
      document.addEventListener('change', e => {
        const el = e.target.closest('input[data-cmd], select[data-cmd], textarea[data-cmd]');
        if (!el) return;
        const m = payload(el);
        if (el.type === 'checkbox' || el.type === 'radio') m.checked = el.checked; else m.value = el.value;
        post(m);
      });
      document.addEventListener('submit', e => {
        const form = e.target.closest('form[data-cmd]');
        if (!form) return;
        e.preventDefault();
        const m = payload(form);
        for (const [k, v] of new FormData(form).entries()) m[k] = String(v);
        post(m);
        if (form.hasAttribute('data-clear-on-submit')) form.reset();
        for (const inp of form.querySelectorAll('[data-clear-on-submit]')) inp.value = '';
      });
      window.__auiMorph = (html, targetId) => {
        const root = document.getElementById(targetId || R);
        if (!root) return;
        if (!window.Idiomorph) { root.innerHTML = html; return; }
        Idiomorph.morph(root, html, {
          morphStyle: 'innerHTML',
          callbacks: {
            beforeNodeMorphed(oldN, newN) {
              if (!(oldN instanceof Element) || !(newN instanceof Element)) return true;
              if (oldN.tagName === 'INPUT' && oldN.type !== 'checkbox' && oldN.type !== 'radio') {
                if (document.activeElement === oldN || (oldN.hasAttribute('data-preserve') && oldN.value !== '')) newN.setAttribute('value', oldN.value);
              }
              if (oldN.hasAttribute('copied') && newN.hasAttribute('data-copy-cmd')) newN.setAttribute('copied', '');
              return true;
            },
            afterNodeMorphed(oldN, newN) {
              if (!(oldN instanceof Element) || !(newN instanceof Element)) return;
              if (oldN.tagName === 'INPUT' && (oldN.type === 'checkbox' || oldN.type === 'radio')) oldN.checked = newN.hasAttribute('checked');
              else if (oldN.tagName === 'INPUT' && document.activeElement !== oldN && !(oldN.hasAttribute('data-preserve') && oldN.value !== '')) oldN.value = newN.getAttribute('value') || '';
            }
          }
        });
      };
      const ready = () => post({cmd: 'ready'});
      if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', ready); else ready();
    })();
    """
}

public enum AnswerUIAssets {
    private static let bundle: Bundle = {
        let name = "AnswerUI_AnswerUI.bundle"
        if let u = Bundle.main.resourceURL?.appendingPathComponent(name), let b = Bundle(url: u) { return b }
        return Bundle.module
    }()

    private static func load(_ name: String, ext: String) -> String {
        guard let url = bundle.url(forResource: name, withExtension: ext),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return "" }
        return text
    }

    public static let stylesCSS = load("styles", ext: "css")
    public static let browserJS = load("browser", ext: "js")
    public static let idiomorphJS = load("idiomorph.min", ext: "js")
}

public func AnswerUIPage(
    title: String,
    stylesCSS: String = AnswerUIAssets.stylesCSS,
    browserJS: String? = AnswerUIAssets.browserJS,
    idiomorphJS: String? = AnswerUIAssets.idiomorphJS,
    extraCSS: String? = nil, bridgeHandler: String? = nil, sprites: [IconDef] = [],
    rootID: String = "app", @HTMLBuilder body: () -> [HTMLNode] = { [] }
) -> [HTMLNode] {
    Html {
        Head {
            Meta(["charset": "utf-8"])
            Meta(["name": "viewport", "content": "width=device-width, initial-scale=1, viewport-fit=cover"])
            Title(title)
            Style(stylesCSS)
            if let extraCSS { Style(extraCSS) }
        }
        Body {
            Div(id: rootID) { body() }
            IconSprite(sprites)
            if let idiomorphJS, !idiomorphJS.isEmpty { Script(idiomorphJS) }
            if let browserJS, !browserJS.isEmpty { Script(browserJS, type: "module") }
            if let bridgeHandler { Script(bridgeScript(handler: bridgeHandler, rootID: rootID)) }
        }
    }
}

public func morphCall(_ content: HTMLConvertible, targetID: String = "app") -> String {
    "window.__auiMorph&&window.__auiMorph(\(jsString(content.render())),\(jsString(targetID)))"
}
