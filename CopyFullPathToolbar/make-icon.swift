// Regenerates the Finder toolbar button's icon.
//
//     swift make-icon.swift
//
// Only needed if you want to change the icon; everything it produces is
// committed, so installing needs nothing but the repo. Requires the full Xcode
// (AppKit draws the glyph, `actool` packs the icon) -- Command Line Tools alone
// ship no actool.
//
// Outputs, all beside this file:
//
//   Copy Full Path.icon   the source: one glyph layer over a coloured fill.
//                         Openable in Xcode's Icon Composer to tweak by hand.
//   Assets.car            compiled from it. Holds the light, dark and tinted
//                         renditions macOS 26 picks between.
//   Copy Full Path.icns   flat fallback for macOS 25 and earlier, which has no
//                         appearance variants -- one image for both modes.
//
// The design: a clipboard plate with a path separator knocked clean out of it,
// so the separator shows whatever colour the plate is sitting on. At the 32pt
// size Finder actually draws in the toolbar, busier symbols (doc.on.clipboard
// and friends) turn to mush -- the plate-plus-slash silhouette still reads.
//
// Why an .icon and not just an .icns: .icns holds exactly one image per size,
// so a single file has to serve both appearances. The .icon format is what
// macOS 26 uses to derive genuinely separate light and dark versions (plus the
// tinted one) from the same layer -- the system re-renders the fill per
// appearance and leaves the white glyph alone.

import AppKit
import Foundation

// actool only treats an .icon as the app icon when --app-icon matches its name,
// and it names its output after that too -- so this one string drives the .icon
// source, the .icns, and the CFBundleIconName the installer writes.
let iconName = "Copy Full Path"
let iconDir = "\(iconName).icon"
let assetsDir = "\(iconDir)/Assets"
let glyphName = "clipboard.png"
let outICNS = "\(iconName).icns"

// Base colour of the plate the system builds the fill from. It derives the
// gradient, and the darker variant for dark mode, from this one value.
let tint = (r: 0.16, g: 0.42, b: 0.88)

// Icon Composer works on a 1024pt canvas that the icon shape fills edge to
// edge -- no manual inset here, unlike a hand-drawn .icns.
let canvas: CGFloat = 1024

func renderGlyph() throws -> Data {
    let px = Int(canvas)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                               isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: canvas, height: canvas)
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current?.imageInterpolation = .high

    let config = NSImage.SymbolConfiguration(pointSize: canvas * 0.52, weight: .regular)
        .applying(NSImage.SymbolConfiguration(paletteColors: [.white]))
    guard let clipboard = NSImage(systemSymbolName: "clipboard.fill", accessibilityDescription: nil)?
        .withSymbolConfiguration(config) else {
        throw Err("missing SF Symbol: clipboard.fill")
    }
    let symSize = clipboard.size
    let symRect = NSRect(x: (canvas - symSize.width) / 2, y: (canvas - symSize.height) / 2,
                         width: symSize.width, height: symSize.height)
    clipboard.draw(in: symRect)

    // Knock the "/" out of the plate rather than painting it on: the hole picks
    // up the fill behind it, so it stays legible when the system recolours that
    // fill for dark mode. It sits in the plate's lower body to clear the clip.
    let font = NSFont.monospacedSystemFont(ofSize: canvas * 0.29, weight: .bold)
    let slash = NSAttributedString(string: "/", attributes: [.font: font,
                                                             .foregroundColor: NSColor.white])
    let slashSize = slash.size()
    NSGraphicsContext.current?.compositingOperation = .destinationOut
    slash.draw(at: NSPoint(x: symRect.midX - slashSize.width / 2,
                           y: symRect.minY + symRect.height * 0.20))

    guard let png = rep.representation(using: .png, properties: [:]) else {
        throw Err("could not encode glyph PNG")
    }
    return png
}

struct Err: Error, CustomStringConvertible {
    let description: String
    init(_ d: String) { description = d }
}

func run(_ launchPath: String, _ args: [String]) throws {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: launchPath)
    p.arguments = args
    p.standardOutput = FileHandle.nullDevice
    try p.run()
    p.waitUntilExit()
    guard p.terminationStatus == 0 else {
        throw Err("\(URL(fileURLWithPath: launchPath).lastPathComponent) failed (\(p.terminationStatus))")
    }
}

func actoolPath() throws -> String {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    p.arguments = ["--find", "actool"]
    let pipe = Pipe()
    p.standardOutput = pipe
    p.standardError = FileHandle.nullDevice
    try p.run()
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    let path = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
    guard p.terminationStatus == 0, !path.isEmpty else {
        throw Err("""
            no actool found. It ships with Xcode, not the Command Line Tools.
            Install Xcode, then: sudo xcode-select -s /Applications/Xcode.app
            """)
    }
    return path
}

do {
    let fm = FileManager.default
    try? fm.removeItem(atPath: iconDir)
    try fm.createDirectory(atPath: assetsDir, withIntermediateDirectories: true)
    try renderGlyph().write(to: URL(fileURLWithPath: "\(assetsDir)/\(glyphName)"))

    let fill = String(format: "extended-srgb:%.5f,%.5f,%.5f,1.00000", tint.r, tint.g, tint.b)
    let json = """
        {
          "fill" : {
            "automatic-gradient" : "\(fill)"
          },
          "groups" : [
            {
              "layers" : [
                {
                  "image-name" : "\(glyphName)",
                  "name" : "clipboard"
                }
              ],
              "shadow" : {
                "kind" : "neutral",
                "opacity" : 0.5
              }
            }
          ],
          "supported-platforms" : {
            "circles" : [
              "watchOS"
            ],
            "squares" : [
              "iOS",
              "macOS"
            ]
          }
        }

        """
    try json.write(toFile: "\(iconDir)/icon.json", atomically: true, encoding: .utf8)

    // actool insists on writing into a directory; it emits Assets.car plus a
    // flattened AppIcon.icns for systems that can't read the catalog.
    let staging = NSTemporaryDirectory() + "copyfullpath-icon-build"
    try? fm.removeItem(atPath: staging)
    try fm.createDirectory(atPath: staging, withIntermediateDirectories: true)
    try run(try actoolPath(), [
        iconDir,
        "--compile", staging,
        "--platform", "macosx",
        "--minimum-deployment-target", "13.0",
        "--app-icon", iconName,
        "--output-partial-info-plist", "\(staging)/partial.plist",
    ])

    for name in ["Assets.car", outICNS] {
        try? fm.removeItem(atPath: name)
        try fm.moveItem(atPath: "\(staging)/\(name)", toPath: name)
    }
    try? fm.removeItem(atPath: staging)
    print("wrote \(iconDir), Assets.car, \(outICNS)")
} catch {
    FileHandle.standardError.write("\(error)\n".data(using: .utf8)!)
    exit(1)
}
