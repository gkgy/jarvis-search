//
//  SearchManager.swift
//  JARVIS Menu - High Performance Version (Native SQLite)
//  BUG修复版本

import Foundation
import Combine
import SQLite3
import CoreServices

// MARK: - Models

struct SearchResult: Identifiable {
    let id: Int64
    let name: String
    let path: String
    let parentPath: String
    let agent: AgentType
    let size: Int64
    let modifiedDate: Date
    let category: String
    let ext: String
    
    enum AgentType: String {
        case sec = "秘书"
        case fit = "健身"
        case wealth = "财富"
        case mind = "心智"
        case rel = "关系"
        case other = "其他"
    }
    
    var sizeString: String {
        formatFileSize(size)
    }
    
    private func formatFileSize(_ bytes: Int64) -> String {
        let kb = Double(bytes) / 1024
        if kb < 1 { return "\(bytes)B" }
        else if kb < 1024 { return String(format: "%.0fKB", kb) }
        else if kb < 1024 * 1024 { return String(format: "%.1fMB", kb / 1024) }
        else { return String(format: "%.1fGB", kb / (1024 * 1024)) }
    }
}

struct SearchPath: Identifiable, Codable, Equatable {
    let id: UUID
    var path: String
    var name: String
    var isEnabled: Bool
    var maxDepth: Int
    var lastIndexed: Date?
    
    // BUG修复1: 移除默认初始值，让Codable正确解码
    init(id: UUID = UUID(), path: String, name: String, isEnabled: Bool = true, maxDepth: Int = 10, lastIndexed: Date? = nil) {
        self.id = id
        self.path = path
        self.name = name
        self.isEnabled = isEnabled
        self.maxDepth = maxDepth
        self.lastIndexed = lastIndexed
    }
    
    var expandedPath: String {
        return NSString(string: path).expandingTildeInPath
    }
    
    static func == (lhs: SearchPath, rhs: SearchPath) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - SQLite Database Manager

class SQLiteDB {
    private var db: OpaquePointer?
    private let path: String
    
    init(path: String) {
        self.path = path
        open()
        createTable()
        createIndexes()
    }
    
    deinit {
        close()
    }
    
    private func open() {
        if sqlite3_open(path, &db) != SQLITE_OK {
            print("Error opening database: \(String(cString: sqlite3_errmsg(db)))")
        }
    }
    
    private func close() {
        sqlite3_close(db)
    }
    
    private func createTable() {
        let sql = """
            CREATE TABLE IF NOT EXISTS files (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                path TEXT UNIQUE NOT NULL,
                parent_path TEXT NOT NULL,
                agent_type TEXT DEFAULT 'other',
                size INTEGER DEFAULT 0,
                modified REAL DEFAULT 0,
                category TEXT DEFAULT '其他',
                ext TEXT DEFAULT ''
            )
            """
        execute(sql)
    }
    
    private func createIndexes() {
        execute("CREATE INDEX IF NOT EXISTS idx_name ON files(name)")
        execute("CREATE INDEX IF NOT EXISTS idx_path ON files(path)")
        execute("CREATE INDEX IF NOT EXISTS idx_ext ON files(ext)")
        execute("CREATE INDEX IF NOT EXISTS idx_agent ON files(agent_type)")
        execute("CREATE INDEX IF NOT EXISTS idx_modified ON files(modified DESC)")
    }
    
    func execute(_ sql: String) {
        var errMsg: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(db, sql, nil, nil, &errMsg) != SQLITE_OK {
            if let err = errMsg {
                print("SQL Error: \(String(cString: err))")
                sqlite3_free(err)
            }
        }
    }
    
    func beginTransaction() {
        execute("BEGIN TRANSACTION")
    }
    
    func commit() {
        execute("COMMIT")
    }
    
