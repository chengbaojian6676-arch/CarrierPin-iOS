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
    static var title: LocalizedStringResource = "选择中国移动 CMCC_cn 73.0"
    static var description = IntentDescription("读取上次选择的 SIM，在运营商配置搜索中输入 CMCC_cn 并选择 73.0 版本。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await AppModel.shared.connectAndSelectProfile(identifier: "com.apple.CMCC_cn", version: "73.0", searchQuery: "CMCC_cn")
        return .result(dialog: "已在 CMCC_cn 搜索结果中选择 73.0。请在 CarrierSelector 中确认安装。")
    }
}

struct SelectCarrierLab73Intent: AppIntent {
    static var title: LocalizedStringResource = "选择 CarrierLab 73.0"
    static var description = IntentDescription("读取上次选择的 SIM，在运营商配置搜索中输入 CarrierLab 并选择 73.0 版本。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await AppModel.shared.connectAndSelectProfile(identifier: "com.apple.CarrierLab", version: "73.0", searchQuery: "CarrierLab")
        return .result(dialog: "已在 CarrierLab 搜索结果中选择 73.0。请在 CarrierSelector 中确认安装。")
    }
}

struct CarrierSelectorShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: ReadLastSelectedSIMIntent(), phrases: ["在\(.applicationName)中读取上次选择的 SIM"], shortTitle: "读取上次 SIM", systemImageName: "simcard")
        AppShortcut(intent: SelectCMCCConfigIntent(), phrases: ["在\(.applicationName)中选择中国移动配置"], shortTitle: "选择 CMCC_cn 73.0", systemImageName: "simcard")
        AppShortcut(intent: SelectCarrierLab73Intent(), phrases: ["在\(.applicationName)中选择 CarrierLab 73.0"], shortTitle: "选择 CarrierLab 73.0", systemImageName: "simcard")
    }
}
