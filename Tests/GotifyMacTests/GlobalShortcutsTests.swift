import AppKit
import Carbon
import Foundation
import Testing
@testable import GotifyMac

@MainActor
final class FakeHotKeyRegistrar: HotKeyRegistering {
    var onPress: ((ShortcutAction) -> Void)?
    var active: [ShortcutAction: KeyboardShortcutBinding] = [:]
    var rejected: KeyboardShortcutBinding?

    func register(_ binding: KeyboardShortcutBinding, for action: ShortcutAction) throws {
        if binding == rejected || active.values.contains(binding) {
            throw ShortcutError.registration(-9878)
        }
        active[action] = binding
    }

    func unregister(_ action: ShortcutAction) { active[action] = nil }
    func stop() { active = [:] }
}

@Suite struct ShortcutConfigTests {
    @Test func missingShortcutUsesDefault() throws {
        let config = try JSONDecoder().decode(AppConfig.self, from: Data("{}".utf8))
        #expect(config.togglePanelShortcut == .togglePanel)
    }

    @Test func clearedShortcutStaysCleared() throws {
        var config = AppConfig.default
        config.togglePanelShortcut = nil
        let loaded = try JSONDecoder().decode(AppConfig.self, from: JSONEncoder().encode(config))
        #expect(loaded.togglePanelShortcut == nil)
    }

    @Test func malformedBindingDoesNotDiscardOtherConfig() throws {
        let json = #"{"serverURL":"https://example.test","togglePanelShortcut":{"keyCode":"invalid"}}"#
        let config = try JSONDecoder().decode(AppConfig.self, from: Data(json.utf8))
        #expect(config.serverURL == "https://example.test")
        #expect(config.togglePanelShortcut == nil)
    }

    @Test func validationRejectsBareAndUnsupportedKeys() {
        #expect(!KeyboardShortcutBinding(keyCode: 5, modifiers: 0).isValid)
        #expect(!KeyboardShortcutBinding(keyCode: 5, modifiers: 512).isValid)
        #expect(!KeyboardShortcutBinding(keyCode: 999, modifiers: KeyboardShortcutBinding.togglePanel.modifiers).isValid)
        #expect(KeyboardShortcutBinding.togglePanel.isValid)
    }
}

@MainActor @Suite struct PanelShortcutTests {
    private func key(_ keyCode: Int = kVK_ANSI_S, characters: String = "s",
                     modifiers: NSEvent.ModifierFlags = [], type: NSEvent.EventType = .keyDown,
                     isRepeat: Bool = false) throws -> NSEvent {
        try #require(NSEvent.keyEvent(with: type, location: .zero, modifierFlags: modifiers,
                                      timestamp: 0, windowNumber: 0, context: nil,
                                      characters: characters, charactersIgnoringModifiers: characters,
                                      isARepeat: isRepeat, keyCode: UInt16(keyCode)))
    }

    @Test func physicalSWorksAcrossInputSourcesAndCapsLock() throws {
        for event in try [key(), key(characters: "ㄋ"), key(characters: "S", modifiers: .capsLock)] {
            var presses = 0
            let handled = MenuBarController.handlePanelKeyDown(event) { presses += 1 }
            #expect(handled)
            #expect(presses == 1)
        }
    }

    @Test func otherKeysAndCombinationsPassThrough() throws {
        let modifiers: [NSEvent.ModifierFlags] = [.command, .control, .option, .shift, .function, [.control, .option]]
        let events = try modifiers.map { try key(modifiers: $0) } + [key(kVK_ANSI_R, characters: "r"), key(type: .keyUp)]
        for event in events {
            let handled = MenuBarController.handlePanelKeyDown(event) { Issue.record("Unexpected mark-all-read") }
            #expect(!handled)
        }
    }

    @Test func holdingSOnlyMarksOnce() throws {
        var presses = 0
        for event in try [key(), key(isRepeat: true), key(isRepeat: true)] {
            let handled = MenuBarController.handlePanelKeyDown(event) { presses += 1 }
            #expect(handled)
        }
        #expect(presses == 1)
    }
}

@MainActor @Suite struct GlobalShortcutsTests {
    private let custom = KeyboardShortcutBinding(keyCode: 0, modifiers: KeyboardShortcutBinding.togglePanel.modifiers)

    @Test func onlyRegistersAndDispatchesPanelToggle() {
        let registrar = FakeHotKeyRegistrar()
        var actions: [ShortcutAction] = []
        let shortcuts = GlobalShortcuts(registrar: registrar, save: { _ in }, perform: { actions.append($0) })
        shortcuts.start(config: .default)
        #expect(registrar.active == [.togglePanel: .togglePanel])
        registrar.onPress?(.togglePanel)
        #expect(actions == [.togglePanel])
        shortcuts.stop()
        #expect(registrar.active.isEmpty)
    }

