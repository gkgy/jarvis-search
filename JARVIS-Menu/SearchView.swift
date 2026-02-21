//
//  SearchView.swift
//  JARVIS Menu - High Performance Version
//

import SwiftUI

struct SearchView: View {
    @StateObject private var searchManager = SearchManager()
    @State private var selectedFilter: AgentFilter = .all
    @State private var showSettings = false
    @FocusState private var isSearchFocused: Bool
    
    var onQuit: (() -> Void)? = nil
    
    enum AgentFilter: String, CaseIterable {
        case all = "全部"
        case sec = "秘书"
        case fit = "健身"
        case wealth = "财富"
        case mind = "心智"
        case rel = "关系"
    }
    
    private var filteredResults: [SearchResult] {
        switch selectedFilter {
        case .all:
            return searchManager.results
        case .sec:
            return searchManager.results.filter { $0.agent == .sec }
        case .fit:
            return searchManager.results.filter { $0.agent == .fit }
        case .wealth:
            return searchManager.results.filter { $0.agent == .wealth }
        case .mind:
            return searchManager.results.filter { $0.agent == .mind }
        case .rel:
            return searchManager.results.filter { $0.agent == .rel }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 搜索栏
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16))
                
                TextField("搜索文件...", text: $searchManager.searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .focused($isSearchFocused)
                    .font(.system(size: 15))
                
                if searchManager.isSearching || searchManager.isIndexing {
                    ProgressView()
                        .scaleEffect(0.6)
                        .frame(width: 16, height: 16)
                } else if !searchManager.searchText.isEmpty {
                    Button(action: { searchManager.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // 关闭窗口按钮
                Button(action: { closeWindow() }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.secondary)
                        .font(.system(size: 12))
                }
                .buttonStyle(PlainButtonStyle())
                .help("关闭窗口 (Esc)")
            }
            .padding(10)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
            .padding(.horizontal, 12)
            .padding(.top, 12)
            
            // 过滤器和设置
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(AgentFilter.allCases, id: \.self) { filter in
                            FilterButton(
                                title: filter.rawValue,
                                isSelected: selectedFilter == filter,
                                count: countForFilter(filter),
                                action: { selectedFilter = filter }
                            )
                        }
                    }
                }
                
                Spacer()
                
                Button(action: { showSettings = true }) {
                    Image(systemName: "gear")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            
            // 索引进度条
            if searchManager.isIndexing {
                VStack(spacing: 2) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.secondary.opacity(0.2))
                                .frame(height: 3)
                            
                            Rectangle()
                                .fill(Color.accentColor)
                                .frame(width: geo.size.width * searchManager.indexProgress, height: 3)
                        }
                    }
                    .frame(height: 3)
                    
                    HStack {
                        Text("正在索引 \(searchManager.indexedFiles) 个文件...")
                        Spacer()
                        Text("\(Int(searchManager.indexProgress * 100))%")
                    }
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
                }
                .padding(.bottom, 4)
            }
            
            Divider()
            
            // 虚拟列表搜索结果
            if filteredResults.isEmpty && !searchManager.searchText.isEmpty {
                Spacer()
                VStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary.opacity(0.5))
                    Text("未找到相关文件")
                        .foregroundColor(.secondary)
                    Text("尝试其他关键词或添加更多搜索路径")
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.7))
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(filteredResults) { result in
                            SearchResultRow(result: result)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    openFile(result.path)
                                }
                                .contextMenu {
                                    Button("在 Finder 中显示") {
                                        showInFinder(result.path)
                                    }
                                    Button("复制路径") {
                                        copyPath(result.path)
                                    }
                                    Divider()
                                    Button("复制文件名") {
                                        copyPath(result.name)
                                    }
                                }
                        }
                    }
                }
                .frame(maxHeight: .infinity)
            }
            
            // 底部状态栏
            HStack(spacing: 12) {
                Text("\(filteredResults.count) / \(searchManager.totalFiles) 文件")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                HStack(spacing: 10) {
                    Button(action: { showSettings = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "folder.badge.gear")
                                .font(.caption)
                            Text("\(searchManager.searchPaths.filter { $0.isEnabled }.count) 位置")
                                .font(.caption)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help("管理搜索路径")
                    
                    Button(action: { searchManager.buildIndex() }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help("刷新索引")
                    .disabled(searchManager.isIndexing)
                    
                    Divider()
                        .frame(height: 12)
                    
                    // 退出按钮
                    Button(action: { onQuit?() }) {
                        Image(systemName: "power")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help("退出应用 (⌘+Q)")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(NSColor.controlBackgroundColor))
        }
        .frame(width: 520, height: 420)
        .onAppear {
            isSearchFocused = true
            searchManager.buildIndex()
        }
        .onReceive(NotificationCenter.default.publisher(for: .init("focusSearch"))) { _ in
            isSearchFocused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .init("openSettings"))) { _ in
            showSettings = true
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(searchManager: searchManager, onQuit: onQuit)
        }
    }
    
    func closeWindow() {
        NSApp.keyWindow?.close()
    }
    
    private func countForFilter(_ filter: AgentFilter) -> Int {
        switch filter {
        case .all:
            return searchManager.results.count
        case .sec:
            return searchManager.results.filter { $0.agent == .sec }.count
        case .fit:
            return searchManager.results.filter { $0.agent == .fit }.count
        case .wealth:
            return searchManager.results.filter { $0.agent == .wealth }.count
        case .mind:
            return searchManager.results.filter { $0.agent == .mind }.count
        case .rel:
            return searchManager.results.filter { $0.agent == .rel }.count
        }
    }
    
    func openFile(_ path: String) {
        let url = URL(fileURLWithPath: path)
        NSWorkspace.shared.open(url)
    }
    
    func showInFinder(_ path: String) {
        NSWorkspace.shared.selectFile(path, inFileViewerRootedAtPath: "")
    }
    
    func copyPath(_ path: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(path, forType: .string)
    }
}

