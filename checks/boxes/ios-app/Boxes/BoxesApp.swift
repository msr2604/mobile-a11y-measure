// Boxes: draws 24, 44 and 48 pt squares natively, and the same sizes in CSS px in a WKWebView
// (checks/boxes/page.html, bundled). Writes what it measured to Documents/native.json and
// Documents/web.json, which checks/boxes/ios.sh copies off the phone.
import SwiftUI
import WebKit

let sizes: [CGFloat] = [24, 44, 48]
// Same colours as page.html: red, blue, green.
let colors: [Color] = [Color(red: 0.878, green: 0, blue: 0), Color(red: 0, green: 0.314, blue: 0.878),
                       Color(red: 0, green: 0.627, blue: 0)]

func save(_ name: String, _ object: Any) {
    let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    if let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]) {
        try? data.write(to: dir.appendingPathComponent(name))
    }
}

@main
struct BoxesApp: App {
    var body: some Scene { WindowGroup { BoxesView() } }
}

struct FrameKey: PreferenceKey {
    static var defaultValue: [Int: CGRect] = [:]
    static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
        value.merge(nextValue()) { $1 }
    }
}

struct BoxesView: View {
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Native (pt): 24, 44, 48").font(.system(size: 12))
            HStack(alignment: .top, spacing: 16) {
                ForEach(0..<sizes.count, id: \.self) { i in
                    Rectangle().fill(colors[i]).frame(width: sizes[i], height: sizes[i])
                        .background(GeometryReader { g in
                            Color.clear.preference(key: FrameKey.self, value: [i: g.frame(in: .global)])
                        })
                }
            }
            WebBoxes().frame(height: 120)
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .onPreferenceChange(FrameKey.self) { frames in
            guard frames.count == sizes.count else { return }
            let screen = UIScreen.main
            save("native.json", [
                "label": "native",
                "scale": screen.scale,
                "nativeScale": screen.nativeScale,
                "displayScale": displayScale,
                "boundsPt": [screen.bounds.width, screen.bounds.height],
                "nativeBoundsPx": [screen.nativeBounds.width, screen.nativeBounds.height],
                "boxes": (0..<sizes.count).map { i in
                    ["pt": sizes[i], "width": frames[i]!.width, "height": frames[i]!.height]
                },
                "date": ISO8601DateFormatter().string(from: Date()),
            ])
        }
    }
}

struct WebBoxes: UIViewRepresentable {
    final class Handler: NSObject, WKScriptMessageHandler {
        func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let text = message.body as? String, let data = text.data(using: .utf8),
                  var report = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return }
            report["label"] = "wkwebview"
            save("web.json", report)
        }
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.userContentController.add(Handler(), name: "report")
        let web = WKWebView(frame: .zero, configuration: config)
        web.scrollView.isScrollEnabled = false
        if let url = Bundle.main.url(forResource: "page", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ view: WKWebView, context: Context) {}
}
