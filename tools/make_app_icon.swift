#!/usr/bin/env swift
//
//  make_app_icon.swift
//  액자 + 산 모양 앱 아이콘을 그려 AppIcon.appiconset의 모든 크기 PNG를 만든다.
//
//  사용법: swift tools/make_app_icon.swift
//

import AppKit

let outDir = "PhotoFrameWidget/Assets.xcassets/AppIcon.appiconset"

func color(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
  NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
          green: CGFloat((hex >> 8) & 0xFF) / 255,
          blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}

/// 1024 기준 좌표로 아이콘을 그린다.
func drawIcon(in ctx: CGContext) {
  // macOS 아이콘 그리드: 1024 캔버스 안 824 크기 본체, 그림자 여백 포함
  let body = CGRect(x: 100, y: 100, width: 824, height: 824)

  // 1) 그림자 + 나무 액자 테두리
  ctx.saveGState()
  ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: color(0x000000, 0.35).cgColor)
  let framePath = CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil)
  ctx.addPath(framePath)
  ctx.setFillColor(color(0x8A5A34).cgColor)
  ctx.fillPath()
  ctx.restoreGState()

  ctx.saveGState()
  ctx.addPath(framePath)
  ctx.clip()
  let wood = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                        colors: [color(0xB07A4A).cgColor, color(0x7A4A28).cgColor] as CFArray,
                        locations: [0, 1])!
  ctx.drawLinearGradient(wood, start: CGPoint(x: body.minX, y: body.maxY),
                         end: CGPoint(x: body.maxX, y: body.minY), options: [])

  // 나뭇결: 살짝 휘어진 가는 줄
  ctx.setStrokeColor(color(0x5E3A1F, 0.22).cgColor)
  ctx.setLineWidth(3)
  for i in 0..<14 {
    let y = body.minY + 30 + CGFloat(i) * 58
    ctx.move(to: CGPoint(x: body.minX, y: y))
    ctx.addCurve(to: CGPoint(x: body.maxX, y: y + 14),
                 control1: CGPoint(x: body.minX + 280, y: y + 22),
                 control2: CGPoint(x: body.maxX - 300, y: y - 18))
  }
  ctx.strokePath()
  ctx.restoreGState()

  // 금색 장식 몰딩: 바깥 테두리 안쪽을 따라 이중선
  let gold = color(0xE9C46A), goldDark = color(0xB8892E)
  let outerTrim = body.insetBy(dx: 22, dy: 22)
  ctx.addPath(CGPath(roundedRect: outerTrim, cornerWidth: 165, cornerHeight: 165, transform: nil))
  ctx.setStrokeColor(gold.cgColor)
  ctx.setLineWidth(7)
  ctx.strokePath()
  let beadTrim = body.insetBy(dx: 40, dy: 40)
  ctx.addPath(CGPath(roundedRect: beadTrim, cornerWidth: 145, cornerHeight: 145, transform: nil))
  ctx.setStrokeColor(goldDark.cgColor)
  ctx.setLineWidth(3)
  ctx.setLineDash(phase: 0, lengths: [2, 14])
  ctx.setLineCap(.round)
  ctx.setLineWidth(8)
  ctx.strokePath()
  ctx.setLineDash(phase: 0, lengths: [])

  // 네 모서리 장식(꽃잎 4장 + 가운데 보석) 과 각 변 가운데 다이아몬드
  func rosette(at c: CGPoint, r: CGFloat) {
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 4, color: color(0x000000, 0.35).cgColor)
    ctx.setFillColor(gold.cgColor)
    for k in 0..<4 {
      let a = CGFloat(k) * .pi / 2 + .pi / 4
      let pc = CGPoint(x: c.x + cos(a) * r * 0.55, y: c.y + sin(a) * r * 0.55)
      ctx.fillEllipse(in: CGRect(x: pc.x - r * 0.42, y: pc.y - r * 0.42, width: r * 0.84, height: r * 0.84))
    }
    ctx.restoreGState()
    ctx.setFillColor(goldDark.cgColor)
    ctx.fillEllipse(in: CGRect(x: c.x - r * 0.42, y: c.y - r * 0.42, width: r * 0.84, height: r * 0.84))
    ctx.setFillColor(color(0xC0392B).cgColor)
    ctx.fillEllipse(in: CGRect(x: c.x - r * 0.26, y: c.y - r * 0.26, width: r * 0.52, height: r * 0.52))
    ctx.setFillColor(color(0xFFFFFF, 0.6).cgColor)
    ctx.fillEllipse(in: CGRect(x: c.x - r * 0.14, y: c.y + r * 0.02, width: r * 0.14, height: r * 0.14))
  }
  func diamond(at c: CGPoint, w: CGFloat, h: CGFloat) {
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 4, color: color(0x000000, 0.35).cgColor)
    ctx.beginPath()
    ctx.move(to: CGPoint(x: c.x, y: c.y + h / 2)); ctx.addLine(to: CGPoint(x: c.x + w / 2, y: c.y))
    ctx.addLine(to: CGPoint(x: c.x, y: c.y - h / 2)); ctx.addLine(to: CGPoint(x: c.x - w / 2, y: c.y))
    ctx.closePath()
    ctx.setFillColor(gold.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
  }
  let ci: CGFloat = 74
  for c in [CGPoint(x: body.minX + ci, y: body.minY + ci), CGPoint(x: body.maxX - ci, y: body.minY + ci),
            CGPoint(x: body.minX + ci, y: body.maxY - ci), CGPoint(x: body.maxX - ci, y: body.maxY - ci)] {
    rosette(at: c, r: 34)
  }
  let mid: CGFloat = 39
  diamond(at: CGPoint(x: body.midX, y: body.maxY - mid), w: 64, h: 30)
  diamond(at: CGPoint(x: body.midX, y: body.minY + mid), w: 64, h: 30)
  diamond(at: CGPoint(x: body.minX + mid, y: body.midY), w: 30, h: 64)
  diamond(at: CGPoint(x: body.maxX - mid, y: body.midY), w: 30, h: 64)

  // 2) 안쪽 베벨(살짝 어두운 단) + 금색 안쪽 테
  let bevel = body.insetBy(dx: 78, dy: 78)
  ctx.addPath(CGPath(roundedRect: bevel.insetBy(dx: -6, dy: -6), cornerWidth: 76, cornerHeight: 76, transform: nil))
  ctx.setFillColor(gold.cgColor)
  ctx.fillPath()
  ctx.addPath(CGPath(roundedRect: bevel, cornerWidth: 70, cornerHeight: 70, transform: nil))
  ctx.setFillColor(color(0x5E3A1F).cgColor)
  ctx.fillPath()

  // 3) 매트(흰 여백)
  let mat = bevel.insetBy(dx: 14, dy: 14)
  ctx.addPath(CGPath(roundedRect: mat, cornerWidth: 58, cornerHeight: 58, transform: nil))
  ctx.setFillColor(color(0xF6F1E7).cgColor)
  ctx.fillPath()

  // 4) 사진 영역: 하늘 + 해 + 산
  let photo = mat.insetBy(dx: 52, dy: 52)
  ctx.saveGState()
  ctx.addPath(CGPath(roundedRect: photo, cornerWidth: 26, cornerHeight: 26, transform: nil))
  ctx.clip()

  let sky = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                       colors: [color(0x6FB7F0).cgColor, color(0xCDE9FB).cgColor] as CFArray,
                       locations: [0, 1])!
  ctx.drawLinearGradient(sky, start: CGPoint(x: 0, y: photo.maxY),
                         end: CGPoint(x: 0, y: photo.minY), options: [])

  // 해
  let sun = CGRect(x: photo.maxX - 150, y: photo.maxY - 150, width: 88, height: 88)
  ctx.setFillColor(color(0xFFD45C).cgColor)
  ctx.fillEllipse(in: sun)

  func mountain(_ pts: [CGPoint], _ fill: NSColor) {
    ctx.beginPath()
    ctx.move(to: pts[0])
    pts.dropFirst().forEach { ctx.addLine(to: $0) }
    ctx.closePath()
    ctx.setFillColor(fill.cgColor)
    ctx.fillPath()
  }
  let w = photo.width, h = photo.height, x0 = photo.minX, y0 = photo.minY
  // 뒤쪽 산
  mountain([CGPoint(x: x0 + w * 0.30, y: y0),
            CGPoint(x: x0 + w * 0.68, y: y0 + h * 0.66),
            CGPoint(x: x0 + w * 1.05, y: y0)], color(0x4F8A6B))
  // 앞쪽 큰 산
  let peak = CGPoint(x: x0 + w * 0.34, y: y0 + h * 0.80)
  mountain([CGPoint(x: x0 - w * 0.05, y: y0), peak, CGPoint(x: x0 + w * 0.78, y: y0)], color(0x2F6B4F))
  // 눈 덮인 봉우리
  let snowDepth: CGFloat = 0.26
  let leftBase = CGPoint(x: x0 - w * 0.05, y: y0), rightBase = CGPoint(x: x0 + w * 0.78, y: y0)
  func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
    CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
  }
  let sl = lerp(peak, leftBase, snowDepth), sr = lerp(peak, rightBase, snowDepth)
  mountain([peak, sr,
            CGPoint(x: sr.x - (sr.x - sl.x) * 0.3, y: sr.y + 18),
            CGPoint(x: (sl.x + sr.x) / 2, y: sl.y - 6),
            CGPoint(x: sl.x + (sr.x - sl.x) * 0.25, y: sl.y + 20),
            sl], color(0xFFFFFF))
  ctx.restoreGState()

  // 5) 액자 윗면 하이라이트
  ctx.saveGState()
  ctx.addPath(framePath)
  ctx.setStrokeColor(color(0xFFFFFF, 0.18).cgColor)
  ctx.setLineWidth(6)
  ctx.strokePath()
  ctx.restoreGState()
}

func renderPNG(pixels: Int) -> Data {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                             bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                             colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  let gctx = NSGraphicsContext(bitmapImageRep: rep)!
  let ctx = gctx.cgContext
  ctx.interpolationQuality = .high
  ctx.setShouldAntialias(true)
  ctx.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
  drawIcon(in: ctx)
  gctx.flushGraphics()
  return rep.representation(using: .png, properties: [:])!
}

let specs: [(size: Int, scale: Int)] = [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2),
                                        (256, 1), (256, 2), (512, 1), (512, 2)]
var images: [[String: String]] = []
for spec in specs {
  let px = spec.size * spec.scale
  let name = "icon_\(spec.size)x\(spec.size)\(spec.scale == 2 ? "@2x" : "").png"
  try! renderPNG(pixels: px).write(to: URL(fileURLWithPath: "\(outDir)/\(name)"))
  images.append(["filename": name, "idiom": "mac", "scale": "\(spec.scale)x", "size": "\(spec.size)x\(spec.size)"])
}
let json: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
let data = try! JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys])
try! data.write(to: URL(fileURLWithPath: "\(outDir)/Contents.json"))
print("아이콘 \(specs.count)개 생성 → \(outDir)")
