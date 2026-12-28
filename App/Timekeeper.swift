import SwiftUI
import WebKit
import WidgetKit
#if os(macOS)
import AppKit
#else
import UIKit
#endif

@MainActor
final class Model: NSObject, ObservableObject, WKScriptMessageHandler, WKUIDelegate, WKNavigationDelegate {
    @Published var snapshot: Record = [:]
    @Published var warning: String?
    weak var browser: WKWebView?
    private let sharedFile = SharedFile()
    var running: Record? { Ledger.current(snapshot) }
    func make() -> WKWebView {
        let config = WKWebViewConfiguration()
        for name in ["store","exportFile","sharedFile"] { config.userContentController.add(self, name:name) }
        let view = WKWebView(frame:.zero,configuration:config)
        view.uiDelegate = self
        view.navigationDelegate = self
        browser = view
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle.main
        #endif
        if let url = bundle.url(forResource:"Timekeeper",withExtension:"html") {
            view.loadFileURL(url, allowingReadAccessTo:url)
        }
        return view
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(navigationAction.request.url?.isFileURL == true ? .allow : .cancel)
    }

    func display(_ data: Record) {
        snapshot = data
        browser?.callAsyncJavaScript("receive(state)", arguments:["state":data], in:nil, contentWorld:.page, completionHandler:nil)
    }

    func refresh(force: Bool = false) {
        do {
            let data = try Ledger.read(Ledger.location())
            if force || (data["rev"] as? Int) != (snapshot["rev"] as? Int) { display(data) }
        } catch { warning = "Cannot read local time entries. Check the app group and file access." }
    }

    func toggle() {
        do { display(try Ledger.toggle(expected:snapshot["rev"] as? Int ?? 0)) }
        catch { refresh(force:true); warning = "Timer could not change. Check the active timer and favourite." }
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame else { return }
        if message.name == "sharedFile" { sharedFile.handle(message); return }
        do {
            if message.name == "exportFile", let body = message.body as? [String:String], let text = body["text"], let name = body["name"] {
                #if os(macOS)
                let panel = NSSavePanel()
                panel.nameFieldStringValue = name
                if panel.runModal() == .OK, let url = panel.url { try text.write(to:url,atomically:true,encoding:.utf8) }
                #else
                let url = FileManager.default.temporaryDirectory.appendingPathComponent((name as NSString).lastPathComponent)
                try text.write(to:url,atomically:true,encoding:.utf8)
                let picker = UIDocumentPickerViewController(forExporting:[url],asCopy:true)
                browser?.window?.rootViewController?.present(picker,animated:true)
                #endif
            } else if let incoming = message.body as? Record {
                display(try Ledger.store(incoming))
                #if os(iOS)
                WidgetCenter.shared.reloadAllTimelines()
                #endif
            } else { refresh(force:true) }
        } catch {
            refresh(force:true)
            warning = "Could not save. Check the latest entries and retry."
        }
    }
    #if os(macOS)
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        completionHandler(panel.runModal() == .OK ? panel.urls : nil)
    }
    #endif
}

#if os(macOS)
struct Surface: NSViewRepresentable {
    let model: Model
    func makeNSView(context:Context) -> WKWebView { model.make() }
    func updateNSView(_ view: WKWebView,context:Context) {}
}
#else
struct Surface: UIViewRepresentable {
    let model: Model
    func makeUIView(context:Context) -> WKWebView { model.make() }
    func updateUIView(_ view: WKWebView,context:Context) {}
}
#endif

@main
struct Timekeeper: App {
    @StateObject private var model = Model()
    @Environment(\.scenePhase) private var phase
    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #endif
    var body: some Scene {
        #if os(macOS)
        Window("Timekeeper", id:"main") { content.frame(minWidth:740,minHeight:540) }
        MenuBarExtra {
            Button(model.running == nil ? "Start first favourite or blank" : "Stop timer") { model.toggle() }
            Button("Open Timekeeper") { openWindow(id:"main"); NSApp.activate(ignoringOtherApps:true) }
            Button("Quit") { NSApp.terminate(nil) }
        } label: {
            if let t = model.running?["start"] as? Double {
                Text(Date(timeIntervalSince1970:t),style:.timer).monospacedDigit()
            } else { Image(systemName:"stopwatch") }
        }
        #else
        WindowGroup { content }
        #endif
    }
    var content: some View {
        Surface(model:model)
            .onChange(of:phase) { _, newPhase in if newPhase == .active { model.refresh() } }
            .alert("Timekeeper",isPresented:Binding(get:{model.warning != nil},set:{ if !$0 { model.warning = nil } })) {
                Button("OK") { model.warning = nil }
            } message: { Text(model.warning ?? "") }
    }
}
