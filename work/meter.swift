// Считает новые кадры окна и время от нажатия мыши до изменения картинки под курсором.
// meter <pid> <секунд>   Нужна только запись экрана; чужие события не посылает.
import ScreenCaptureKit
import CoreMedia
let pid = pid_t(CommandLine.arguments[1])!, dur = Double(CommandLine.arguments[2])!
let now = { CMTimeGetSeconds(CMClockGetTime(CMClockGetHostTimeClock())) }
final class Out: NSObject, SCStreamOutput {
  var frames: [(Double, [CGRect])] = [], last: UInt64 = 0, redraw = 0
  func stream(_ s: SCStream, didOutputSampleBuffer b: CMSampleBuffer, of t: SCStreamOutputType) {
    guard let a = (CMSampleBufferGetSampleAttachmentsArray(b, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]])?.first,
          let r = a[.status] as? Int, SCFrameStatus(rawValue: r) == .complete else { return }
    let d = (a[.dirtyRects] as? [Any] ?? []).compactMap { CGRect(dictionaryRepresentation: $0 as! CFDictionary) }
    guard !d.isEmpty, let px = CMSampleBufferGetImageBuffer(b) else { return }
    redraw += 1
    CVPixelBufferLockBaseAddress(px, .readOnly); defer { CVPixelBufferUnlockBaseAddress(px, .readOnly) }
    let base = CVPixelBufferGetBaseAddress(px)!, row = CVPixelBufferGetBytesPerRow(px)
    var h: UInt64 = 14695981039346656037
    // ponytail: каждая 2-я строка и 2-й пиксель; изменение в один пиксель может не попасть в счёт
    for y in stride(from: 0, to: CVPixelBufferGetHeight(px), by: 2) {
      let r = (base + y * row).assumingMemoryBound(to: UInt64.self)
      for x in 0..<(CVPixelBufferGetWidth(px) / 2) { h = (h ^ r[x]) &* 1099511628211 }
    }
    if h != last { last = h; frames.append((CMTimeGetSeconds(b.presentationTimeStamp), d)) }
  }
}
_ = CGMainDisplayID()
let c = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
guard let w = c.windows.filter({ $0.owningApplication?.processID == pid }).max(by: { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height }) else { print("окно не найдено"); exit(1) }
let f = SCContentFilter(desktopIndependentWindow: w), k = SCStreamConfiguration()
let sc = CGFloat(f.pointPixelScale)
k.width = Int(w.frame.width * sc); k.height = Int(w.frame.height * sc)
k.minimumFrameInterval = CMTime(value: 1, timescale: 120); k.showsCursor = false; k.queueDepth = 8
let o = Out(), s = SCStream(filter: f, configuration: k, delegate: nil)
try s.addStreamOutput(o, type: .screen, sampleHandlerQueue: DispatchQueue(label: "m"))
try await s.startCapture()
var clicks: [(Double, CGPoint)] = []
let t0 = now()
while now() - t0 < dur {
  let ago = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .leftMouseDown), t = now() - ago
  if t > t0, clicks.last.map({ t - $0.0 > 0.05 }) ?? true { clicks.append((t, CGEvent(source: nil)!.location)) }
  try await Task.sleep(nanoseconds: 1_000_000)
}
try await s.stopCapture()
let ts = o.frames.map { $0.0 }, gaps = zip(ts.dropFirst(), ts).map { ($0 - $1) * 1000 }.sorted()
func q(_ p: Double) -> String { gaps.isEmpty ? "-" : String(format: "%.1f", gaps[min(gaps.count - 1, Int(Double(gaps.count) * p))]) }
print(String(format: "окно %dx%d pt, %.0fx: новых кадров %d (перерисовок %d) за %.1f с = %.1f к/с; интервал p50 %@ p95 %@ max %@ мс", Int(w.frame.width), Int(w.frame.height), sc, ts.count, o.redraw, dur, Double(ts.count) / dur, q(0.5), q(0.95), q(1)))
for (t, p) in clicks {
  let l = CGPoint(x: (p.x - w.frame.minX) * sc, y: (p.y - w.frame.minY) * sc)
  let any = ts.first { $0 > t }, at = o.frames.first { $0.0 > t && $0.1.contains { $0.contains(l) } }?.0
  print(String(format: "клик %.0f,%.0f: первый новый кадр через %.0f мс, под курсором через %.0f мс", p.x, p.y, ((any ?? .nan) - t) * 1000, ((at ?? .nan) - t) * 1000))
}
