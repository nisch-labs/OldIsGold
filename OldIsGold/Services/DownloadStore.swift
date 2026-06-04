import Foundation

enum DownloadStore {
    static let directoryName = "Downloads"

    static var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent(directoryName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    static func fileName(for paperId: String) -> String {
        "\(paperId).pdf"
    }

    static func fileURL(for paperId: String) -> URL {
        directory.appendingPathComponent(fileName(for: paperId))
    }

    static func exists(paperId: String) -> Bool {
        FileManager.default.fileExists(atPath: fileURL(for: paperId).path)
    }

    @discardableResult
    static func save(_ data: Data, paperId: String) throws -> URL {
        let url = fileURL(for: paperId)
        try data.write(to: url, options: .atomic)
        return url
    }

    static func delete(paperId: String) {
        try? FileManager.default.removeItem(at: fileURL(for: paperId))
    }

    static func fileSize(paperId: String) -> Int {
        let attrs = try? FileManager.default.attributesOfItem(atPath: fileURL(for: paperId).path)
        return (attrs?[.size] as? Int) ?? 0
    }
}
