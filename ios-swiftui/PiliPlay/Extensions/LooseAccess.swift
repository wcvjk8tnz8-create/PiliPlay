import Foundation

/// Loose 类型的安全读取。
///
/// Core/Models.swift 里 `LooseString` / `LooseInt` 只暴露 `value`；
/// `.string` / `.int` 是加在 `Optional<Loose...>` 上的扩展，一旦经过
/// optional chaining 就会落到非 Optional 上而编译失败。
/// 这里统一用 guard let 先解包，绝不写 `?.value` 反模式。
func looseStr(_ v: LooseString?) -> String {
    guard let x = v, let s = x.value else { return "" }
    return s
}

func looseNum(_ v: LooseInt?) -> Int {
    guard let x = v, let n = x.value else { return 0 }
    return n
}

func looseStrList(_ v: [LooseString]?) -> [String] {
    guard let list = v else { return [] }
    return list.compactMap { item in item.value }
}

func looseNumList(_ v: [LooseInt]?) -> [Int] {
    guard let list = v else { return [] }
    return list.compactMap { item in item.value }
}

/// 从任意 JSON 字典里取字符串（接口字段可能是 String / Int / NSNumber）
func jsonStr(_ dict: [String: Any]?, _ key: String) -> String {
    guard let d = dict, let v = d[key] else { return "" }
    if let s = v as? String { return s }
    if let n = v as? NSNumber { return n.stringValue }
    return ""
}

func jsonInt(_ dict: [String: Any]?, _ key: String) -> Int {
    guard let d = dict, let v = d[key] else { return 0 }
    if let n = v as? NSNumber { return n.intValue }
    if let s = v as? String { return Int(s) ?? 0 }
    return 0
}

func jsonDict(_ dict: [String: Any]?, _ key: String) -> [String: Any] {
    guard let d = dict, let v = d[key] as? [String: Any] else { return [:] }
    return v
}

func jsonList(_ dict: [String: Any]?, _ key: String) -> [[String: Any]] {
    guard let d = dict, let v = d[key] as? [[String: Any]] else { return [] }
    return v
}
