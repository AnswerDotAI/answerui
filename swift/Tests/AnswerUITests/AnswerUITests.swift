import Testing
import FastTags
import AnswerUI

@Test func htmlFastTagsAndAttrs() {
    #expect(normalizeAttrKey("cls") == "class")
    #expect(normalizeAttrKey("fr") == "for")
    #expect(normalizeAttrKey("_aria_label") == "aria-label")
    #expect(normalizeAttrKey("hx-on::after-request") == "hx-on::after-request")
    #expect(normalizeAttrKey("_") == "_")

    let show = true, items = ["a", "b"]
    let tree = Div(id: "root", cls: "box", ["data_x": "1", "disabled": true, "hidden": false, "cls": ["extra", ""], "style": ["color": "red"]]) {
        if show { P("5 < 6 & \"ok\"") }
        for it in items { Span(it) }
        Hr()
        RawHTML("<b>raw</b>")
    }(["cls": "more", "style": "gap: 4px"])
    let html = tree.render()
    #expect(html.contains(#"id="root""#))
    #expect(html.contains(#"class="box extra more""#))
    #expect(html.contains(#"style="color: red; gap: 4px""#))
    #expect(html.contains(" disabled"))
    #expect(!html.contains("hidden"))
    #expect(html.contains("<p>5 &lt; 6 &amp; \"ok\"</p>"))
    #expect(html.contains("<span>a</span><span>b</span><hr><b>raw</b>"))
    #expect(tree.find(tags: ["span"]).count == 2)
    #expect(tree.transform { $0.tag == "span" ? $0.cls("t") : $0 }.render().contains(#"<span class="t">a</span>"#))

    #expect(Script("let s = '</script>'").render() == #"<script>let s = '<\/script>'</script>"#)
    #expect(Style("/* </style> */").render() == #"<style>/* <\/style> */</style>"#)
}

@Test func answerUIComponentsAndAssets() {
    let linkBtn = Btn("Docs", variant: .secondary, size: .sm, href: "https://example.com", ["data-k": "1"])
    #expect(linkBtn.tag == "a")
    #expect(linkBtn.render().contains(#"btn btn-variant="secondary" btn-size="sm" href="https://example.com" data-k="1""#))

    let busyBtn = Btn("Go", busy: true)
    #expect(busyBtn.render().contains(#"aria-busy="true"><span>Go</span></button>"#))

    let copyBtn = CopyBtn("Copy Code", copy: "ABCD-1234", cmd: "copyText")
    let copyHTML = copyBtn.render()
    #expect(copyHTML.contains(#"copy="ABCD-1234""#))
    #expect(copyHTML.contains(#"data-copy-cmd="copyText""#))
    #expect(copyHTML.contains(##"><svg class="lucide-icon" viewBox="0 0 24 24" aria-hidden="true"><use href="#icon-copy"></use><use href="#icon-check"></use></svg>"##))

    let field = Field("Repo", control: Group { Affix("gh:"); Input(name: "repo") }, hint: "owner/repo", error: "Required")
    let fieldHTML = field.render()
    let inp = field.find(tags: ["input"]).first
    #expect(inp?.id != nil)
    #expect(inp?.attrs.string("aria-invalid") == "true")
    let desc = inp?.attrs.string("aria-describedby") ?? ""
    #expect(desc.split(separator: " ").count == 2)
    #expect(fieldHTML.contains(#"<label for="\#(inp!.id!)">Repo</label>"#))

    let custom = Stack(gap: "1rem", ["style": "color: blue"]) { Div("x") }.render()
    #expect(custom.contains(#"style="--gap: 1rem; color: blue""#))
    #expect(Btn("Save", ["type": "submit"]).attrs.string("type") == "submit")

    #expect(AnswerUIAssets.stylesCSS.contains("@layer"))
    #expect(AnswerUIAssets.browserJS.contains("data:text/javascript;base64,"))
    #expect(!AnswerUIAssets.browserJS.contains("'./floating.js'"))
    #expect(AnswerUIAssets.idiomorphJS.contains("Idiomorph"))

    let defaultPage = AnswerUIPage(title: "T", bridgeHandler: "imp", sprites: [IconDef("x", "<path/>")]) { Div("Hi") }.render()
    #expect(defaultPage.hasPrefix("<!doctype html>\n<html lang=\"en\">"))
    #expect(defaultPage.contains("@layer"))
    #expect(defaultPage.contains("Idiomorph"))
    #expect(defaultPage.contains(#"<symbol id="icon-x" viewBox="0 0 24 24"><path/></symbol>"#))
    #expect(defaultPage.contains("window.__auiMorph"))

    let call = morphCall(Div("</script>"))
    #expect(call.hasPrefix("window.__auiMorph&&window.__auiMorph("))
    #expect(!call.contains("</script>"))
}
