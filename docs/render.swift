import AppKit

// Compose a product graphic from the app's own --preview output.
let source = NSImage(contentsOfFile: CommandLine.arguments[1])!
let canvas = NSImage(size: NSSize(width: 1600, height: 1000), flipped: false) { _ in
    NSColor(calibratedWhite: 0.06, alpha: 1).setFill()
    NSRect(x: 0, y: 0, width: 1600, height: 1000).fill()
    func text(_ value: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: NSColor, _ weight: NSFont.Weight = .regular) {
        (value as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: [.font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color])
    }
    let muted = NSColor(calibratedWhite: 0.6, alpha: 1)
    text("A LITTLE COFFEE FOR YOUR MAC", 110, 870, 20, .systemOrange, .medium)
    text("caffeina", 100, 660, 150, .white, .bold)
    text("깨어 있어야 할 때, 커피 한 잔.", 110, 600, 34, .white, .medium)
    text("메뉴 막대에서 고르는 절전 방지", 110, 543, 24, muted)
    let cup = NSImage(systemSymbolName: "cup.and.saucer", accessibilityDescription: nil)!.withSymbolConfiguration(.init(paletteColors: [.white]))!
    cup.isTemplate = false
    let cupRect = NSRect(x: 980, y: 630, width: 320, height: 320 * cup.size.height / cup.size.width)
    cup.draw(in: cupRect)
    NSColor.white.setStroke()
    for x: CGFloat in [1090, 1180] {
        let steam = NSBezierPath()
        steam.lineWidth = 12
        steam.lineCapStyle = .round
        steam.move(to: NSPoint(x: x, y: 860))
        steam.curve(to: NSPoint(x: x + 15, y: 910), controlPoint1: NSPoint(x: x - 25, y: 880), controlPoint2: NSPoint(x: x + 40, y: 887))
        steam.stroke()
    }
    NSColor(calibratedWhite: 0.22, alpha: 1).setFill()
    NSRect(x: 110, y: 467, width: 1380, height: 1).fill()
    text("ONE CLICK. YOUR CHOICE.", 110, 398, 18, .systemOrange, .medium)
    text("시스템만 유지", 110, 335, 28, .white, .semibold)
    text("화면까지 켜두기", 110, 279, 28, .white, .semibold)
    text("필요 없을 땐 끄기", 110, 223, 28, .white, .semibold)
    source.draw(in: NSRect(x: 820, y: 160, width: 600, height: 260))
    text("열 상태는 색으로 · 실행 상태는 연기로", 870, 126, 21, muted)
    text("NATIVE macOS APP  /  SWIFT + APPKIT", 110, 65, 17, muted)
    return true
}
let bitmap = NSBitmapImageRep(data: canvas.tiffRepresentation!)!
try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
