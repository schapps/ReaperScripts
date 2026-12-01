// winlist <pid>: prints the on-screen windows owned by <pid>, front to back,
// as "id<TAB>x,y,w,h<TAB>title". Used by `rt shot` to capture REAPER's own
// windows by id (screencapture -l), so other apps on top never end up in a shot.
import CoreGraphics
import Foundation

guard CommandLine.arguments.count > 1, let pid = Int32(CommandLine.arguments[1]) else {
  FileHandle.standardError.write("usage: winlist <pid>\n".data(using: .utf8)!)
  exit(2)
}
let opts: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
let list = (CGWindowListCopyWindowInfo(opts, kCGNullWindowID) as? [[String: Any]]) ?? []
for w in list {
  guard (w[kCGWindowOwnerPID as String] as? Int32) == pid else { continue }
  let id = w[kCGWindowNumber as String] as? Int ?? 0
  let name = (w[kCGWindowName as String] as? String ?? "").replacingOccurrences(of: "\t", with: " ")
  let b = w[kCGWindowBounds as String] as? [String: Double] ?? [:]
  print("\(id)\t\(Int(b["X"] ?? 0)),\(Int(b["Y"] ?? 0)),\(Int(b["Width"] ?? 0)),\(Int(b["Height"] ?? 0))\t\(name)")
}
