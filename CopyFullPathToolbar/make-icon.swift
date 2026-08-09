// Regenerates "Copy Full Path.icns" -- the icon for the Finder toolbar button.
//
//     swift make-icon.swift
//
// Only needed if you want to change the icon; the generated .icns is committed,
// and install.command just copies it into the app bundle. Requires Xcode or the
// Command Line Tools for `swift` (AppKit does the drawing, iconutil packs it).
//
// The design: SF Symbol "clipboard.fill" in white on a blue squircle, with a
// path separator knocked out of the plate. At the 32pt size Finder actually
// draws in the toolbar, busier symbols (doc.on.clipboard and friends) turn to
// mush -- the plate-plus-slash silhouette still reads.

import AppKit

let outICNS = "Copy Full Path.icns"
let workDir = NSTemporaryDirectory() + "copyfullpath-icon.iconset"

let tintTop = NSColor(srgbRed: 0.36, green: 0.64, blue: 0.96, alpha: 1)
let tintBottom = NSColor(srgbRed: 0.13, green: 0.36, blue: 0.82, alpha: 1)

func render(_ size: CGFloat) -> NSBitmapImageRep {
    let px = Int(size)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                               isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: size, height: size)
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current?.imageInterpolation = .high

    // Squircle, inset to leave the breathing room macOS app icons expect.
    let inset = size * 0.09
    let tile = NSRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
    let corner = tile.width * 0.2237
    let squircle = NSBezierPath(roundedRect: tile, xRadius: corner, yRadius: corner)
    NSGradient(colors: [tintTop, tintBottom])!.draw(in: squircle, angle: -90)

    let config = NSImage.SymbolConfiguration(pointSize: tile.width * 0.62, weight: .regular)
        .applying(NSImage.SymbolConfiguration(paletteColors: [.white]))
    guard let clipboard = NSImage(systemSymbolName: "clipboard.fill", accessibilityDescription: nil)?
        .withSymbolConfiguration(config) else {
        FileHandle.standardError.write("missing SF Symbol: clipboard.fill\n".data(using: .utf8)!)
        exit(1)
    }
    let symSize = clipboard.size
    let symRect = NSRect(x: (size - symSize.width) / 2, y: (size - symSize.height) / 2,
                         width: symSize.width, height: symSize.height)
    clipboard.draw(in: symRect)

    // The "/" sits in the plate's lower body so it clears the clip at the top.
    let font = NSFont.monospacedSystemFont(ofSize: tile.width * 0.34, weight: .bold)
    let slash = NSAttributedString(string: "/", attributes: [.font: font,
                                                            .foregroundColor: tintBottom])
    let slashSize = slash.size()
    slash.draw(at: NSPoint(x: symRect.midX - slashSize.width / 2,
                           y: symRect.minY + symRect.height * 0.20))
    return rep
}

let fm = FileManager.default
try? fm.removeItem(atPath: workDir)
try fm.createDirectory(atPath: workDir, withIntermediateDirectories: true)

for (name, size) in [("icon_16x16", 16.0), ("icon_16x16@2x", 32.0),
                     ("icon_32x32", 32.0), ("icon_32x32@2x", 64.0),
                     ("icon_128x128", 128.0), ("icon_128x128@2x", 256.0),
                     ("icon_256x256", 256.0), ("icon_256x256@2x", 512.0),
                     ("icon_512x512", 512.0), ("icon_512x512@2x", 1024.0)] {
    let png = render(size).representation(using: .png, properties: [:])!
    try png.write(to: URL(fileURLWithPath: "\(workDir)/\(name).png"))
}

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", workDir, "-o", outICNS]
try iconutil.run()
iconutil.waitUntilExit()
try? fm.removeItem(atPath: workDir)

guard iconutil.terminationStatus == 0 else { exit(iconutil.terminationStatus) }
print("wrote \(outICNS)")