// MARK: - Filter Button

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 9))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(isSelected ? Color.white.opacity(0.3) : Color.secondary.opacity(0.2))
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(isSelected ? Color.accentColor : Color.clear)
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Search Result Row

struct SearchResultRow: View {
    let result: SearchResult
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: iconForFile(result.ext))
                .foregroundColor(colorForCategory(result.category))
                .frame(width: 22)
                .font(.system(size: 16))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(result.name)
                    .font(.system(size: 13))
                    .lineLimit(1)
                    .truncationMode(.middle)
                
                HStack(spacing: 6) {
                    Text(result.category)
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.secondary.opacity(0.12))
                        .cornerRadius(3)
                    
                    if result.agent != .other {
                        Text(result.agent.rawValue)
                            .font(.system(size: 9))
                            .foregroundColor(colorForAgent(result.agent))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(colorForAgent(result.agent).opacity(0.15))
                            .cornerRadius(3)
                    }
                    
                    Text(shortenPath(result.parentPath))
                        .font(.system(size: 10))
                        .foregroundColor(.secondary.opacity(0.8))
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 1) {
                Text(result.sizeString)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                
                Text(formatDate(result.modifiedDate))
                    .font(.system(size: 9))
                    .foregroundColor(.secondary.opacity(0.7))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.clear)
        .contentShape(Rectangle())
    }
    
    private func shortenPath(_ path: String) -> String {
        let home = NSString(string: "~").expandingTildeInPath
        return path.replacingOccurrences(of: home, with: "~")
            .replacingOccurrences(of: "/Users/" + NSUserName(), with: "~")
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    private func iconForFile(_ ext: String) -> String {
        switch ext {
        case "md": return "doc.text"
        case "txt": return "text.alignleft"
        case "swift": return "swift"
        case "py": return "terminal"
        case "js", "ts": return "j.square"
        case "json": return "curlybraces"
        case "html": return "globe"
        case "css", "scss": return "paintbrush"
        case "sh", "zsh", "bash": return "terminal.fill"
        case "pdf": return "doc.richtext"
        case "doc", "docx", "pages": return "doc.text.image"
        case "xls", "xlsx", "numbers": return "tablecells"
        case "ppt", "pptx", "key": return "play.rectangle"
        case "jpg", "jpeg", "png", "gif", "webp": return "photo"
        case "mp4", "mov", "avi": return "film"
        case "mp3", "wav", "aac": return "music.note"
        case "zip", "rar", "7z", "tar", "gz": return "archivebox"
        default: return "doc"
        }
    }
    
    private func colorForAgent(_ agent: SearchResult.AgentType) -> Color {
        switch agent {
        case .sec: return .blue
        case .fit: return .green
        case .wealth: return .orange
        case .mind: return .purple
        case .rel: return .pink
        case .other: return .gray
        }
    }
    
    private func colorForCategory(_ category: String) -> Color {
        switch category {
        case "文档": return .blue
        case "代码": return .orange
        case "数据": return .green
        case "脚本": return .purple
        case "工作区": return .cyan
        default: return .gray
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @ObservedObject var searchManager: SearchManager
    @Environment(\.dismiss) var dismiss
    @State private var newPath = ""
    @State private var newPathName = ""
    @State private var showSkipDirEditor = false
    var onQuit: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("搜索设置")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button("完成") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
            }
            .padding(.bottom, 8)
            
            // 搜索路径设置
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("搜索路径")
                        .font(.headline)
                    
                    Spacer()
                    
                    Text("\(searchManager.totalFiles) 文件已索引")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Text("启用以下位置进行搜索：")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
            // 路径列表
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach($searchManager.searchPaths) { $path in
                            HStack {
                                Toggle("", isOn: $path.isEnabled)
                                    .toggleStyle(CheckboxToggleStyle())
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    TextField("名称", text: $path.name)
                                        .textFieldStyle(.plain)
                                        .font(.system(size: 13))
                                    Text(path.path)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                                
                                Spacer()
                                
                                Button(action: {
                                    if let index = searchManager.searchPaths.firstIndex(where: { $0.id == path.id }) {
                                        searchManager.removeSearchPath(at: index)
                                    }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red.opacity(0.8))
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(Color(nsColor: .controlBackgroundColor))
                            .cornerRadius(6)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .frame(height: 160)
                
                // 添加新路径
                HStack(spacing: 8) {
                    VStack(spacing: 4) {
                        TextField("路径名称", text: $newPathName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .font(.system(size: 12))
                        
                        HStack {
                            TextField("文件夹路径", text: $newPath)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.system(size: 12))
                            
                            Button("浏览...") {
                                selectFolder()
                            }
                            .font(.system(size: 11))
                        }
                    }
                    
                    Button("添加") {
                        if !newPath.isEmpty {
                            let name = newPathName.isEmpty ? newPath : newPathName
                            searchManager.addSearchPath(newPath, name: name)
                            newPath = ""
                            newPathName = ""
                        }
                    }
                    .disabled(newPath.isEmpty)
                }
                
                // 快速添加
                HStack(spacing: 6) {
                    QuickAddButton(title: "文档", path: "~/Documents")
                    QuickAddButton(title: "桌面", path: "~/Desktop")
                    QuickAddButton(title: "下载", path: "~/Downloads")
                    QuickAddButton(title: "Home", path: "~")
                }
                .environmentObject(searchManager)
            }
            
            Divider()
            
            // 跳过目录设置
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("跳过目录")
                        .font(.headline)
                    
                    Spacer()
                    
                    Button("编辑") {
                        showSkipDirEditor = true
                    }
                    .font(.caption)
                }
                
                Text("索引时跳过以下目录，提升性能：")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                FlowLayout(spacing: 6) {
                    ForEach(Array(searchManager.skipDirectories).sorted(), id: \.self) { dir in
                        Text(dir)
                            .font(.system(size: 10))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.secondary.opacity(0.15))
                            .cornerRadius(4)
                    }
                }
            }
            
            Spacer()
            
            // 底部按钮
            HStack {
                Button("退出应用") {
                    dismiss()
                    onQuit?()
                }
                .foregroundColor(.red)
                
                Spacer()
                
                Button("清除索引") {
                    clearIndex()
                }
                .foregroundColor(.orange)
                
                Button("重建索引") {
                    searchManager.buildIndex(force: true)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(searchManager.isIndexing)
            } // VStack
        } // ScrollView (was removed)
        .padding(20)
        .padding(20)
        .frame(width: 480, height: 520)
        .sheet(isPresented: $showSkipDirEditor) {
            SkipDirEditorView(skipDirectories: $searchManager.skipDirectories)
        }
    }
    
    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK, let url = panel.url {
            newPath = url.path
            if newPathName.isEmpty {
                newPathName = url.lastPathComponent
            }
        }
    }
    
    private func clearIndex() {
        // 清除数据库
        let dbPath = NSString(string: "~/.jarvis_search.db").expandingTildeInPath
        try? FileManager.default.removeItem(atPath: dbPath)
        
        // 重置所有路径的最后索引时间
        for i in 0..<searchManager.searchPaths.count {
            searchManager.searchPaths[i].lastIndexed = nil
        }
        searchManager.saveSearchPaths()
        
        // 重建索引
        searchManager.buildIndex(force: true)
    }
}

