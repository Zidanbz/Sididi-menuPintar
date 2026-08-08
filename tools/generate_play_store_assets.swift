import AppKit
import Foundation

private let fileManager = FileManager.default
private let projectRoot = URL(fileURLWithPath: fileManager.currentDirectoryPath)
private let logoDirectory = projectRoot
    .appendingPathComponent("SIDIDI-fe/assets/logo", isDirectory: true)
private let outputDirectory = projectRoot
    .appendingPathComponent("SIDIDI-fe/release/playstore-assets", isDirectory: true)

private func loadImage(named name: String) throws -> NSImage {
    let url = logoDirectory.appendingPathComponent(name)
    guard let image = NSImage(contentsOf: url) else {
        throw NSError(
            domain: "SIDIDIPlayStoreAssets",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: "Tidak dapat membaca \(url.path)"]
        )
    }
    return image
}

private func makeCanvas(width: Int, height: Int) throws -> NSBitmapImageRep {
    guard let representation = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: width,
        pixelsHigh: height,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        throw NSError(
            domain: "SIDIDIPlayStoreAssets",
            code: 2,
            userInfo: [NSLocalizedDescriptionKey: "Tidak dapat membuat kanvas PNG"]
        )
    }
    return representation
}

private func render(
    width: Int,
    height: Int,
    draw: () -> Void
) throws -> NSBitmapImageRep {
    let representation = try makeCanvas(width: width, height: height)
    guard let context = NSGraphicsContext(bitmapImageRep: representation) else {
        throw NSError(
            domain: "SIDIDIPlayStoreAssets",
            code: 3,
            userInfo: [NSLocalizedDescriptionKey: "Tidak dapat membuat graphics context"]
        )
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    draw()
    context.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()
    return representation
}

private func savePNG(_ representation: NSBitmapImageRep, named name: String) throws {
    guard let data = representation.representation(using: .png, properties: [:]) else {
        throw NSError(
            domain: "SIDIDIPlayStoreAssets",
            code: 4,
            userInfo: [NSLocalizedDescriptionKey: "Tidak dapat membuat data PNG"]
        )
    }
    try data.write(to: outputDirectory.appendingPathComponent(name), options: .atomic)
}

private func saveJPEG(_ representation: NSBitmapImageRep, named name: String) throws {
    guard let data = representation.representation(
        using: .jpeg,
        properties: [.compressionFactor: 0.94]
    ) else {
        throw NSError(
            domain: "SIDIDIPlayStoreAssets",
            code: 5,
            userInfo: [NSLocalizedDescriptionKey: "Tidak dapat membuat data JPEG"]
        )
    }
    try data.write(to: outputDirectory.appendingPathComponent(name), options: .atomic)
}

private func drawEllipse(_ rect: NSRect, color: NSColor) {
    color.setFill()
    NSBezierPath(ovalIn: rect).fill()
}

private func generateAppIcon(symbolSource: NSImage) throws {
    let representation = try render(width: 512, height: 512) {
        let canvas = NSRect(x: 0, y: 0, width: 512, height: 512)
        NSGradient(
            starting: NSColor(deviceRed: 0.96, green: 0.99, blue: 0.97, alpha: 1),
            ending: NSColor(deviceRed: 1.0, green: 0.96, blue: 0.86, alpha: 1)
        )?.draw(in: canvas, angle: -45)

        drawEllipse(
            NSRect(x: -80, y: 330, width: 250, height: 250),
            color: NSColor(deviceRed: 0.03, green: 0.45, blue: 0.36, alpha: 0.08)
        )
        drawEllipse(
            NSRect(x: 372, y: -45, width: 180, height: 180),
            color: NSColor(deviceRed: 1.0, green: 0.77, blue: 0.10, alpha: 0.12)
        )

        // Mengambil hanya simbol mangkuk, daun, jantung, dan denyut dari logo resmi.
        // Koordinat sumber memakai origin kiri-bawah AppKit.
        let sourceRect = NSRect(x: 125, y: 105, width: 555, height: 445)
        let destinationRect = NSRect(x: 40, y: 82, width: 432, height: 346)
        symbolSource.draw(
            in: destinationRect,
            from: sourceRect,
            operation: .sourceOver,
            fraction: 1,
            respectFlipped: true,
            hints: [.interpolation: NSImageInterpolation.high]
        )
    }

    try savePNG(representation, named: "sididi-app-icon-512.png")
}

private func generateFeatureGraphic(fullLogo: NSImage) throws {
    let representation = try render(width: 1024, height: 500) {
        let canvas = NSRect(x: 0, y: 0, width: 1024, height: 500)
        NSGradient(
            starting: NSColor(deviceRed: 0.91, green: 0.98, blue: 0.94, alpha: 1),
            ending: NSColor(deviceRed: 1.0, green: 0.95, blue: 0.83, alpha: 1)
        )?.draw(in: canvas, angle: 0)

        drawEllipse(
            NSRect(x: -130, y: 245, width: 390, height: 390),
            color: NSColor(deviceRed: 0.0, green: 0.33, blue: 0.27, alpha: 0.09)
        )
        drawEllipse(
            NSRect(x: 820, y: -105, width: 310, height: 310),
            color: NSColor(deviceRed: 0.93, green: 0.24, blue: 0.20, alpha: 0.06)
        )
        drawEllipse(
            NSRect(x: 820, y: 325, width: 130, height: 130),
            color: NSColor(deviceRed: 1.0, green: 0.76, blue: 0.08, alpha: 0.16)
        )

        let line = NSBezierPath()
        line.move(to: NSPoint(x: 0, y: 82))
        line.curve(
            to: NSPoint(x: 1024, y: 100),
            controlPoint1: NSPoint(x: 330, y: 155),
            controlPoint2: NSPoint(x: 690, y: 22)
        )
        NSColor(deviceRed: 0.0, green: 0.42, blue: 0.34, alpha: 0.10).setStroke()
        line.lineWidth = 18
        line.stroke()

        // Logo resmi tetap utuh dan tidak digambar ulang.
        fullLogo.draw(
            in: NSRect(x: 92, y: 65, width: 840, height: 383),
            from: .zero,
            operation: .sourceOver,
            fraction: 1,
            respectFlipped: true,
            hints: [.interpolation: NSImageInterpolation.high]
        )
    }

    try saveJPEG(representation, named: "sididi-feature-graphic-1024x500.jpg")
}

do {
    try fileManager.createDirectory(
        at: outputDirectory,
        withIntermediateDirectories: true,
        attributes: nil
    )
    try? fileManager.removeItem(
        at: outputDirectory.appendingPathComponent("sididi-feature-graphic-1024x500.png")
    )
    try generateAppIcon(symbolSource: loadImage(named: "logo1.png"))
    try generateFeatureGraphic(fullLogo: loadImage(named: "logo2.png"))
    print(outputDirectory.path)
} catch {
    fputs("Gagal membuat aset Play Store: \(error.localizedDescription)\n", stderr)
    exit(1)
}
