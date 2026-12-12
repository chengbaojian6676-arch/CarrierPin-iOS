import Foundation

/// Experimental, field-only PNR transplant. It deliberately does not alter any other
/// carrier setting or manufacture Apple signatures.
enum CarrierPNRMerge {
    static let key = "PhoneNumberRegistrationGatewayAddress"

    static func apply(sourceFiles: [(String, Data)], targetFiles: [(String, Data)],
                      hardware: String) throws -> (files: [(String, Data)], addresses: [String]) {
        let sourceInfo = try info(sourceFiles)
        let targetInfo = try info(targetFiles)
        guard sourceInfo["CFBundleIdentifier"] as? String == "com.apple.SingTel_sg",
              targetInfo["CFBundleIdentifier"] as? String == "com.apple.CarrierLab",
              sourceInfo["CFBundleVersion"] as? String == (targetInfo["CFBundleVersion"] as? String) else {
            throw CarrierError.message("PNR 合并已拒绝：来源必须是同版本 SingTel_sg，目标必须是 CarrierLab。")
        }
        let sourceCarrierData = try requiredFile("carrier.plist", in: sourceFiles)
        let targetCarrierData = try requiredFile("carrier.plist", in: targetFiles)
        guard let sourceCarrier = try plistDictionary(sourceCarrierData),
              var targetCarrier = try plistDictionary(targetCarrierData) else {
            throw CarrierError.message("PNR 合并失败：carrier.plist 不是有效字典。")
        }

        // The gateway is normally in carrier.plist. Also inspect the exact board override
        // so the implementation remains correct if a carrier moves the key there.
        let board = hardware.lowercased().hasSuffix("ap") ? String(hardware.dropLast(2)) : hardware
        let overrideData = sourceFiles.first(where: { $0.0 == "overrides_\\(board).plist" })?.1
        let override = try overrideData.flatMap { try plistDictionary($0) }
        // Match the catalog generator's merge rule: a board-specific override wins over base.
        let candidates: [Any?] = [override?[key], sourceCarrier[key]]
        guard let gateway = candidates.compactMap({ $0 }).first(where: { value in
            if let single = value as? String { return !single.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            if let array = value as? [String] {
                return !array.isEmpty && array.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            }
            return false
        }) else {
            throw CarrierError.message("Singtel 同型号配置中没有有效的 PNR 网关字段；未修改 CarrierLab。")
        }
        let addresses: [String]
        if let single = gateway as? String { addresses = [single] }
        else if let array = gateway as? [String] { addresses = array }
        else { throw CarrierError.message("Singtel PNR 字段类型不是字符串或字符串数组。") }

        targetCarrier[key] = gateway
        let patched = try PropertyListSerialization.data(fromPropertyList: targetCarrier,
            format: targetCarrierData.starts(with: Data("bplist".utf8)) ? .binary : .xml, options: 0)
        let output = targetFiles.map { ($0.0, $0.0 == "carrier.plist" ? patched : $0.1) }
        return (output, addresses)
    }

    private static func info(_ files: [(String, Data)]) throws -> [String: Any] {
        guard let data = files.first(where: { $0.0 == "Info.plist" })?.1,
              let value = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
            throw CarrierError.message("PNR 合并失败：缺少有效 Info.plist。")
        }
        return value
    }
    private static func requiredFile(_ name: String, in files: [(String, Data)]) throws -> Data {
        guard let data = files.first(where: { $0.0 == name })?.1 else {
            throw CarrierError.message("PNR 合并失败：缺少 \\(name)。")
        }
        return data
    }
    private static func plistDictionary(_ data: Data) throws -> [String: Any]? {
        try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
    }
}
