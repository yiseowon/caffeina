import AppKit

struct CaffeineMode: Equatable {
    let title: String
    let arguments: [String]
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let modes = [
        CaffeineMode(title: "기본 절전 방지 (caffeinate)", arguments: []),
        CaffeineMode(title: "화면 켜두기 (caffeinate -d)", arguments: ["-d"]),
        CaffeineMode(title: "유휴 잠자기 방지 (caffeinate -i)", arguments: ["-i"]),
        CaffeineMode(title: "전원 연결 중 유지 (caffeinate -s)", arguments: ["-s"]),
        CaffeineMode(title: "디스크 잠자기 방지 (caffeinate -m)", arguments: ["-m"]),
        CaffeineMode(title: "시스템 + 화면 유지 (caffeinate -di)", arguments: ["-d", "-i"])
    ]
    private var statusItem: NSStatusItem!
    private var process: Process?
    private var activeMode: CaffeineMode?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(showMenu)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        NotificationCenter.default.addObserver(self, selector: #selector(updateIcon), name: ProcessInfo.thermalStateDidChangeNotification, object: nil)
        updateIcon()
    }

    @objc private func showMenu() {
        let menu = NSMenu()
        let header = NSMenuItem(title: "절전 방지 모드 선택", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())
        for mode in modes {
            let item = NSMenuItem(title: mode.title, action: #selector(selectMode(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = mode.arguments
            item.state = activeMode == mode ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())
        let off = NSMenuItem(title: "끄기", action: #selector(stop), keyEquivalent: "")
        off.target = self
        off.state = activeMode == nil ? .on : .off
        menu.addItem(off)
        menu.addItem(.separator())
        menu.addItem(withTitle: "caffeina 종료", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func selectMode(_ sender: NSMenuItem) {
        guard let args = sender.representedObject as? [String], let mode = modes.first(where: { $0.arguments == args }) else { return }
        stop()
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        task.arguments = args
        do {
            try task.run()
            process = task
            activeMode = mode
        } catch {
            process = nil
            activeMode = nil
        }
        updateIcon()
    }

    @objc private func stop() {
        process?.terminate()
        process = nil
        activeMode = nil
        updateIcon()
    }

    @objc private func updateIcon() {
        statusItem.button?.image = Self.icon(thermal: ProcessInfo.processInfo.thermalState, enabled: activeMode != nil)
        statusItem.button?.toolTip = activeMode.map { "\($0.title) 실행 중" } ?? "절전 방지 꺼짐"
    }

    static func icon(thermal: ProcessInfo.ThermalState, enabled: Bool) -> NSImage {
        let color: NSColor = thermal == .fair ? .systemOrange : (thermal == .serious || thermal == .critical ? .systemRed : .white)
        let base = NSImage(systemSymbolName: "cup.and.saucer", accessibilityDescription: "caffeina")!
        let image = NSImage(size: NSSize(width: 22, height: 22), flipped: false) { _ in
            // Preserve the symbol's proportions and center the cup in both states.
            let height = min(17.5, 22 * base.size.height / base.size.width)
            let width = height * base.size.width / base.size.height
            let cupRect = NSRect(x: (22 - width) / 2, y: (22 - height) / 2, width: width, height: height)
            base.draw(in: cupRect)
            color.setFill()
            cupRect.fill(using: .sourceAtop)
            guard enabled else { return true }
            color.setStroke()
            let smoke = NSBezierPath()
            smoke.lineWidth = 1.4
            smoke.lineCapStyle = .round
            smoke.move(to: NSPoint(x: 8, y: 17))
            smoke.curve(to: NSPoint(x: 10, y: 21), controlPoint1: NSPoint(x: 6.5, y: 18.5), controlPoint2: NSPoint(x: 11.5, y: 19))
            smoke.move(to: NSPoint(x: 13, y: 17))
            smoke.curve(to: NSPoint(x: 15, y: 21), controlPoint1: NSPoint(x: 11.5, y: 18.5), controlPoint2: NSPoint(x: 16.5, y: 19))
            smoke.stroke()
            return true
        }
        image.isTemplate = false
        return image
    }
}

@main
@MainActor
struct caffeinaApp {
    private static let delegate = AppDelegate()

    static func main() {
        if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "--preview" {
            let preview = NSImage(size: NSSize(width: 600, height: 260), flipped: false) { _ in
                NSColor(calibratedWhite: 0.06, alpha: 1).setFill()
                NSRect(x: 0, y: 0, width: 600, height: 260).fill()
                let states: [ProcessInfo.ThermalState] = [.nominal, .fair, .serious]
                for (index, state) in states.enumerated() {
                    let x = CGFloat(index * 200)
                    AppDelegate.icon(thermal: state, enabled: false).draw(in: NSRect(x: x + 67, y: 150, width: 66, height: 66))
                    AppDelegate.icon(thermal: state, enabled: true).draw(in: NSRect(x: x + 67, y: 55, width: 66, height: 66))
                    (["정상", "따뜻함", "뜨거움"][index] as NSString).draw(at: NSPoint(x: x + 72, y: 20), withAttributes: [.font: NSFont.systemFont(ofSize: 17), .foregroundColor: NSColor.white])
                }
                return true
            }
            let bitmap = NSBitmapImageRep(data: preview.tiffRepresentation!)!
            try! bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
            print("Rendered nominal/fair/serious using app icon renderer. Current thermal state: \(ProcessInfo.processInfo.thermalState.rawValue)")
            return
        }
        let app = NSApplication.shared
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