    func insert(file: SearchResult) {
        let sql = """
            INSERT OR REPLACE INTO files (name, path, parent_path, agent_type, size, modified, category, ext)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """
        
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (file.name as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (file.path as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 3, (file.parentPath as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 4, (file.agent.rawValue as NSString).utf8String, -1, nil)
            sqlite3_bind_int64(stmt, 5, file.size)
            sqlite3_bind_double(stmt, 6, file.modifiedDate.timeIntervalSince1970)
            sqlite3_bind_text(stmt, 7, (file.category as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 8, (file.ext as NSString).utf8String, -1, nil)
            
            sqlite3_step(stmt)
            sqlite3_finalize(stmt)
        }
    }
    
    func search(query: String, limit: Int = 200) -> [SearchResult] {
        let pattern = "%\(query.lowercased())%"
        let sql = """
            SELECT id, name, path, parent_path, agent_type, size, modified, category, ext
            FROM files
            WHERE lower(name) LIKE ? OR lower(path) LIKE ? OR ext = ?
            ORDER BY modified DESC
            LIMIT ?
            """
        
        var results: [SearchResult] = []
        var stmt: OpaquePointer?
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (pattern as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (pattern as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 3, (query.lowercased() as NSString).utf8String, -1, nil)
            sqlite3_bind_int(stmt, 4, Int32(limit))
            
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = sqlite3_column_int64(stmt, 0)
                let name = String(cString: sqlite3_column_text(stmt, 1))
                let path = String(cString: sqlite3_column_text(stmt, 2))
                let parentPath = String(cString: sqlite3_column_text(stmt, 3))
                let agentType = String(cString: sqlite3_column_text(stmt, 4))
                let size = sqlite3_column_int64(stmt, 5)
                let modified = sqlite3_column_double(stmt, 6)
                let category = String(cString: sqlite3_column_text(stmt, 7))
                let ext = String(cString: sqlite3_column_text(stmt, 8))
                
                results.append(SearchResult(
                    id: id,
                    name: name,
                    path: path,
                    parentPath: parentPath,
                    agent: SearchResult.AgentType(rawValue: agentType) ?? .other,
                    size: size,
                    modifiedDate: Date(timeIntervalSince1970: modified),
                    category: category,
                    ext: ext
                ))
            }
            sqlite3_finalize(stmt)
        }
        
        return results
    }
    
    func getRecent(limit: Int = 100) -> [SearchResult] {
        let sql = """
            SELECT id, name, path, parent_path, agent_type, size, modified, category, ext
            FROM files
            ORDER BY modified DESC
            LIMIT ?
            """
        
        var results: [SearchResult] = []
        var stmt: OpaquePointer?
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(limit))
            
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = sqlite3_column_int64(stmt, 0)
                let name = String(cString: sqlite3_column_text(stmt, 1))
                let path = String(cString: sqlite3_column_text(stmt, 2))
                let parentPath = String(cString: sqlite3_column_text(stmt, 3))
                let agentType = String(cString: sqlite3_column_text(stmt, 4))
                let size = sqlite3_column_int64(stmt, 5)
                let modified = sqlite3_column_double(stmt, 6)
                let category = String(cString: sqlite3_column_text(stmt, 7))
                let ext = String(cString: sqlite3_column_text(stmt, 8))
                
                results.append(SearchResult(
                    id: id,
                    name: name,
                    path: path,
                    parentPath: parentPath,
                    agent: SearchResult.AgentType(rawValue: agentType) ?? .other,
                    size: size,
                    modifiedDate: Date(timeIntervalSince1970: modified),
                    category: category,
                    ext: ext
                ))
            }
            sqlite3_finalize(stmt)
        }
        
        return results
    }
    
    func deleteFilesInPath(_ pathPrefix: String) {
        let sql = "DELETE FROM files WHERE path LIKE ?"
        var stmt: OpaquePointer?
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, ("\(pathPrefix)%" as NSString).utf8String, -1, nil)
            sqlite3_step(stmt)
            sqlite3_finalize(stmt)
        }
    }
    
    func cleanupPaths(_ paths: [String]) {
        guard !paths.isEmpty else { 
            // BUG修复: 如果没有路径，清空所有数据
            clear()
            return 
        }
        
        // BUG修复2: 使用let代替var，因为conditions没有被修改
        let conditions = paths.map { _ in "path LIKE ?" }.joined(separator: " OR ")
        let sql = "DELETE FROM files WHERE NOT (\(conditions))"
        
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            for (i, path) in paths.enumerated() {
                sqlite3_bind_text(stmt, Int32(i + 1), ("\(path)%" as NSString).utf8String, -1, nil)
            }
            sqlite3_step(stmt)
            sqlite3_finalize(stmt)
        }
    }
    
    func getCount() -> Int {
        let sql = "SELECT COUNT(*) FROM files"
        var stmt: OpaquePointer?
        var count: Int = 0
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            if sqlite3_step(stmt) == SQLITE_ROW {
                count = Int(sqlite3_column_int64(stmt, 0))
            }
            sqlite3_finalize(stmt)
        }
        
        return count
    }
    
    func clear() {
        execute("DELETE FROM files")
    }
}