// MARK: - Quick Add Button

struct QuickAddButton: View {
    let title: String
    let path: String
    @EnvironmentObject var searchManager: SearchManager
    
    var body: some View {
        Button(action: {
            if !searchManager.searchPaths.contains(where: { $0.path == path }) {
                searchManager.addSearchPath(path, name: title)
            }
        }) {
            Text("+ \(title)")
                .font(.system(size: 11))
        }
        .buttonStyle(LinkButtonStyle())
        .disabled(searchManager.searchPaths.contains(where: { $0.path == path }))
    }
}

// MARK: - Skip Directory Editor

struct SkipDirEditorView: View {
    @Binding var skipDirectories: Set<String>
    @Environment(\.dismiss) var dismiss
    @State private var newDir = ""
    
    var body: some View {
        VStack(spacing: 16) {
            Text("管理跳过目录")
                .font(.headline)
            
            List {
                ForEach(Array(skipDirectories).sorted(), id: \.self) { dir in
                    HStack {
                        Text(dir)
                        Spacer()
                        Button(action: {
                            skipDirectories.remove(dir)
                        }) {
                            Image(systemName: "xmark")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .frame(height: 200)
            
            HStack {
                TextField("新目录名", text: $newDir)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("添加") {
                    if !newDir.isEmpty {
                        skipDirectories.insert(newDir)
                        newDir = ""
                    }
                }
                .disabled(newDir.isEmpty)
            }
            
            HStack {
                Spacer()
                Button("完成") {
                    dismiss()
                }
            }
        }
        .padding(20)
        .frame(width: 350, height: 350)
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: x, y: y))
                x += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }
            
            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}
