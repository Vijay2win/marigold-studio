import SwiftUI

/// Draws a coloring outline for a generated scene page. Design rules,
/// learned from looking at the first version: few elements, big
/// shapes, smooth curves everywhere, thick rounded strokes, and
/// closed regions a child can actually color inside. If it looks
/// busy, it is wrong.
struct SceneOutlineView: View {
    let page: ColoringPage

    var body: some View {
        if case .classic(let template) = page.kind {
            TemplateOutlineView(template: template)
        } else {
            Canvas { context, size in
                var scene = Scene(context: context, size: size, seed: page.seed)
                scene.draw(kind: page.kind)
            }
        }
    }
}

/// Deterministic pseudo-random generator (same seed, same picture).
struct SeededRandom {
    private var state: UInt64
    init(seed: Int) { state = UInt64(bitPattern: Int64(seed)) &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double((state >> 33) & 0xFFFFFF) / Double(0x1000000)
    }
    mutating func range(_ low: Double, _ high: Double) -> Double {
        low + next() * (high - low)
    }
    mutating func pick<T>(_ items: [T]) -> T {
        items[min(items.count - 1, Int(next() * Double(items.count)))]
    }
}

private struct Scene {
    var context: GraphicsContext
    let size: CGSize
    var rng: SeededRandom

    init(context: GraphicsContext, size: CGSize, seed: Int) {
        self.context = context
        self.size = size
        self.rng = SeededRandom(seed: seed)
    }

    private var w: CGFloat { size.width }
    private var h: CGFloat { size.height }
    private var lineWidth: CGFloat { max(2.2, min(w, h) / 210) }
    private var ink: Color { StudioTheme.inkPrimary.opacity(0.72) }

    mutating func draw(kind: ColoringPage.Kind) {
        switch kind {
        case .landscape: landscape()
        case .garden: garden()
        case .ocean: ocean()
        case .animals: animals()
        case .city: city()
        case .space: space()
        case .mandala: mandala()
        case .quilt: quilt()
        case .classic: break
        }
    }

    // MARK: Primitives (normalized coordinates 0...1)

    private func pt(_ x: Double, _ y: Double) -> CGPoint {
        CGPoint(x: w * x, y: h * y)
    }

    private mutating func stroke(_ path: Path) {
        context.stroke(path, with: .color(ink),
                       style: StrokeStyle(lineWidth: lineWidth,
                                          lineCap: .round, lineJoin: .round))
    }

    /// Fill a closed shape white first so background lines never cut
    /// through foreground objects. This is what makes scenes read.
    private mutating func fillWhite(_ path: Path) {
        context.fill(path, with: .color(.white))
    }

    private mutating func circle(_ x: Double, _ y: Double, _ r: Double,
                                 fill: Bool = false) {
        let rect = CGRect(x: w * x - w * r, y: h * y - w * r,
                          width: w * r * 2, height: w * r * 2)
        if fill { fillWhite(Path(ellipseIn: rect)) }
        stroke(Path(ellipseIn: rect))
    }

    private mutating func curve(_ points: [(Double, Double)],
                                close: Bool = false) {
        guard let first = points.first else { return }
        var p = Path()
        p.move(to: pt(first.0, first.1))
        for i in 1..<points.count {
            let prev = points[i - 1]
            let cur = points[i]
            let mid = ((prev.0 + cur.0) / 2, (prev.1 + cur.1) / 2)
            p.addQuadCurve(to: pt(mid.0, mid.1), control: pt(prev.0, prev.1))
            if i == points.count - 1 {
                p.addQuadCurve(to: pt(cur.0, cur.1), control: pt(mid.0, mid.1))
            }
        }
        if close { p.closeSubpath() }
        stroke(p)
    }