// MARK: - Search Manager

@MainActor
class SearchManager: ObservableObject {
    @Published var searchText: String = ""
    @Published var results: [SearchResult] = []
    @Published var isIndexing: Bool = false
    @Published var indexProgress: Double = 0
    @Published var totalFiles: Int = 0
    @Published var indexedFiles: Int = 0
    @Published var searchPaths: [SearchPath] = []
    @Published var isSearching: Bool = false
    @Published var skipDirectories: Set<String> = [
        "node_modules", ".git", ".svn", ".hg", "__pycache__",
        ".build", "build", "dist", "DerivedData",
        "vendor", "Pods", "Carthage", ".terraform",
        ".pytest_cache", ".mypy_cache",
        "target", ".gradle", ".idea", ".vscode",
        "CloudStorage", "OneDrive"  // 排除云盘目录
    ]
    
    private var db: SQLiteDB!
    private var searchCancellable: AnyCancellable?
    private var indexTask: Task<Void, Never>?
    private var streamRef: FSEventStreamRef?
    
    private let dbPath = NSString(string: "~/.jarvis_search.db").expandingTildeInPath
    
    init() {
        db = SQLiteDB(path: dbPath)
        loadSearchPaths()
        setupSearchDebounce()
        totalFiles = db.getCount()
        startFileWatcher()
    }
    
    deinit {
        if let stream = streamRef {
            FSEventStreamStop(stream)
            FSEventStreamInvalidate(stream)
            FSEventStreamRelease(stream)
        }
    }
    
    // MARK: - Search Paths
    
    private func loadSearchPaths() {
        if let data = UserDefaults.standard.data(forKey: "searchPaths"),
           let paths = try? JSONDecoder().decode([SearchPath].self, from: data) {
            searchPaths = paths
        } else {
            searchPaths = defaultPaths()
            saveSearchPaths()
        }
    }
    
    private func defaultPaths() -> [SearchPath] {
        return [
            SearchPath(path: "~/.openclaw/workspace/JARVIS", name: "贾维斯系统"),
            SearchPath(path: "~/.openclaw/workspace/skills", name: "技能库"),
            SearchPath(path: "~/.openclaw/workspace/memory", name: "记忆库"),
            SearchPath(path: "~/Documents", name: "文档"),
            SearchPath(path: "~/Desktop", name: "桌面"),
            SearchPath(path: "~/Downloads", name: "下载"),
        ]
    }
    
    func saveSearchPaths() {
        if let data = try? JSONEncoder().encode(searchPaths) {
            UserDefaults.standard.set(data, forKey: "searchPaths")
        }
    }
    
    func addSearchPath(_ pathStr: String, name: String) {
        let newPath = SearchPath(path: pathStr, name: name)
        searchPaths.append(newPath)
        saveSearchPaths()
    }
    
    func removeSearchPath(at index: Int) {
        guard index < searchPaths.count else { return }
        let removed = searchPaths.remove(at: index)
        saveSearchPaths()
        db.deleteFilesInPath(removed.expandedPath)
        totalFiles = db.getCount()
    }
    
    // MARK: - Search Debounce
    
    private func setupSearchDebounce() {
        searchCancellable = $searchText
            .debounce(for: .milliseconds(50), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.performSearch(query)
            }
    }
    
    // MARK: - Indexing
    
    func buildIndex(force: Bool = false) {
        indexTask?.cancel()
        
        isIndexing = true
        indexProgress = 0
        indexedFiles = 0
        
        indexTask = Task { [weak self] in
            guard let self = self else { return }
            
            let enabledPaths = self.searchPaths.filter { $0.isEnabled }
            
            // BUG修复3: 如果没有启用任何路径，清空数据库并显示警告
            if enabledPaths.isEmpty {
                await MainActor.run {
                    self.db.clear()
                    self.totalFiles = 0
                    self.isIndexing = false
                    self.results = []
                }
                print("警告: 没有启用的搜索路径，请添加至少一个路径")
                return
            }
            
            var totalScanned = 0
            
            // 清理已禁用路径的数据
            let enabledExpanded = enabledPaths.map { $0.expandedPath }
            self.db.cleanupPaths(enabledExpanded)
            
            for (i, searchPath) in enabledPaths.enumerated() {
                if Task.isCancelled { break }
                
                let count = await self.indexPath(searchPath, force: force)
                totalScanned += count
                
                await MainActor.run {
                    self.indexProgress = Double(i + 1) / Double(enabledPaths.count)
                    self.indexedFiles = totalScanned
                }
            }
            
            await MainActor.run {
                self.isIndexing = false
                self.indexProgress = 1.0
                self.totalFiles = self.db.getCount()
                if self.searchText.isEmpty {
                    self.results = self.db.getRecent(limit: 100)
                } else {
                    self.performSearch(self.searchText)
                }
            }
        }
    }
    
