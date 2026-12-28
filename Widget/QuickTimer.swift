import AppIntents
import WidgetKit
import SwiftUI

struct SwitchTimer: AppIntent {
    static var title: LocalizedStringResource = "Start or stop Timekeeper"
    @Parameter(title:"Revision") var revision: Int
    @Parameter(title:"Favourite") var pin: Int
    init() {}
    init(_ revision:Int, _ pin:Int) { self.revision = revision; self.pin = pin }
    func perform() async throws -> some IntentResult {
        defer { WidgetCenter.shared.reloadAllTimelines() }
        _ = try Ledger.toggle(expected:revision,pin:pin)
        return .result()
    }
}
struct Snapshot: TimelineEntry {
    let date = Date()
    var revision = -1
    var start: Date?
    var labels: [String] = []
}
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Snapshot { Snapshot(labels:["Start timer"]) }
    func load() -> Snapshot {
        guard let db = try? Ledger.read(Ledger.location()), let revision = db["rev"] as? Int else { return Snapshot() }
        var item = Snapshot(revision:revision)
        if let e = Ledger.current(db), let t = e["start"] as? Int {
            item.start = Date(timeIntervalSince1970:Double(t))
            item.labels = ["Stop timer"]
        } else {
            item.labels = (db["pins"] as? [Record] ?? []).prefix(2).map { p in
                [p["desc"] as? String,p["client"] as? String].compactMap{$0}.first{!$0.isEmpty} ?? "Start timer"
            }
            if item.labels.isEmpty { item.labels = ["Start timer"] }
        }
        return item
    }
    func getSnapshot(in context:Context, completion:@escaping (Snapshot)->Void) { completion(load()) }
    func getTimeline(in context:Context, completion:@escaping (Timeline<Snapshot>)->Void) {
        completion(Timeline(entries:[load()],policy:.after(Date().addingTimeInterval(900))))
    }
}
@main
struct QuickTimer: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind:"QuickTimer",provider:Provider()) { item in
            VStack(alignment:.leading,spacing:6) {
                Text("Timekeeper").font(.caption.bold())
                if let start = item.start { Text(start,style:.timer).monospacedDigit() }
                if item.revision < 0 { Text("Open app") }
                ForEach(item.labels.indices,id:\.self) { i in
                    Button(intent:SwitchTimer(item.revision,i)) { Text(item.labels[i]).lineLimit(1) }.buttonStyle(.borderedProminent).tint(.teal)
                }
            }.containerBackground(.background,for:.widget)
        }.configurationDisplayName("Quick timer").supportedFamilies([.systemSmall,.systemMedium])
    }
}