    private mutating func sun(x: Double, y: Double, r: Double) {
        circle(x, y, r)
        for i in 0..<8 {
            let a = Double(i) * .pi / 4
            var p = Path()
            p.move(to: pt(x + cos(a) * r * 1.3,
                          y + sin(a) * r * 1.3 * Double(w / h)))
            p.addLine(to: pt(x + cos(a) * r * 1.75,
                             y + sin(a) * r * 1.75 * Double(w / h)))
            stroke(p)
        }
        // friendly face
        circle(x - r * 0.35, y - r * 0.15, r * 0.09)
        circle(x + r * 0.35, y - r * 0.15, r * 0.09)
        curve([(x - r * 0.4, y + r * 0.25), (x, y + r * 0.5),
               (x + r * 0.4, y + r * 0.25)])
    }

    private mutating func cloud(x: Double, y: Double, s: Double) {
        var p = Path()
        p.move(to: pt(x - s, y + s * 0.4))
        p.addArc(center: pt(x - s * 0.55, y + s * 0.1), radius: w * s * 0.42,
                 startAngle: .degrees(160), endAngle: .degrees(300),
                 clockwise: false)
        p.addArc(center: pt(x - s * 0.05, y - s * 0.15), radius: w * s * 0.52,
                 startAngle: .degrees(210), endAngle: .degrees(330),
                 clockwise: false)
        p.addArc(center: pt(x + s * 0.55, y + s * 0.08), radius: w * s * 0.4,
                 startAngle: .degrees(240), endAngle: .degrees(25),
                 clockwise: false)
        p.addLine(to: pt(x - s, y + s * 0.4))
        fillWhite(p)
        stroke(p)
    }

    private mutating func bird(x: Double, y: Double, s: Double) {
        curve([(x - s, y), (x - s * 0.45, y - s * 0.55), (x, y),
               (x + s * 0.45, y - s * 0.55), (x + s, y)])
    }

    /// One smooth hill band closed to the bottom: a big colorable area.
    private mutating func hillBand(top: Double, lift: Double) {
        curve([(-0.02, top + lift), (0.22, top - lift), (0.48, top + lift * 0.4),
               (0.74, top - lift), (1.02, top + lift * 0.6),
               (1.02, 1.02), (-0.02, 1.02)], close: true)
    }

    private mutating func mountain(x: Double, base: Double,
                                   width: Double, height: Double) {
        curve([(x - width / 2, base), (x - width * 0.22, base - height * 0.55),
               (x, base - height), (x + width * 0.22, base - height * 0.55),
               (x + width / 2, base)])
        // gentle snow line
        curve([(x - width * 0.14, base - height * 0.72),
               (x - width * 0.05, base - height * 0.64),
               (x + width * 0.04, base - height * 0.72),
               (x + width * 0.13, base - height * 0.65)])
    }

    private mutating func tree(x: Double, base: Double, height: Double) {
        // trunk
        curve([(x - 0.02, base), (x - 0.014, base - height * 0.4),
               (x + 0.014, base - height * 0.4), (x + 0.02, base)])
        // one big round canopy, filled white over the background
        let cy = base - height * 0.68
        let r = height * 0.34
        circle(x, cy, r, fill: true)
        circle(x - r * 0.4, cy - r * 0.15, 0.012)
        circle(x + r * 0.35, cy + r * 0.12, 0.012)
        circle(x + r * 0.02, cy - r * 0.45, 0.012)
    }

    private mutating func pine(x: Double, base: Double, height: Double) {
        curve([(x - 0.014, base), (x - 0.01, base - height * 0.16),
               (x + 0.01, base - height * 0.16), (x + 0.014, base)])
        for i in 0..<3 {
            let y = base - height * (0.14 + Double(i) * 0.26)
            let half = 0.055 * (1 - Double(i) * 0.24)
            curve([(x - half, y), (x - half * 0.4, y - height * 0.16),
                   (x, y - height * 0.34), (x + half * 0.4, y - height * 0.16),
                   (x + half, y), (x, y + height * 0.05), (x - half, y)],
                  close: true)
        }
    }