    private func indexPath(_ searchPath: SearchPath, force: Bool) async -> Int {
        let expandedPath = searchPath.expandedPath
        
        // 检查路径是否存在
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: expandedPath, isDirectory: &isDir), isDir.boolValue else {
            print("路径不存在或不是目录: \(expandedPath)")
            return 0
        }
        
        // 检查是否需要重新索引
        if !force, let lastIndexed = searchPath.lastIndexed {
            if let attrs = try? fm.attributesOfItem(atPath: expandedPath),
               let modDate = attrs[.modificationDate] as? Date,
               modDate < lastIndexed {
                return 0
            }
        }
        
        var count = 0
        
        // BUG修复4: 移除 .skipsHiddenFiles 选项，这样可以索引 .openclaw 等隐藏目录
        guard let enumerator = fm.enumerator(
            at: URL(fileURLWithPath: expandedPath),
            includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey, .isRegularFileKey],
            options: []
        ) else { 
            print("无法创建文件枚举器: \(expandedPath)")
            return 0 
        }
        
        db.beginTransaction()
        var batchCount = 0
        
        for case let url as URL in enumerator {
            if Task.isCancelled { break }
            
            let dirName = url.lastPathComponent
            if skipDirectories.contains(dirName) {
                enumerator.skipDescendants()
                continue
            }
            
            guard let values = try? url.resourceValues(
                forKeys: [.isRegularFileKey, .contentModificationDateKey, .fileSizeKey]
            ), values.isRegularFile == true else { continue }
            
            let fileName = url.lastPathComponent
            guard isTextFile(fileName) else { continue }
            
            let filePath = url.path
            let modDate = values.contentModificationDate ?? Date()
            let fileSize = Int64(values.fileSize ?? 0)
            
            let result = SearchResult(
                id: 0,
                name: fileName,
                path: filePath,
                parentPath: url.deletingLastPathComponent().path,
                agent: determineAgent(filePath),
                size: fileSize,
                modifiedDate: modDate,
                category: determineCategory(filePath, fileName: fileName),
                ext: (fileName as NSString).pathExtension.lowercased()
            )
            
            db.insert(file: result)
            count += 1
            batchCount += 1
            
            // 每 1000 条提交一次
            if batchCount >= 1000 {
                db.commit()
                db.beginTransaction()
                batchCount = 0
            }
        }
        
        db.commit()
        
        // 更新最后索引时间
        if let index = searchPaths.firstIndex(where: { $0.id == searchPath.id }) {
            searchPaths[index].lastIndexed = Date()
            saveSearchPaths()
        }
        
        return count
    }
    
    // MARK: - File Watcher
    
    private func startFileWatcher() {
        let paths = searchPaths.filter { $0.isEnabled }.map { $0.expandedPath }
        guard !paths.isEmpty else { return }
        
        var context = FSEventStreamContext()
        context.info = Unmanaged.passUnretained(self).toOpaque()
        
        let callback: FSEventStreamCallback = { _, clientCallBackInfo, numEvents, eventPaths, eventFlags, _ in
            guard let info = clientCallBackInfo else { return }
            let manager = Unmanaged<SearchManager>.fromOpaque(info).takeUnretainedValue()
            
            Task { @MainActor in
                manager.indexTask?.cancel()
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                if !Task.isCancelled {
                    manager.buildIndex()
                }
            }
        }
        
        streamRef = FSEventStreamCreate(
            kCFAllocatorDefault,
            callback,
            &context,
            paths as CFArray,
            FSEventStreamEventId(kFSEventStreamEventIdSinceNow),
            2.0,
            FSEventStreamCreateFlags(kFSEventStreamCreateFlagFileEvents)
        )
        
        if let stream = streamRef {
            // BUG修复5: 使用新的API替代已废弃的FSEventStreamScheduleWithRunLoop
            if #available(macOS 13.0, *) {
                let queue = DispatchQueue(label: "com.jarvis.filewatcher", qos: .utility)
                FSEventStreamSetDispatchQueue(stream, queue)
            } else {
                FSEventStreamScheduleWithRunLoop(stream, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
            }
            FSEventStreamStart(stream)
        }
    }
    
    // MARK: - Search
    
    private func performSearch(_ query: String) {
        guard !query.isEmpty else {
            results = db.getRecent(limit: 100)
            return
        }
        
        isSearching = true
        
        Task {
            let results = db.search(query: query, limit: 200)
            
            await MainActor.run {
                self.results = results
                self.isSearching = false
            }
        }
    }
    
    func clearIndex() {
        db.clear()
        totalFiles = 0
        for i in 0..<searchPaths.count {
            searchPaths[i].lastIndexed = nil
        }
        saveSearchPaths()
        results = []
    }
    
    // MARK: - Helpers
    
    private func isTextFile(_ fileName: String) -> Bool {
        let exts: Set<String> = [
            // 文档
            "md", "txt", "rtf", "doc", "docx", "pages",
            "odt", "ott", "ots", "ods", "odp", "otp",
            // PDF
            "pdf",
            // Office / WPS
            "xls", "xlsx", "xlsm", "xlsb",
            "ppt", "pptx", "pptm",
            "wps", "wpt", "et", "ett",
            // 代码
            "swift", "py", "js", "ts", "jsx", "tsx", "html", "css", "scss",
            "java", "kt", "go", "rs", "rb", "php", "c", "cpp", "h", "hpp",
            // 配置
            "json", "yaml", "yml", "xml", "csv", "toml",
            // 脚本
            "sh", "zsh", "bash", "fish", "ps1", "bat",
            // 其他
            "log", "conf", "config", "ini", "env", "gitignore",
            // 图片
            "jpg", "jpeg", "png", "gif", "bmp", "tiff", "tif", "webp", "heic", "heif", "svg", "ico", "icns",
            // CAD
            "dwg", "dxf", "dwt", "dxb",
            // 压缩
            "zip", "rar", "7z", "tar", "gz",
            // 音视频
            "mp3", "wav", "aac", "flac", "m4a",
            "mp4", "mov", "avi", "mkv", "wmv", "webm",
            // 其他常用
            "sql", "db", "sqlite", "sqlite3",
            "pem", "key", "crt", "cer",
            "mdx", "mm", "mmap"
        ]
        let ext = (fileName as NSString).pathExtension.lowercased()
        return exts.contains(ext) || fileName.hasPrefix(".")
    }
    
    private func determineAgent(_ path: String) -> SearchResult.AgentType {
        let lowerPath = path.lowercased()
        if lowerPath.contains("/fit/") || lowerPath.contains("/健身/") { return .fit }
        if lowerPath.contains("/wealth/") || lowerPath.contains("/财富/") { return .wealth }
        if lowerPath.contains("/mind/") || lowerPath.contains("/心智/") { return .mind }
        if lowerPath.contains("/rel/") || lowerPath.contains("/关系/") { return .rel }
        if lowerPath.contains("/sec/") || lowerPath.contains("/秘书/") { return .sec }
        return .other
    }
    
    private func determineCategory(_ path: String, fileName: String) -> String {
        let lowerPath = path.lowercased()
        let ext = (fileName as NSString).pathExtension.lowercased()
        
        if lowerPath.contains("/documents") { return "文档" }
        if lowerPath.contains("/desktop") { return "桌面" }
        if lowerPath.contains("/downloads") { return "下载" }
        if lowerPath.contains("/workspace") || lowerPath.contains("/project") { return "工作区" }
        
        if ["md", "txt", "pages", "doc", "docx"].contains(ext) { return "文档" }
        if ["swift", "py", "js", "ts", "java", "go", "rs"].contains(ext) { return "代码" }
        if ["json", "yaml", "yml", "xml", "csv"].contains(ext) { return "数据" }
        if ["sh", "zsh", "bash"].contains(ext) { return "脚本" }
        
        return "其他"
    }
}
