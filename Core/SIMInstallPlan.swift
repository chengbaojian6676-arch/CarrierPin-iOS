import Foundation

/// Stores only hashed SIM selectors so a two-line install can resume safely.
struct SIMInstallPlan: Codable {
    struct Selection: Codable, Equatable {
        let path: String
        let identifier: String
        let version: String
    }

    var deviceHash: String?
    var selections: [String: Selection] = [:]
    var confirmedSelectors: Set<String> = []

    private static let key = "installation.simPlan.v1"
    var isEmpty: Bool { selections.isEmpty && confirmedSelectors.isEmpty }

    static func load(from defaults: UserDefaults = .standard) -> SIMInstallPlan {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Self.self, from: $0) } ?? Self()
    }

    func save(to defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.key)
    }

    mutating func bind(to device: DeviceSnapshot) {
        let hash = InstallReceipt.hash(device.udid)
        guard deviceHash != hash else { return }
        deviceHash = hash
        selections = [:]
        confirmedSelectors = []
    }

    func selection(for line: SIMLine, device: DeviceSnapshot) -> Selection? {
        guard deviceHash == InstallReceipt.hash(device.udid),
              let selector = line.selector else { return nil }
        return selections[InstallReceipt.hash(selector)]
    }

    func profile(for line: SIMLine, device: DeviceSnapshot, catalog: [CarrierProfile]) -> CarrierProfile? {
        guard let selection = selection(for: line, device: device) else { return nil }
        return catalog.first {
            $0.path == selection.path && $0.identifier == selection.identifier && $0.version == selection.version
        }
    }

    func isConfirmed(_ line: SIMLine, device: DeviceSnapshot) -> Bool {
        guard deviceHash == InstallReceipt.hash(device.udid), let selector = line.selector else { return false }
        return confirmedSelectors.contains(InstallReceipt.hash(selector))
    }

    mutating func select(_ profile: CarrierProfile, for line: SIMLine, device: DeviceSnapshot) {
        bind(to: device)
        guard let selector = line.selector else { return }
        let hash = InstallReceipt.hash(selector)
        selections[hash] = Selection(path: profile.path, identifier: profile.identifier, version: profile.version)
        confirmedSelectors.remove(hash)
    }

    mutating func confirm(_ receipt: InstallReceipt) {
        guard deviceHash == receipt.deviceHash else { return }
        confirmedSelectors.insert(receipt.selectorHash)
    }

    func nextLine(in device: DeviceSnapshot, after receipt: InstallReceipt? = nil) -> SIMLine? {
        guard deviceHash == InstallReceipt.hash(device.udid) else { return device.lines.first }
        let startIndex = receipt.flatMap { pending in
            device.lines.firstIndex(where: { pending.matches(device: device, line: $0) })
        }.map { $0 + 1 } ?? 0
        let ordered = Array(device.lines.dropFirst(startIndex)) + Array(device.lines.prefix(startIndex))
        return ordered.first { line in
            guard let selector = line.selector else { return false }
            return !confirmedSelectors.contains(InstallReceipt.hash(selector))
        }
    }
}