    private mutating func house(x: Double, base: Double, s: Double) {
        let half = 0.085 * s
        // walls with rounded corners
        var walls = Path()
        walls.addRoundedRect(
            in: CGRect(x: w * (x - half), y: h * (base - 0.17 * s),
                       width: w * half * 2, height: h * 0.17 * s),
            cornerSize: CGSize(width: 10, height: 10))
        fillWhite(walls)
        stroke(walls)
        // chimney first, so the roof overlaps its base
        var chimney = Path()
        chimney.addRect(CGRect(x: w * (x + half * 0.42),
                               y: h * (base - 0.34 * s),
                               width: w * half * 0.34, height: h * 0.13 * s))
        fillWhite(chimney)
        stroke(chimney)
        circle(x + half * 0.59, base - 0.385 * s, 0.018 * s)
        // curved roof as a closed filled shape sitting on the walls
        var roof = Path()
        roof.move(to: pt(x - half * 1.28, base - 0.165 * s))
        roof.addQuadCurve(to: pt(x, base - 0.325 * s),
                          control: pt(x - half * 0.55, base - 0.29 * s))
        roof.addQuadCurve(to: pt(x + half * 1.28, base - 0.165 * s),
                          control: pt(x + half * 0.55, base - 0.29 * s))
        roof.closeSubpath()
        fillWhite(roof)
        stroke(roof)
        // arched door
        curve([(x - 0.026 * s, base), (x - 0.026 * s, base - 0.085 * s),
               (x, base - 0.115 * s), (x + 0.026 * s, base - 0.085 * s),
               (x + 0.026 * s, base)])
        circle(x + 0.014 * s, base - 0.05 * s, 0.005)
        // two round windows
        circle(x - half * 0.58, base - 0.105 * s, 0.021 * s)
        circle(x + half * 0.58, base - 0.105 * s, 0.021 * s)
    }

    private mutating func flower(x: Double, base: Double, s: Double) {
        curve([(x, base), (x + 0.008 * s, base - 0.05 * s),
               (x, base - 0.09 * s)])
        curve([(x, base - 0.04 * s), (x - 0.03 * s, base - 0.055 * s),
               (x - 0.012 * s, base - 0.025 * s)])
        for i in 0..<5 {
            let a = Double(i) * 2 * .pi / 5 - .pi / 2
            circle(x + cos(a) * 0.02 * s,
                   base - 0.115 * s + sin(a) * 0.02 * s, 0.017 * s)
        }
        circle(x, base - 0.115 * s, 0.012 * s)
    }

    private mutating func fewFlowers(base: Double, count: Int) {
        for _ in 0..<count {
            flower(x: rng.range(0.06, 0.94),
                   base: base + rng.range(0, 0.07),
                   s: rng.range(0.85, 1.25))
        }
    }

    private mutating func butterfly(x: Double, y: Double, s: Double) {
        curve([(x, y), (x - s, y - s * 0.7), (x - s * 1.1, y + s * 0.1),
               (x, y + s * 0.25)])
        curve([(x, y), (x + s, y - s * 0.7), (x + s * 1.1, y + s * 0.1),
               (x, y + s * 0.25)])
        curve([(x, y - s * 0.35), (x, y + s * 0.6)])
        circle(x, y - s * 0.45, s * 0.22)
    }

    // MARK: Scenes (few elements, big shapes)

    private mutating func landscape() {
        sun(x: rng.pick([0.15, 0.85]), y: 0.17, r: 0.055)
        cloud(x: 0.42, y: 0.14, s: 0.085)
        bird(x: 0.62, y: 0.22, s: 0.032)
        mountain(x: 0.3, base: 0.64, width: 0.55, height: 0.4)
        mountain(x: 0.72, base: 0.64, width: 0.5, height: 0.32)
        hillBand(top: 0.7, lift: 0.05)
        house(x: 0.38, base: 0.94, s: 1.15)
        tree(x: 0.68, base: 0.94, height: 0.34)
        pine(x: 0.13, base: 0.95, height: 0.3)
        // winding path from the door
        curve([(0.36, 0.94), (0.42, 1.02)])
        curve([(0.41, 0.94), (0.52, 1.02)])
        fewFlowers(base: 0.93, count: 5)
    }

