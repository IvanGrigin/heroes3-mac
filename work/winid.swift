// Номер самого большого окна процесса: winid <pid>
import CoreGraphics
let pid = Int(CommandLine.arguments[1])!
let l = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String: Any]]
func area(_ w: [String: Any]) -> Double { let b = w["kCGWindowBounds"] as! [String: Double]; return b["Width"]! * b["Height"]! }
if let w = l.filter({ $0["kCGWindowOwnerPID"] as? Int == pid }).max(by: { area($0) < area($1) }) { print(w["kCGWindowNumber"]!) }
