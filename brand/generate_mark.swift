// Marca de Frescord. Ícono de app y wordmark, dibujados para que el nombre salga bien escrito.
// Desde esta carpeta: swift generate_mark.swift
import AppKit
import CoreText
import Foundation

let space = CGColorSpace(name: CGColorSpace.sRGB)!

func rgba(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [r, g, b, a])!
}

let ink = rgba(0.086, 0.098, 0.118)
let plaster = rgba(0.953, 0.933, 0.894)
let goldLight = rgba(0.996, 0.910, 0.655)
let goldMid = rgba(0.855, 0.655, 0.275)
let goldDeep = rgba(0.620, 0.420, 0.145)
let signal = goldMid

func context(width: Int, height: Int) -> CGContext {
    let ctx = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    return ctx
}

func png(_ ctx: CGContext) -> Data {
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    return rep.representation(using: .png, properties: [:])!
}

func markPieces() -> (stem: CGRect, top: CGRect, mid: CGRect, radius: CGFloat) {
    (
        CGRect(x: 268, y: 250, width: 132, height: 520),
        CGRect(x: 268, y: 638, width: 430, height: 132),
        CGRect(x: 268, y: 456, width: 250, height: 132),
        46
    )
}

func markPath() -> CGPath {
    let pieces = markPieces()
    let path = CGMutablePath()
    for rect in [pieces.stem, pieces.top, pieces.mid] {
        path.addPath(CGPath(roundedRect: rect, cornerWidth: pieces.radius, cornerHeight: pieces.radius, transform: nil))
    }
    return path
}

func dotRect() -> CGRect {
    let mid = markPieces().mid
    let center = CGPoint(x: mid.maxX + 8, y: mid.midY)
    return CGRect(x: center.x - 78, y: center.y - 78, width: 156, height: 156)
}

/// La F en oro metálico. El punto es una moneda más clara, el botón de grabar.
func drawGoldMark(_ ctx: CGContext, in rect: CGRect) {
    let s = rect.width / 1024
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.minY)
    ctx.scaleBy(x: s, y: s)

    ctx.saveGState()
    ctx.addPath(markPath())
    ctx.clip()
    ctx.drawLinearGradient(
        CGGradient(
            colorsSpace: space,
            colors: [goldLight, goldMid, goldDeep] as CFArray,
            locations: [0, 0.42, 1]
        )!,
        start: CGPoint(x: 480, y: 820),
        end: CGPoint(x: 480, y: 220),
        options: []
    )
    ctx.restoreGState()

    let coin = dotRect()
    ctx.saveGState()
    ctx.addEllipse(in: coin)
    ctx.clip()
    ctx.drawRadialGradient(
        CGGradient(
            colorsSpace: space,
            colors: [rgba(1, 0.97, 0.86), goldLight, goldDeep] as CFArray,
            locations: [0, 0.45, 1]
        )!,
        startCenter: CGPoint(x: coin.midX - 18, y: coin.midY + 22),
        startRadius: 4,
        endCenter: CGPoint(x: coin.midX, y: coin.midY),
        endRadius: coin.width / 2,
        options: []
    )
    ctx.restoreGState()
    ctx.restoreGState()
}

/// La F plana, para el wordmark. El punto queda en oro.
func drawMark(_ ctx: CGContext, in rect: CGRect, mark: CGColor, dot: CGColor) {
    let s = rect.width / 1024
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.minY)
    ctx.scaleBy(x: s, y: s)

    ctx.setFillColor(mark)
    ctx.addPath(markPath())
    ctx.fillPath()

    let coin = dotRect()
    ctx.setFillColor(dot)
    ctx.fillEllipse(in: coin)
    ctx.restoreGState()
}

func drawIcon(size: Int) -> Data {
    let ctx = context(width: size, height: size)
    ctx.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
    let tile = CGRect(x: 64, y: 64, width: 896, height: 896)
    let shape = CGPath(roundedRect: tile, cornerWidth: 200, cornerHeight: 200, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -22), blur: 36, color: rgba(0, 0, 0, 0.28))
    ctx.addPath(shape)
    ctx.setFillColor(rgba(0.10, 0.07, 0.05))
    ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(shape)
    ctx.clip()
    ctx.drawLinearGradient(
        CGGradient(
            colorsSpace: space,
            colors: [rgba(0.28, 0.19, 0.10), rgba(0.09, 0.06, 0.04)] as CFArray,
            locations: [0, 1]
        )!,
        start: CGPoint(x: 512, y: 960),
        end: CGPoint(x: 512, y: 64),
        options: []
    )
    drawGoldMark(ctx, in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
    ctx.restoreGState()
    return png(ctx)
}

func drawSymbol(size: Int, mark: CGColor, dot: CGColor) -> Data {
    let ctx = context(width: size, height: size)
    ctx.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
    drawMark(ctx, in: CGRect(x: 40, y: 40, width: 944, height: 944), mark: mark, dot: dot)
    return png(ctx)
}

func drawWordmark(onInk: Bool, background: CGColor?) -> Data {
    let font = NSFont.systemFont(ofSize: 168, weight: .semibold)
    let markColor = onInk ? plaster : ink
    let textColor = onInk ? plaster : ink
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: NSColor(cgColor: textColor)!,
        .kern: -3.2,
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: "Frescord", attributes: attrs))
    var ascent: CGFloat = 0
    var descent: CGFloat = 0
    let textWidth = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, nil))
    let height = 420
    let width = Int((48 + 280 + 56 + textWidth + 64).rounded(.up))
    let ctx = context(width: width, height: height)
    if let background {
        ctx.setFillColor(background)
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }
    drawMark(ctx, in: CGRect(x: 48, y: 70, width: 280, height: 280), mark: markColor, dot: signal)
    let textY = (CGFloat(height) - ascent - descent) / 2 + descent
    ctx.textPosition = CGPoint(x: 384, y: textY)
    CTLineDraw(line, ctx)
    return png(ctx)
}

let out = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
try! drawIcon(size: 1024).write(to: out.appendingPathComponent("icon-1024.png"))
try! drawIcon(size: 512).write(to: out.appendingPathComponent("icon-512.png"))
try! drawIcon(size: 128).write(to: out.appendingPathComponent("icon-128.png"))
try! drawIcon(size: 32).write(to: out.appendingPathComponent("icon-32.png"))
try! drawSymbol(size: 1024, mark: ink, dot: signal).write(to: out.appendingPathComponent("symbol-ink.png"))
try! drawSymbol(size: 1024, mark: plaster, dot: signal).write(to: out.appendingPathComponent("symbol-plaster.png"))
try! drawWordmark(onInk: false, background: nil).write(to: out.appendingPathComponent("wordmark-light.png"))
try! drawWordmark(onInk: false, background: plaster).write(to: out.appendingPathComponent("wordmark-paper.png"))
try! drawWordmark(onInk: true, background: ink).write(to: out.appendingPathComponent("wordmark-dark.png"))
print("listo")