    private mutating func garden() {
        sun(x: 0.86, y: 0.16, r: 0.052)
        cloud(x: 0.2, y: 0.14, s: 0.08)
        hillBand(top: 0.52, lift: 0.06)
        tree(x: 0.15, base: 0.8, height: 0.46)
        tree(x: 0.87, base: 0.78, height: 0.4)
        // one big flower bed arch
        curve([(0.36, 0.92), (0.37, 0.6), (0.5, 0.46), (0.63, 0.6),
               (0.64, 0.92)])
        butterfly(x: 0.68, y: 0.36, s: 0.045)
        fewFlowers(base: 0.9, count: 8)
    }

    private mutating func ocean() {
        sun(x: 0.15, y: 0.16, r: 0.052)
        cloud(x: 0.55, y: 0.13, s: 0.085)
        bird(x: 0.78, y: 0.2, s: 0.03)
        // sailboat
        curve([(0.32, 0.58), (0.54, 0.58), (0.48, 0.68), (0.38, 0.68),
               (0.32, 0.58)], close: true)
        curve([(0.43, 0.58), (0.43, 0.3)])
        curve([(0.445, 0.33), (0.445, 0.55), (0.56, 0.55), (0.445, 0.33)],
              close: true)
        curve([(0.415, 0.36), (0.415, 0.55), (0.32, 0.55), (0.415, 0.36)],
              close: true)
        // lighthouse: tapered tower, stripes, lamp room, rock base
        var tower = Path()
        tower.move(to: pt(0.805, 0.68))
        tower.addLine(to: pt(0.84, 0.4))
        tower.addLine(to: pt(0.91, 0.4))
        tower.addLine(to: pt(0.945, 0.68))
        tower.closeSubpath()
        fillWhite(tower)
        stroke(tower)
        curve([(0.828, 0.56), (0.922, 0.56)])
        curve([(0.838, 0.47), (0.912, 0.47)])
        var lamp = Path()
        lamp.addRoundedRect(in: CGRect(x: w * 0.845, y: h * 0.325,
                                       width: w * 0.06, height: h * 0.075),
                            cornerSize: CGSize(width: 8, height: 8))
        fillWhite(lamp)
        stroke(lamp)
        curve([(0.83, 0.33), (0.875, 0.27), (0.92, 0.33)])
        curve([(0.77, 0.72), (0.83, 0.66), (0.92, 0.66), (0.98, 0.72)])
        // three gentle wave bands
        for row in 0..<3 {
            let y = 0.74 + Double(row) * 0.09
            curve([(-0.02, y), (0.14, y - 0.045), (0.3, y), (0.46, y - 0.045),
                   (0.62, y), (0.78, y - 0.045), (0.94, y), (1.02, y - 0.03)])
        }
    }

    private mutating func animals() {
        sun(x: 0.86, y: 0.16, r: 0.05)
        cloud(x: 0.22, y: 0.13, s: 0.075)
        hillBand(top: 0.62, lift: 0.05)
        tree(x: 0.12, base: 0.88, height: 0.42)
        // elephant: one smooth body, big ear, curving trunk
        var bodyFill = Path()
        bodyFill.addEllipse(in: CGRect(x: w * 0.355, y: h * 0.38,
                                       width: w * 0.365, height: h * 0.385))
        fillWhite(bodyFill)
        curve([(0.36, 0.52), (0.42, 0.4), (0.58, 0.37), (0.68, 0.44),
               (0.72, 0.56), (0.7, 0.72), (0.62, 0.76), (0.44, 0.76),
               (0.36, 0.68), (0.36, 0.52)], close: true)
        circle(0.7, 0.52, 0.085, fill: true)
        circle(0.665, 0.54, 0.042)
        curve([(0.775, 0.56), (0.81, 0.68), (0.79, 0.8), (0.74, 0.82)])
        circle(0.715, 0.49, 0.009)
        for lx in [0.42, 0.58] {
            curve([(lx, 0.75), (lx, 0.9), (lx + 0.055, 0.9), (lx + 0.055, 0.75)])
        }
        curve([(0.36, 0.54), (0.32, 0.66), (0.33, 0.74)])
        fewFlowers(base: 0.9, count: 5)
    }

