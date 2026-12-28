import Foundation
import WebKit
import UniformTypeIdentifiers
#if os(iOS)
import UIKit
#else
import AppKit
#endif

// One explicit selection per session. The provider handles replication.
@MainActor
final class SharedFile: NSObject {
    private var selected: URL?
    private weak var view: WKWebView?

    private func reply(_ value: [String:String]) {
        view?.callAsyncJavaScript("fileReply(result)",arguments:["result":value],in:nil,contentWorld:.page,completionHandler:nil)
    }

    func handle(_ message: WKScriptMessage) {
        guard let request = message.body as? [String:String], let action = request["action"] else { return }
        view = message.webView
        switch action {
        case "close": selected = nil
        case "choose":
            selected = nil
            #if os(iOS)
            guard let root = view?.window?.rootViewController else { reply(["error":"Reopen the app and try again."]); return }
            let picker = UIDocumentPickerViewController(forOpeningContentTypes:[.json],asCopy:false)
            picker.delegate = self
            root.present(picker,animated:true)
            #else
            let picker = NSOpenPanel()
            picker.allowedContentTypes = [.json]
            picker.allowsMultipleSelection = false
            accept(picker.runModal() == .OK ? picker.url : nil)
            #endif
        case "read", "write":
            guard let url = selected else { reply(["error":"Reopen the shared file."]);return }
            Task {
                let result = await Task.detached(priority:.userInitiated) {
                    Self.access(url,request)
                }.value
                self.reply(result)
            }
        default: reply(["error":"Unknown file request."])
        }
    }

    fileprivate func accept(_ url: URL?) {
        guard let url, url.isFileURL, url.pathExtension.lowercased() == "json" else {
            reply(["error":"No JSON file selected."]);return
        }
        selected = url
        reply(["name":url.lastPathComponent])
    }

    nonisolated private static func access(_ url: URL,_ request:[String:String]) -> [String:String] {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        var err: NSError?
        var result = ["error":"Cannot access the file. Check permissions or reopen it."]
        let coordinator = NSFileCoordinator()
        if request["action"] == "read" {
            coordinator.coordinate(readingItemAt:url,options:[],error:&err) { source in
                do { result = ["text": try String(contentsOf:source,encoding:.utf8)] }
                catch { result = ["error":error.localizedDescription] }
            }
        } else if let expected = request["expected"], let text = request["text"] {
            coordinator.coordinate(writingItemAt:url,options:[],error:&err) { target in
                do {
                    guard try Data(contentsOf:target) == Data(expected.utf8) else {
                        result = ["error":"File changed during sync. Reopen it and retry."];return
                    }
                    try Data(text.utf8).write(to:target,options:.atomic)
                    result = ["saved":"true"]
                } catch { result = ["error":error.localizedDescription] }
            }
        }
        if let err { return ["error":err.localizedDescription] }
        return result
    }
}

#if os(iOS)
extension SharedFile: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls:[URL]) { accept(urls.first) }
    func documentPickerWasCancelled(_ controller:UIDocumentPickerViewController) { accept(nil) }
}
#endif
