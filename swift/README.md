# AnswerUI for Swift

Swift 6 packages for composable HTML (`FastTags`) and AnswerUI components (`AnswerUI`), sharing the stylesheet and browser behavior in `answerui/assets/`. Both targets import only `Foundation` and run on macOS and Linux.

## Installation

Add `AnswerUI` to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/AnswerDotAI/answerui.git", from: "0.0.12"),
],
targets: [
    .executableTarget(name: "MyApp", dependencies: [
        .product(name: "AnswerUI", package: "answerui"),
    ]),
]
```

`AnswerUI` re-exports `FastTags`. Depend on the `FastTags` product alone if you only want HTML builders without AnswerUI components or assets.

## Usage

Build HTML trees with `@HTMLBuilder` closures and AnswerUI components:

```swift
import AnswerUI

let page = AnswerUIPage(title: "Settings", bridgeHandler: "app") {
    Theme(space: "0.5rem") {
        Card(gap: "0.6rem") {
            Cluster(justify: .between) {
                Strong("Plugins")
                Badge("Ready", tone: .success)
            }
            Btn("Refresh", variant: .secondary, size: .sm).action("refresh")
        }
    }
}.render()
```

`AnswerUIAssets` loads the bundled `styles.css`, pre-inlined `browser.js`, and `idiomorph.min.js` from `Bundle.main.resourceURL/AnswerUI_AnswerUI.bundle` when packaged inside a macOS `.app` bundle, falling back to `Bundle.module` for `swift run` and `swift test`. `AnswerUIPage` uses those bundled assets by default. Call `morphCall(body)` to diff live DOM updates inside a `WKWebView` with `Idiomorph.morph` while preserving input focus and values.

## Development

`ship-export` syncs `styles.css` and pre-inlined `browser.js` into `swift/Sources/AnswerUI/Resources/` whenever notebook assets change. Run `swift test` from the repository root to verify `FastTags`, `AnswerUI`, and bundled asset loading.
