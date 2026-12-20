// Draws the Ledge Custom app icon: pure white background with a large, bold black "L".
// Usage: swift scripts/make-icon.swift <output.png>
import AppKit

let size: CGFloat = 1024
let output = CommandLine.arguments.dropFirst().first ?? "icon.png"

let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
    let canvas = NSRect(x: 100, y: 100, width: 824, height: 824)
    let tile = NSBezierPath(roundedRect: canvas, xRadius: 185, yRadius: 185)

    NSGraphicsContext.current?.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.16)
    shadow.shadowBlurRadius = 24
    shadow.shadowOffset = NSSize(width: 0, height: -10)
    shadow.set()
    NSColor.white.setFill()
    tile.fill()
    NSGraphicsContext.current?.restoreGraphicsState()

    NSColor.white.setFill()
    tile.fill()
    NSColor(calibratedWhite: 0, alpha: 0.08).setStroke()
    tile.lineWidth = 4
    tile.stroke()

    let stemWidth: CGFloat = 126
    let baseHeight: CGFloat = 122
    let letterWidth: CGFloat = 390
    let letterHeight: CGFloat = 500
    let originX: CGFloat = (size - letterWidth) / 2 + 12
    let originY: CGFloat = (size - letterHeight) / 2

    let lPath = NSBezierPath()
    lPath.move(to: NSPoint(x: originX, y: originY))
    lPath.line(to: NSPoint(x: originX + letterWidth, y: originY))
    lPath.line(to: NSPoint(x: originX + letterWidth, y: originY + baseHeight))
    lPath.line(to: NSPoint(x: originX + stemWidth, y: originY + baseHeight))
    lPath.line(to: NSPoint(x: originX + stemWidth, y: originY + letterHeight))
    lPath.line(to: NSPoint(x: originX, y: originY + letterHeight))
    lPath.close()

    NSColor.black.setFill()
    lPath.fill()
    return true
}

guard let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try png.write(to: URL(fileURLWithPath: output))
