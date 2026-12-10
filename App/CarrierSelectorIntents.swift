import AppIntents

struct ReadLastSelectedSIMIntent: AppIntent {
    static var title: LocalizedStringResource = "读取上次选择的 SIM"
    static var description = IntentDescription("通过 LocalDevVPN 连接 iPhone，并读取上次保存的 SIM 选择。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let identity = try await AppModel.shared.connectAndReadLastSelectedSIM()
        return .result(dialog: "已读取上次选择的 SIM：\(identity)")
    }
}

struct SelectCMCCConfigIntent: AppIntent {
    static var title: LocalizedStringResource = "选择中国移动 CMCC_cn 72.0.1"
    static var description = IntentDescription("读取上次选择的 SIM，并在目录中选择中国移动 CMCC_cn 72.0.1。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await AppModel.shared.connectAndSelectProfile(identifier: "com.apple.CMCC_cn", version: "72.0.1")
        return .result(dialog: "已选择 CMCC_cn 72.0.1。请在 CarrierSelector 中确认安装。")
    }
}

struct SelectCarrierLab72Intent: AppIntent {
    static var title: LocalizedStringResource = "选择 CarrierLab 72.0"
    static var description = IntentDescription("读取上次选择的 SIM，并在目录中选择 CarrierLab 72.0。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await AppModel.shared.connectAndSelectProfile(identifier: "com.apple.CarrierLab", version: "72.0")
        return .result(dialog: "已选择 CarrierLab 72.0。请在 CarrierSelector 中确认安装。")
    }
}

struct CarrierSelectorShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        [
        AppShortcut(intent: ReadLastSelectedSIMIntent(), phrases: ["在\(.applicationName)中读取上次选择的 SIM"], shortTitle: "读取上次 SIM", systemImageName: "simcard"),
        AppShortcut(intent: SelectCMCCConfigIntent(), phrases: ["在\(.applicationName)中选择中国移动配置"], shortTitle: "选择 CMCC 72.0.1", systemImageName: "simcard"),
        AppShortcut(intent: SelectCarrierLab72Intent(), phrases: ["在\(.applicationName)中选择 CarrierLab 72.0"], shortTitle: "选择 CarrierLab 72.0", systemImageName: "simcard")
        ]
    }
}
