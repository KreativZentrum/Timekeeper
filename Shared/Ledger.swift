import Foundation

typealias Record = [String:Any]

enum Ledger {
    enum Failure: Error { case groupUnavailable, invalidData, changed }
    static func location() throws -> URL {
        #if os(iOS)
        guard let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.nz.timekeeper.personal") else { throw Failure.groupUnavailable }
        #else
        let root = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("ToggleTimekeeper")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        #endif
        return root.appendingPathComponent("entries.json")
    }

    static func read(_ url: URL) throws -> Record {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return ["version":1,"rev":0,"entries":[],"pins":[],"clients":[]]
        }
        guard let state = try JSONSerialization.jsonObject(with: Data(contentsOf:url)) as? Record,
              state["version"] as? Int == 1, state["rev"] is Int, state["entries"] is [Record] else { throw Failure.invalidData }
        return state
    }

    static func current(_ state: Record) -> Record? {
        (state["entries"] as? [Record])?.first { $0["end"] is NSNull }
    }

    static func update(_ change: (inout Record) throws -> Void) throws -> Record {
        let file = try location()
        var error: NSError?
        var result: Result<Record,Error> = .failure(Failure.invalidData)
        NSFileCoordinator().coordinate(writingItemAt:file, options:[], error:&error) { url in
            result = Result {
                var state = try read(url)
                try change(&state)
                try JSONSerialization.data(withJSONObject:state).write(to:url, options:.atomic)
                return state
            }
        }
        if let error { throw error }
        return try result.get()
    }

    static func store(_ incoming: Record) throws -> Record {
        try update { state in
            guard let rev = state["rev"] as? Int, incoming["rev"] as? Int == rev + 1 else { throw Failure.changed }
            state = incoming
        }
    }

    static func toggle(expected: Int, pin: Int = 0) throws -> Record {
        try update { state in
            guard state["rev"] as? Int == expected, var entries = state["entries"] as? [Record] else { throw Failure.changed }
            let now = Int(Date().timeIntervalSince1970)
            if let i = entries.firstIndex(where: { $0["end"] is NSNull }) {
                let start = entries[i]["start"] as? Int ?? now
                entries[i]["end"] = max(now,start)
            } else {
                let pins = state["pins"] as? [Record] ?? []
                var entry: Record = pins.indices.contains(pin) ? pins[pin] : ["desc":"","client":"","epic":"","feature":"","task":"","tags":"","bill":false]
                let clients = state["clients"] as? [Record] ?? []
                guard !clients.contains(where: { ($0["name"] as? String) == (entry["client"] as? String) && $0["archive"] as? Bool == true }) else { throw Failure.changed }
                entry["start"] = now
                entry["end"] = NSNull()
                entry["id"] = UUID().uuidString
                entry["zone"] = TimeZone.current.identifier
                entry["round"] = 0
                entries.append(entry)
            }
            state["entries"] = entries
            state["rev"] = expected + 1
        }
    }
}