    @Test(arguments: [kVK_ANSI_R, kVK_ANSI_S])
    func legacyMarkAllReadShortcutIsIgnoredAndNotSavedAgain(keyCode: Int) throws {
        let json = """
        {"togglePanelShortcut":{"keyCode":\(custom.keyCode),"modifiers":\(custom.modifiers)},
         "markAllReadShortcut":{"keyCode":\(keyCode),"modifiers":\(custom.modifiers)},"lastReadMessageID":42}
        """
        let config = try JSONDecoder().decode(AppConfig.self, from: Data(json.utf8))
        let registrar = FakeHotKeyRegistrar()
        let shortcuts = GlobalShortcuts(registrar: registrar, save: { _ in }, perform: { _ in })
        shortcuts.start(config: config)
        #expect(registrar.active == [.togglePanel: custom])
        #expect(config.lastReadMessageID == 42)
        let encoded = try JSONEncoder().encode(config)
        #expect(!String(decoding: encoded, as: UTF8.self).contains("markAllReadShortcut"))
    }

    @Test func bareSIsRejectedAsGlobalShortcutWithoutSaving() {
        let registrar = FakeHotKeyRegistrar()
        var saves = 0
        let shortcuts = GlobalShortcuts(registrar: registrar, save: { _ in saves += 1 }, perform: { _ in })
        shortcuts.start(config: .default)
        shortcuts.update(.togglePanel, to: KeyboardShortcutBinding(keyCode: UInt32(kVK_ANSI_S), modifiers: 0))
        #expect(saves == 0)
        #expect(registrar.active[.togglePanel] == .togglePanel)
        #expect(shortcuts.errors[.togglePanel] != nil)
    }

    @Test func registrationFailureRestoresPreviousBinding() {
        let registrar = FakeHotKeyRegistrar()
        registrar.rejected = custom
        var saves = 0
        let shortcuts = GlobalShortcuts(registrar: registrar, save: { _ in saves += 1 }, perform: { _ in })
        shortcuts.start(config: .default)
        shortcuts.update(.togglePanel, to: custom)
        #expect(saves == 0)
        #expect(shortcuts.bindings[.togglePanel] == .togglePanel)
        #expect(registrar.active == [.togglePanel: .togglePanel])
    }

    @Test func saveFailureRestoresPreviousBinding() {
        let registrar = FakeHotKeyRegistrar()
        let shortcuts = GlobalShortcuts(registrar: registrar, save: { _ in throw CocoaError(.fileWriteNoPermission) }, perform: { _ in })
        shortcuts.start(config: .default)
        shortcuts.update(.togglePanel, to: custom)
        #expect(shortcuts.bindings[.togglePanel] == .togglePanel)
        #expect(registrar.active[.togglePanel] == .togglePanel)
        #expect(shortcuts.errors[.togglePanel]?.contains("保存失败") == true)
    }

    @Test func changingAndClearingSaveAndUpdateRegistration() {
        let registrar = FakeHotKeyRegistrar()
        var saved: [ShortcutAction: KeyboardShortcutBinding] = [:]
        let shortcuts = GlobalShortcuts(registrar: registrar, save: { saved = $0 }, perform: { _ in })
        shortcuts.start(config: .default)
        shortcuts.update(.togglePanel, to: custom)
        #expect(saved[.togglePanel] == custom)
        #expect(registrar.active[.togglePanel] == custom)
        shortcuts.update(.togglePanel, to: nil)
        #expect(saved[.togglePanel] == nil)
        #expect(registrar.active.isEmpty)
    }

    @Test func startupFailureReportsUnavailablePanelShortcut() {
        let registrar = FakeHotKeyRegistrar()
        registrar.rejected = .togglePanel
        let shortcuts = GlobalShortcuts(registrar: registrar, save: { _ in }, perform: { _ in })
        shortcuts.start(config: .default)
        #expect(registrar.active.isEmpty)
        #expect(shortcuts.errors[.togglePanel] != nil)
    }

    @Test func emptyStoreDoesNotResetPersistedReadWatermark() {
        var config = AppConfig.default
        config.lastReadMessageID = 42
        let model = AppModel(autoStart: false, initialConfig: config)
        model.markAllRead()
        #expect(model.config.lastReadMessageID == 42)
    }

    @Test func markAllReadPersistsCurrentMaximum() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("config.json")
        var store = MessageStore()
        _ = store.insert(GotifyMessage(id: 12, appid: 1, title: "Test", message: "Test", priority: 1, date: Date()))
        let model = AppModel(autoStart: false, initialStore: store, configURL: url)
        #expect(model.hasUnread)
        model.markAllRead()
        #expect(!model.hasUnread)
        #expect(AppConfig.load(from: url).lastReadMessageID == 12)
    }

    @Test func savingShortcutsPreservesConfigWithoutReconnecting() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("config.json")
        var config = AppConfig.default
        config.serverURL = "https://example.test"
        config.lastReadMessageID = 42
        let model = AppModel(autoStart: false, initialConfig: config, configURL: url)
        try model.saveShortcuts([.togglePanel: custom])
        let loaded = AppConfig.load(from: url)
        #expect(loaded.serverURL == config.serverURL)
        #expect(loaded.lastReadMessageID == 42)
        #expect(loaded.togglePanelShortcut == custom)
        #expect(model.isRefreshing == false)
    }
}
