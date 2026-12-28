import QtQuick
import qs.Commons as Commons

Item {
  id: root

  clip: true
  property real elapsed: 0
  property color bgColor: Commons.Color.background
  property color fgColor: Commons.Color.foreground
  property color accentColor: Commons.Color.accent
  property color warmColor: Commons.Color.warning

  readonly property bool isLight: (0.299 * bgColor.r + 0.587 * bgColor.g + 0.114 * bgColor.b) > 0.55
  readonly property real aspect: height > 0 ? Math.max(0.25, width / height) : 1.0
  readonly property real hScale: Math.min(0.34, aspect * 0.46)
  readonly property real wScale: hScale * 0.60
  readonly property real yBob: 0.018 * Math.sin(elapsed * 1.15)
  readonly property real coronaBreath: 0.88 + 0.16 * Math.sin(elapsed * 1.15)
  readonly property real yaw: elapsed * 0.76
  readonly property real pitch: 0.24 * Math.sin(elapsed * 0.54)
  readonly property real roll: 0.07 * Math.cos(elapsed * 0.42)
  readonly property real cy: Math.cos(yaw)
  readonly property real sy: Math.sin(yaw)
  readonly property real cx: Math.cos(pitch)
  readonly property real sx: Math.sin(pitch)
  readonly property real cz: Math.cos(roll)
  readonly property real sz: Math.sin(roll)
  readonly property real phi: -elapsed * 0.85 + 0.72
  readonly property real lensPhi: elapsed * 0.62 + 2.35
  readonly property real sunX: Math.cos(phi)
  readonly property real sunY: Math.sin(phi)
  readonly property real lensX: Math.cos(lensPhi)
  readonly property real lensY: Math.sin(lensPhi)
  readonly property real diamondUnitScale: (Math.max(1.0, height) * hScale) / 148.0
  readonly property real hullWidthFactor: Math.max(Math.abs(cy), Math.abs(sy)) * 1.03

  readonly property vector3d light1: Qt.vector3d(sunX * 1.65, sunY * 1.25 + 0.22 * Math.sin(elapsed * 0.62), 1.55).normalized()
  readonly property vector3d light2: Qt.vector3d(lensX * 1.45, lensY * 1.45, 0.95).normalized()
  readonly property vector3d half1: Qt.vector3d(light1.x, light1.y, light1.z + 1.0).normalized()
  readonly property vector3d half2: Qt.vector3d(light2.x, light2.y, light2.z + 1.0).normalized()

  function mixCol(a, b, w, alpha) { return Qt.rgba(a.r * (1.0 - w) + b.r * w, a.g * (1.0 - w) + b.g * w, a.b * (1.0 - w) + b.b * w, alpha) }
  function scaleCol(c, f, alpha) { return Qt.rgba(Math.min(1.0, c.r * f), Math.min(1.0, c.g * f), Math.min(1.0, c.b * f), alpha) }
  function rotVec(vx, vy, vz) {
    var x1 = cy * vx + sy * vz, z1 = -sy * vx + cy * vz
    var y2 = cx * vy - sx * z1, z2 = sx * vy + cx * z1
    return Qt.vector3d(cz * x1 - sz * y2, sz * x1 + cz * y2, z2)
  }
  function projLocal(vx, vy, vz) {
    var w = rotVec(vx, vy, vz), persp = 2.25 / Math.max(2.25 - w.z, 0.25)
    return Qt.point(width * 0.5 + w.x * persp * height, height * 0.5 - (w.y + yBob) * persp * height)
  }

  readonly property point pTop: projLocal(0.0, hScale, 0.0)
  readonly property point pBot: projLocal(0.0, -hScale, 0.0)
  readonly property point pE0: projLocal(wScale, 0.0, 0.0)
  readonly property point pE1: projLocal(0.0, 0.0, wScale)
  readonly property point pE2: projLocal(-wScale, 0.0, 0.0)
  readonly property point pE3: projLocal(0.0, 0.0, -wScale)

  function eqPt(k) {
    var m = ((k % 4) + 4) % 4
    return m === 0 ? pE0 : (m === 1 ? pE1 : (m === 2 ? pE2 : pE3))
  }
  function faceP0(idx) { return idx < 4 ? pTop : pBot }
  function faceP1(idx) { return idx < 4 ? eqPt(idx + 1) : eqPt(idx - 4) }
  function faceP2(idx) { return idx < 4 ? eqPt(idx) : eqPt(idx - 3) }
  function isFront(idx) {
    var a = faceP0(idx), b = faceP1(idx), c = faceP2(idx)
    return ((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)) < -0.4
  }
  function faceNormalW(idx) {
    var k = idx % 4, sxgn = (k === 0 || k === 3) ? 1.0 : -1.0, szgn = (k === 0 || k === 1) ? 1.0 : -1.0
    return rotVec(sxgn / Math.max(wScale, 1e-4), (idx < 4 ? 1.0 : -1.0) / Math.max(hScale, 1e-4), szgn / Math.max(wScale, 1e-4)).normalized()
  }
  function expandPt(pt, cx2, cy2, amt) {
    var dx = pt.x - cx2, dy = pt.y - cy2, d = Math.max(Math.sqrt(dx * dx + dy * dy), 1e-3)
    return Qt.point(pt.x + (dx / d) * amt, pt.y + (dy / d) * amt)
  }
  function faceMat(idx, expandPx) {
    var a = faceP0(idx), b = faceP1(idx), c = faceP2(idx)
    if (expandPx > 0.0) {
      const cx2 = (a.x + b.x + c.x) / 3.0, cy2 = (a.y + b.y + c.y) / 3.0
      a = expandPt(a, cx2, cy2, expandPx)
      b = expandPt(b, cx2, cy2, expandPx)
      c = expandPt(c, cx2, cy2, expandPx)
    }
    var m11 = (b.x - a.x) / 176.0, m12 = (c.x - a.x) / 176.0
    var m21 = (b.y - a.y) / 176.0, m22 = (c.y - a.y) / 176.0
    return Qt.matrix4x4(m11, m12, 0.0, a.x - 8.0 * (m11 + m12), m21, m22, 0.0, a.y - 8.0 * (m21 + m22), 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0)
  }

  readonly property color warmWhite: "#fffdf6"
  readonly property color darkCoronaGold: mixCol(accentColor, warmColor, 0.60, 1.0)
  readonly property color darkIvoryGold: mixCol(warmColor, fgColor, 0.78, 1.0)
  readonly property color lightSolarGold: mixCol(bgColor, warmColor, 0.72, 1.0)
  readonly property color lightOuterSilk: mixCol(bgColor, accentColor, 0.64, 1.0)
  readonly property color lightCobaltInk: mixCol(accentColor, fgColor, 0.20, 1.0)
  readonly property color lightIvoryGlint: mixCol(warmColor, warmWhite, 0.66, 1.0)
  readonly property color sumiFacetBase: mixCol(fgColor, bgColor, 0.05, 1.0)
  readonly property url coronaUrl: Qt.resolvedUrl("assets/prism_corona.png")
  readonly property url orbitGlowUrl: Qt.resolvedUrl("assets/prism_orbit_glow.png")
  readonly property url echoUrl: Qt.resolvedUrl("assets/prism_echo.png")
  readonly property url triFillUrl: Qt.resolvedUrl("assets/prism_tri_fill.png")
  readonly property url triSpecUrl: Qt.resolvedUrl("assets/prism_tri_spec.png")

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0.0; color: root.isLight ? Qt.rgba(root.bgColor.r * 0.968, root.bgColor.g * 0.966, root.bgColor.b * 0.958, 1.0) : root.scaleCol(root.bgColor, 0.27, 1.0) }
      GradientStop { position: 0.5; color: root.isLight ? Qt.rgba(root.bgColor.r * 0.997, root.bgColor.g * 0.996, root.bgColor.b * 0.994, 1.0) : root.scaleCol(root.bgColor, 0.39, 1.0) }
      GradientStop { position: 1.0; color: root.isLight ? Qt.rgba(root.bgColor.r * 0.962, root.bgColor.g * 0.960, root.bgColor.b * 0.952, 1.0) : root.scaleCol(root.bgColor, 0.26, 1.0) }
    }
  }

  OpticalSheet {
    maskSource: root.echoUrl; radialTint: true; coreStop: 0.64
    coreColor: root.isLight ? root.lightCobaltInk : root.darkIvoryGold
    primaryColor: root.isLight ? root.lightCobaltInk : root.mixCol(root.accentColor, root.warmColor, 0.45, 1.0)
    secondaryColor: root.accentColor
    x: root.width * 0.5 - 256 + root.lensX * root.wScale * root.height * 0.14
    y: root.height * 0.5 - 256 - (root.yBob + root.lensY * root.wScale * 0.14) * root.height
    rotation: (0.18 * Math.sin(root.elapsed * 0.68) + root.roll * 0.8) * 180.0 / Math.PI
    transform: [ Scale { origin.x: 256; origin.y: 256; xScale: root.diamondUnitScale * (1.20 + 0.12 * Math.abs(root.cy)); yScale: root.diamondUnitScale * (1.16 + 0.05 * root.coronaBreath) } ]
    opacity: root.isLight ? 0.86 : 0.44
  }

  OpticalSheet {
    sheetSize: 384; maskSource: root.orbitGlowUrl; radialTint: true; coreStop: 0.48
    coreColor: root.isLight ? root.warmColor : root.darkIvoryGold
    primaryColor: root.isLight ? root.lightSolarGold : root.darkCoronaGold
    secondaryColor: root.isLight ? root.lightOuterSilk : root.accentColor
    x: root.width * 0.5 - 192 + root.sunX * root.wScale * root.height * 0.30
    y: root.height * 0.5 - 192 - (root.yBob + root.sunY * root.hScale * 0.24) * root.height
    scale: (Math.max(1.0, root.height) * root.hScale * 2.50) / 192.0 * root.coronaBreath
    rotation: -root.phi * 180.0 / Math.PI
    opacity: root.isLight ? 0.68 : 0.92
  }

  OpticalSheet {
    maskSource: root.coronaUrl; radialTint: true; coreStop: 0.56
    coreColor: root.isLight ? "#fffdf4" : root.darkIvoryGold
    primaryColor: root.isLight ? root.warmColor : root.darkCoronaGold
    secondaryColor: root.isLight ? root.lightSolarGold : root.accentColor
    x: root.width * 0.5 - 256; y: root.height * 0.5 - 256 - root.yBob * root.height
    rotation: -root.roll * 180.0 / Math.PI
    transform: [ Scale { origin.x: 256; origin.y: 256; xScale: root.diamondUnitScale * root.hullWidthFactor * (0.98 + 0.04 * root.coronaBreath); yScale: root.diamondUnitScale * (0.99 + 0.03 * root.coronaBreath) } ]
    opacity: root.isLight ? 0.78 : 0.84
  }

  // Pass 1: Opaque obsidian / sumi-ink base crystal hull facets (0.45px overlap eliminates internal seams).
  Repeater {
    model: 8

    Item {
      id: fillFace
      required property int index
      visible: root.isFront(index)
      transform: Matrix4x4 { matrix: root.faceMat(fillFace.index, 0.45) }

      OpticalSheet {
        sheetSize: 192; maskSource: root.triFillUrl; radialTint: false; angleRad: 1.5708; coreStop: 0.50
        coreColor: root.isLight ? root.sumiFacetBase : root.scaleCol(root.bgColor, 0.16, 1.0)
        primaryColor: root.isLight ? root.scaleCol(root.sumiFacetBase, 0.94, 1.0) : root.scaleCol(root.bgColor, 0.14, 1.0)
        secondaryColor: root.isLight ? root.mixCol(root.fgColor, root.bgColor, 0.09, 1.0) : root.scaleCol(root.bgColor, 0.19, 1.0)
      }
    }
  }

  // Pass 2: Dynamic studio reflection & opposing 3D Blinn-Phong facet shading (never clipped by adjacent base fills).
  Repeater {
    model: 8

    Item {
      id: specFace
      required property int index
      readonly property vector3d nW: root.faceNormalW(index)
      readonly property real litLevel: Math.min(1.0, 0.06
        + 0.36 * Math.max(0.0, nW.dotProduct(root.light1)) + 0.15 * Math.max(0.0, nW.dotProduct(root.light2))
        + 0.56 * Math.pow(Math.max(0.0, nW.dotProduct(root.half1)), 10.0) + 0.22 * Math.pow(Math.max(0.0, nW.dotProduct(root.half2)), 12.0)
        + 0.22 * Math.pow(1.0 - Math.max(0.0, Math.min(1.0, nW.z)), 2.6))

      visible: root.isFront(index)
      transform: Matrix4x4 { matrix: root.faceMat(specFace.index, 0.35) }

      OpticalSheet {
        sheetSize: 192; maskSource: root.triSpecUrl; radialTint: false; angleRad: 0.65; coreStop: 0.44
        coreColor: root.isLight ? root.lightIvoryGlint : root.darkIvoryGold
        primaryColor: root.isLight ? root.mixCol(root.warmColor, root.accentColor, 0.30, 1.0) : root.darkCoronaGold
        secondaryColor: root.isLight ? root.mixCol(root.fgColor, root.accentColor, 0.24, 1.0) : root.scaleCol(root.bgColor, 0.40, 1.0)
        opacity: (root.isLight ? 0.78 : 0.88) * specFace.litLevel
      }
    }
  }

  // Pass 3: 12 exact 3D chamfer ridges & glowing silhouette limbs across the turning octahedron.
  Repeater {
    model: 12

    Item {
      id: edge
      required property int index
      readonly property int k: index % 4
      readonly property int faceA: index < 4 ? ((k + 3) % 4) : (index < 8 ? (4 + ((k + 3) % 4)) : k)
      readonly property int faceB: index < 4 ? k : (4 + k)
      readonly property bool frontA: root.isFront(faceA)
      readonly property bool frontB: root.isFront(faceB)
      readonly property bool isInternal: frontA && frontB
      readonly property point ptA: index < 4 ? root.pTop : (index < 8 ? root.pBot : root.eqPt(k))
      readonly property point ptB: index < 8 ? root.eqPt(k) : root.eqPt(k + 1)
      readonly property real dx: ptB.x - ptA.x
      readonly property real dy: ptB.y - ptA.y
      readonly property real segLen: Math.sqrt(dx * dx + dy * dy)
      readonly property vector3d bevelN: root.faceNormalW(faceA).plus(root.faceNormalW(faceB)).normalized()
      readonly property real bevelLit: Math.min(1.0, 0.30 + 0.70 * Math.max(bevelN.dotProduct(root.light1), bevelN.dotProduct(root.light2) * 0.75))
      readonly property real bevelSpec: Math.min(1.0, Math.pow(Math.max(0.0, bevelN.dotProduct(root.half1)), 8.0) + 0.45 * Math.pow(Math.max(0.0, bevelN.dotProduct(root.half2)), 10.0))

      visible: (frontA || frontB) && segLen > 0.5
      x: ptA.x; y: ptA.y; rotation: Math.atan2(dy, dx) * 180.0 / Math.PI

      Rectangle {
        x: 0; y: -3.2; width: edge.segLen; height: 6.4; radius: 3.2; antialiasing: true
        color: root.isLight ? root.warmColor : root.darkCoronaGold
        opacity: (edge.isInternal ? 0.34 : 0.28) * (0.42 + 0.58 * edge.bevelLit + 0.45 * edge.bevelSpec)
      }

      Rectangle {
        x: 0; y: edge.isInternal ? -0.90 : -0.75; width: edge.segLen; height: edge.isInternal ? 1.80 : 1.50; radius: 0.90; antialiasing: true
        color: root.isLight
          ? root.mixCol(root.accentColor, root.lightIvoryGlint, 0.44 + 0.56 * edge.bevelLit, 1.0)
          : root.mixCol(root.darkCoronaGold, root.warmWhite, 0.48 + 0.52 * Math.min(1.0, edge.bevelLit * 0.6 + edge.bevelSpec), 1.0)
        opacity: Math.min(0.98, (edge.isInternal ? 0.52 : 0.46) + 0.46 * edge.bevelLit + 0.40 * edge.bevelSpec)
      }
    }
  }
}
