//
//  JARVIS_MenuApp.swift
//  JARVIS Menu
//

import SwiftUI

@main
struct JARVIS_MenuApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var statusBarMenu: NSMenu!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 创建菜单栏图标
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "cpu.fill", accessibilityDescription: "JARVIS")
            // 左键点击
            button.action = #selector(handleClick)
            button.target = self
            // 右键菜单
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        
        // 创建右键菜单
        createStatusBarMenu()
        
        // 创建弹出窗口
        popover = NSPopover()
        popover.contentSize = NSSize(width: 520, height: 420)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: SearchView(onQuit: { [weak self] in
                self?.quitApp()
            })
        )
        
        // 注册全局快捷键
        setupGlobalShortcut()
    }
    
    func createStatusBarMenu() {
        statusBarMenu = NSMenu()
        
        let openItem = NSMenuItem(
            title: "打开 JARVIS Search",
            action: #selector(togglePopover),
            keyEquivalent: ""
        )
        openItem.target = self
        statusBarMenu.addItem(openItem)
        
        statusBarMenu.addItem(NSMenuItem.separator())
        
        let settingsItem = NSMenuItem(
            title: "设置...",
            action: #selector(openSettings),
            keyEquivalent: ","
        )
        settingsItem.target = self
        statusBarMenu.addItem(settingsItem)
        
        statusBarMenu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(
            title: "退出 JARVIS Search",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        statusBarMenu.addItem(quitItem)
    }
    
    @objc func handleClick() {
        guard let event = NSApp.currentEvent else { return }
        
        if event.type == .rightMouseUp {
            // 右键显示菜单
            statusItem.menu = statusBarMenu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
        } else {
            // 左键切换弹出窗口
            togglePopover()
        }
    }
    
    @objc func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                NotificationCenter.default.post(name: .init("focusSearch"), object: nil)
            }
        }
    }
    
    @objc func openSettings() {
        if !popover.isShown {
            togglePopover()
        }
        NotificationCenter.default.post(name: .init("openSettings"), object: nil)
    }
    
    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    func setupGlobalShortcut() {
        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
            if event.modifierFlags.contains([.command, .shift]) && event.keyCode == 38 {
                self.togglePopover()
            }
        }
    }
}
