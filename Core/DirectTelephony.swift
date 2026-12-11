import Foundation
import CoreFoundation

enum DirectTelephonyMetric: String, CaseIterable {
    case context, imsVoice, imsSMS, imsConnection, attached, nrSA, nrNSA
    var title: String {
        switch self {
        case .context: return "数据连接"
        case .imsVoice: return "IMS 语音"
        case .imsSMS: return "SMS в IMS"
        case .imsConnection: return "Соединение IMS"
        case .attached: return "Регистрация для передачи данных"
        case .nrSA: return "Передача данных 5G SA"
        case .nrNSA: return "Передача данных 5G NSA"
        }
    }
}

struct DirectTelephonyReading: Identifiable {
    enum Status: String { case value, error, empty, unsupported, signature, exception, invalid }
    let slot: Int
    let metric: DirectTelephonyMetric
    let status: Status
    let value: Bool?
    let code: Int?
    let domain: String?
    let date: Date
    var id: String { "\(slot).\(metric.rawValue)" }
    var text: String {
        guard status == .value, let value else {
            switch status {
            case .error: return code.map { "错误码 \($0)" } ?? "请求失败"
            case .unsupported: return "此 iOS 版本不支持"
            case .empty: return "无数据"
            case .signature, .invalid: return "响应格式未知"
            case .exception: return "无法执行请求"
            case .value: return "无数据"
            }
        }
        switch metric {
        case .imsVoice, .imsSMS, .attached: return value ? "已注册" : "未注册"
        case .imsConnection: return value ? "有" : "未检测到"
        default: return value ? "是" : "否"
        }
    }
    var reportLine: String {
        var result = "SIM \(slot + 1) · \(metric.title)：\(text)"
        if let code { result += "；错误码 \(code)（\(domain ?? "other")）" }
        return result
    }
    static func decode(_ raw: [[String: Any]]) -> [Self] {
        var seen = Set<String>()
        return raw.prefix(16).compactMap { row in
            guard let slot = row["slot"] as? Int, (0...2).contains(slot),
                  let name = row["metric"] as? String, let metric = DirectTelephonyMetric(rawValue: name),
                  let state = row["status"] as? String, let status = Status(rawValue: state),
                  let date = row["date"] as? Date, seen.insert("\(slot).\(name)").inserted else { return nil }
            let number = row["value"] as? NSNumber
            let bool = number.flatMap { CFGetTypeID($0) == CFBooleanGetTypeID() ? $0.boolValue : nil }
            let domains = ["kCTErrorDomain", "CTErrorDomain", "NSCocoaErrorDomain", "NSPOSIXErrorDomain", "NSOSStatusErrorDomain"]
            let domain = (row["domain"] as? String).flatMap { domains.contains($0) ? $0 : nil } ?? "other"
            return Self(slot: slot, metric: metric, status: status == .value && bool == nil ? .invalid : status,
                        value: status == .value ? bool : nil, code: status == .error ? row["code"] as? Int : nil,
                        domain: status == .error ? domain : nil, date: date)
        }
    }
}

/// Cancels subsequent calls and late delivery; an in-flight synchronous OS call cannot be interrupted.
final class DirectTelephonyCancellation: @unchecked Sendable {
    private let lock = NSLock()
    private var stopped = false
    var isCancelled: Bool { lock.lock(); defer { lock.unlock() }; return stopped }
    func cancel() { lock.lock(); stopped = true; lock.unlock() }
}