    private mutating func city() {
        sun(x: 0.12, y: 0.15, r: 0.048)
        cloud(x: 0.72, y: 0.12, s: 0.075)
        // three friendly houses, not a skyline
        house(x: 0.24, base: 0.84, s: 1.35)
        house(x: 0.55, base: 0.84, s: 1.05)
        house(x: 0.82, base: 0.84, s: 1.25)
        tree(x: 0.4, base: 0.86, height: 0.3)
        curve([(-0.02, 0.88), (0.3, 0.85), (0.65, 0.88), (1.02, 0.85)])
        fewFlowers(base: 0.92, count: 5)
    }

    private mutating func space() {
        for _ in 0..<14 {
            let x = rng.range(0.04, 0.96), y = rng.range(0.05, 0.7)
            let s = rng.range(0.012, 0.022)
            curve([(x, y - s), (x + s * 0.35, y - s * 0.35), (x + s, y),
                   (x + s * 0.35, y + s * 0.35), (x, y + s),
                   (x - s * 0.35, y + s * 0.35), (x - s, y),
                   (x - s * 0.35, y - s * 0.35), (x, y - s)], close: true)
        }
        // ringed planet
        circle(0.79, 0.26, 0.085)
        var ring = Path()
        ring.addEllipse(in: CGRect(x: w * 0.63, y: h * 0.215,
                                   width: w * 0.32, height: h * 0.095))
        stroke(ring)
        // moon
        circle(0.17, 0.22, 0.065)
        circle(0.15, 0.2, 0.016)
        circle(0.2, 0.26, 0.012)
        // rocket, smooth and simple
        var rocketBody = Path()
        rocketBody.move(to: pt(0.44, 0.14))
        rocketBody.addQuadCurve(to: pt(0.52, 0.54), control: pt(0.53, 0.32))
        rocketBody.addLine(to: pt(0.36, 0.54))
        rocketBody.addQuadCurve(to: pt(0.44, 0.14), control: pt(0.35, 0.32))
        rocketBody.closeSubpath()
        fillWhite(rocketBody)
        stroke(rocketBody)
        circle(0.44, 0.36, 0.038)
        curve([(0.37, 0.46), (0.29, 0.62), (0.37, 0.58)])
        curve([(0.51, 0.46), (0.59, 0.62), (0.51, 0.58)])
        curve([(0.39, 0.58), (0.44, 0.78), (0.49, 0.58)])
        hillBand(top: 0.88, lift: 0.04)
    }

    private mutating func mandala() {
        let cx = 0.5, cy = 0.5
        circle(cx, cy, 0.045)
        for ring in 0..<3 {
            let r = 0.085 + Double(ring) * 0.075
            circle(cx, cy, r)
            let petals = 8
            for i in 0..<petals {
                let a = Double(i) * 2 * .pi / Double(petals)
                    + Double(ring) * .pi / 8
                circle(cx + cos(a) * (r + 0.038),
                       cy + sin(a) * (r + 0.038) * Double(w / h), 0.033)
            }
        }
    }

    private mutating func quilt() {
        let cols = 4, rows = 3
        for row in 0..<rows {
            for col in 0..<cols {
                let x = 0.05 + Double(col) * 0.9 / Double(cols)
                let y = 0.06 + Double(row) * 0.88 / Double(rows)
                let cw = 0.9 / Double(cols), ch = 0.88 / Double(rows)
                var rect = Path()
                rect.addRoundedRect(
                    in: CGRect(x: w * x, y: h * y,
                               width: w * cw, height: h * ch),
                    cornerSize: CGSize(width: 14, height: 14))
                stroke(rect)
                switch (row + col) % 3 {
                case 0:
                    circle(x + cw / 2, y + ch / 2, cw * 0.28)
                case 1:
                    flower(x: x + cw / 2, base: y + ch - 0.04, s: 1.5)
                default:
                    curve([(x + cw / 2, y + 0.04), (x + cw - 0.04, y + ch / 2),
                           (x + cw / 2, y + ch - 0.04), (x + 0.04, y + ch / 2),
                           (x + cw / 2, y + 0.04)], close: true)
                }
            }
        }
    }
}
