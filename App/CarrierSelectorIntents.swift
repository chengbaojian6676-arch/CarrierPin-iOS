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
    static var title: LocalizedStringResource = "自动安装中国移动 CMCC_cn 73.0"
    static var description = IntentDescription("读取上次选择的 SIM，按设备型号搜索 CMCC_cn 73.0；若配置包未下载则先下载，然后跳过应用内确认并自动发送安装。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let status = try await AppModel.shared.connectAndInstallProfile(identifier: "com.apple.CMCC_cn", version: "73.0", searchQuery: "CMCC_cn")
        return .result(dialog: IntentDialog(stringLiteral: status))
    }
}

struct SelectCarrierLab73Intent: AppIntent {
    static var title: LocalizedStringResource = "自动安装 CarrierLab 73.0"
    static var description = IntentDescription("读取上次选择的 SIM，按设备型号搜索 CarrierLab 73.0；若配置包未下载则先下载，然后跳过应用内确认并自动发送安装。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let status = try await AppModel.shared.connectAndInstallProfile(identifier: "com.apple.CarrierLab", version: "73.0", searchQuery: "CarrierLab")
        return .result(dialog: IntentDialog(stringLiteral: status))
    }
}

struct CarrierSelectorShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: ReadLastSelectedSIMIntent(), phrases: ["在\(.applicationName)中读取上次选择的 SIM"], shortTitle: "读取上次 SIM", systemImageName: "simcard")
        AppShortcut(intent: SelectCMCCConfigIntent(), phrases: ["在\(.applicationName)中自动安装中国移动配置"], shortTitle: "自动安装 CMCC_cn 73.0", systemImageName: "simcard")
        AppShortcut(intent: SelectCarrierLab73Intent(), phrases: ["在\(.applicationName)中自动安装 CarrierLab 73.0"], shortTitle: "自动安装 CarrierLab 73.0", systemImageName: "simcard")
    }
}
