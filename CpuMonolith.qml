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
  readonly property int fluteCount: Math.max(8, Math.min(44, Math.floor(18.0 * aspect + 6.5)))
  readonly property real t: elapsed * 0.58
  readonly property real wScale: Math.max(0.42, Math.min(1.15, aspect * 0.72))
  readonly property real lensMag: 1.0 + (0.136 * fluteCount) / aspect
  readonly property real drift: Math.sin(t * 0.78) * 0.46
  readonly property real yDrift: 0.045 * Math.sin(t * 0.62)
  readonly property real ang: 0.28 + 0.24 * Math.sin(t * 0.52)
  readonly property real angDeg: ang * 180.0 / Math.PI
  readonly property real halfW: 0.145 + 0.045 * Math.sin(t * 0.85)
  readonly property real arcX: -Math.sin(t * 0.68 + 1.1) * 0.44
  readonly property real arcY: 0.22 * Math.cos(t * 0.56)
  readonly property real wavePulse: 0.86 + 0.14 * Math.sin(t * 1.35)

  function mixCol(a, b, w, alpha) {
    return Qt.rgba(a.r * (1 - w) + b.r * w, a.g * (1 - w) + b.g * w, a.b * (1 - w) + b.b * w, alpha)
  }
  function scaleCol(c, f, alpha) {
    return Qt.rgba(Math.min(1, c.r * f), Math.min(1, c.g * f), Math.min(1, c.b * f), alpha)
  }
  function ribHash(idx) {
    var px = ((idx * 123.34) % 1.0 + 1.0) % 1.0
    var py = (7.3 * 456.21) % 1.0
    var d = px * (px + 45.32) + py * (py + 45.32)
    return (((px + d) * (py + d)) % 1.0) - 0.5
  }

  readonly property color pureWhite: "#ffffff"
  readonly property color slateMonolith: mixCol(fgColor, accentColor, 0.55, 1.0)
  readonly property color coolStone: mixCol(scaleCol(bgColor, 0.942, 1.0), mixCol(fgColor, accentColor, 0.36, 1.0), 0.105, 1.0)
  readonly property color sunlitPaper: scaleCol(bgColor, 1.004, 1.0)
  readonly property color lightAmber: mixCol(warmColor, bgColor, 0.16, 1.0)
  readonly property color darkSlabGlow: Qt.rgba(
    Math.min(1.0, accentColor.r * 0.92 + warmColor.r * 0.24 + fgColor.r * 0.06),
    Math.min(1.0, accentColor.g * 0.96 + fgColor.g * 0.16),
    Math.min(1.0, accentColor.b * 0.82 + fgColor.b * 0.18), 1.0
  )
  readonly property color darkBevelTint: mixCol(accentColor, fgColor, 0.68, 1.0)
  readonly property real sheetUnitScale: (Math.max(height, 1) * 1.44) / 512.0
  readonly property url slabUrl: Qt.resolvedUrl("assets/monolith_slab.png")
  readonly property url emberUrl: Qt.resolvedUrl("assets/monolith_ember.png")

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0.0; color: root.isLight ? root.mixCol(root.coolStone, root.sunlitPaper, 0.66, 1.0) : root.scaleCol(root.bgColor, 0.34, 1.0) }
      GradientStop { position: 0.5; color: root.isLight ? root.mixCol(root.coolStone, root.sunlitPaper, 0.78, 1.0) : root.scaleCol(root.bgColor, 0.44, 1.0) }
      GradientStop { position: 1.0; color: root.isLight ? root.mixCol(root.coolStone, root.sunlitPaper, 0.62, 1.0) : root.scaleCol(root.bgColor, 0.32, 1.0) }
    }
  }

  OpticalSheet {
    maskSource: root.emberUrl
    radialTint: true
    coreStop: 0.46
    coreColor: root.isLight ? root.lightAmber : root.mixCol(root.warmColor, root.accentColor, 0.22, 1.0)
    primaryColor: root.isLight ? root.lightAmber : root.warmColor
    secondaryColor: root.isLight ? root.mixCol(root.bgColor, root.warmColor, 0.55, 1.0) : root.warmColor
    x: root.width * 0.5 - 256 + root.arcX * root.wScale * root.height
    y: root.height * 0.5 - 256 - root.arcY * root.height
    transform: [
      Scale { origin.x: 256; origin.y: 256; xScale: root.sheetUnitScale * root.wScale; yScale: root.sheetUnitScale }
    ]
    opacity: (root.isLight ? 0.64 : 0.78) * root.wavePulse
  }

  OpticalSheet {
    maskSource: root.slabUrl
    radialTint: true
    coreStop: 0.44
    coreColor: root.isLight ? root.slateMonolith : root.darkSlabGlow
    primaryColor: root.isLight ? root.slateMonolith : root.accentColor
    secondaryColor: root.isLight ? root.slateMonolith : root.mixCol(root.accentColor, root.warmColor, 0.35, 1.0)
    x: root.width * 0.5 - 256 + root.drift * root.wScale * root.height
    y: root.height * 0.5 - 256 - root.yDrift * root.height
    rotation: -root.angDeg
    transform: [
      Scale { origin.x: 256; origin.y: 256; xScale: root.sheetUnitScale * root.wScale * (root.halfW / 0.155); yScale: root.sheetUnitScale }
    ]
    opacity: (root.isLight ? 0.36 : 0.46) * root.wavePulse
  }

  Row {
    anchors.fill: parent

    Repeater {
      model: root.fluteCount

      Item {
        id: flute
        required property int index
        width: root.width / root.fluteCount
        height: root.height
        clip: true

        readonly property real pxCenter: ((index + 0.5) / root.fluteCount - 0.5) * root.aspect
        readonly property real refractShift: pxCenter + root.ribHash(index) * 0.0040
        readonly property real ribShift: (refractShift / root.wScale) * root.height
        readonly property real sAxis: refractShift / root.wScale
        readonly property real litSlab: Math.max(0.0, 1.0 - Math.abs(sAxis - root.drift) * 2.3)
        readonly property real litEmber: Math.max(0.0, 1.0 - Math.abs(sAxis - root.arcX) * 2.1)
        readonly property real localLit: Math.min(1.0, litSlab * 0.78 + litEmber * 0.56)

        Rectangle {
          anchors.fill: parent
          gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: root.isLight ? Qt.rgba(root.sunlitPaper.r, root.sunlitPaper.g, root.sunlitPaper.b, 0.34) : Qt.rgba(0, 0, 0, 0.18) }
            GradientStop { position: 0.5; color: root.isLight ? Qt.rgba(root.sunlitPaper.r, root.sunlitPaper.g, root.sunlitPaper.b, 0.10) : Qt.rgba(root.fgColor.r, root.fgColor.g, root.fgColor.b, 0.02) }
            GradientStop { position: 1.0; color: root.isLight ? Qt.rgba(root.coolStone.r, root.coolStone.g, root.coolStone.b, 0.42) : Qt.rgba(0, 0, 0, 0.24) }
          }
        }

        // Cylindrical lens projection slicing the crisp oblique Turrell slab with exact per-rib step.
        Item {
          x: flute.width * 0.5
          y: root.height * 0.5
          transform: Scale {
            xScale: root.wScale / root.lensMag
            yScale: 1.0
          }

          Item {
            x: root.drift * root.height - flute.ribShift
            y: -root.yDrift * root.height
            rotation: -root.angDeg

            readonly property real slabW: 2.0 * root.halfW * root.height
            readonly property real slabH: 0.68 * root.height

            Rectangle {
              x: -parent.slabW * 0.5 - root.height * 0.014
              y: -parent.slabH * 0.5
              width: parent.slabW
              height: parent.slabH
              radius: root.height * 0.010
              color: root.warmColor
              opacity: root.isLight ? 0.14 : 0.22
            }

            Rectangle {
              anchors.centerIn: parent
              width: parent.slabW
              height: parent.slabH
              radius: root.height * 0.008
              opacity: (root.isLight ? 0.86 : 0.92) * root.wavePulse
              gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: root.isLight ? root.slateMonolith : root.mixCol(root.accentColor, root.warmColor, 0.28, 1.0) }
                GradientStop { position: 0.08; color: root.isLight ? root.mixCol(root.slateMonolith, root.pureWhite, 0.40, 1.0) : root.mixCol(root.darkSlabGlow, root.pureWhite, 0.42, 1.0) }
                GradientStop { position: 0.15; color: root.isLight ? root.mixCol(root.slateMonolith, root.pureWhite, 0.78, 1.0) : root.mixCol(root.darkSlabGlow, root.pureWhite, 0.82, 1.0) }
                GradientStop { position: 0.26; color: root.isLight ? root.mixCol(root.slateMonolith, root.pureWhite, 0.22, 1.0) : root.mixCol(root.darkSlabGlow, root.pureWhite, 0.22, 1.0) }
                GradientStop { position: 0.42; color: root.isLight ? root.slateMonolith : root.darkSlabGlow }
                GradientStop { position: 0.80; color: root.isLight ? root.slateMonolith : root.darkSlabGlow }
                GradientStop { position: 1.00; color: root.isLight ? root.mixCol(root.slateMonolith, root.accentColor, 0.34, 1.0) : root.accentColor }
              }
            }
          }
        }

        Rectangle {
          anchors.fill: parent
          gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.00; color: root.isLight ? Qt.rgba(root.fgColor.r, root.fgColor.g, root.fgColor.b, 0.10) : Qt.rgba(0, 0, 0, 0.28) }
            GradientStop { position: 0.09; color: root.isLight ? Qt.rgba(1, 1, 1, 0.46 + 0.36 * flute.localLit) : Qt.rgba(root.darkBevelTint.r, root.darkBevelTint.g, root.darkBevelTint.b, 0.04 + 0.28 * flute.localLit) }
            GradientStop { position: 0.50; color: root.isLight ? Qt.rgba(1, 1, 1, 0.18 * flute.localLit) : Qt.rgba(root.fgColor.r, root.fgColor.g, root.fgColor.b, 0.14 * flute.localLit) }
            GradientStop { position: 0.92; color: root.isLight ? Qt.rgba(root.coolStone.r, root.coolStone.g, root.coolStone.b, 0.10) : Qt.rgba(root.darkBevelTint.r, root.darkBevelTint.g, root.darkBevelTint.b, 0.03 + 0.20 * flute.localLit) }
            GradientStop { position: 1.00; color: root.isLight ? Qt.rgba(root.fgColor.r, root.fgColor.g, root.fgColor.b, 0.22) : Qt.rgba(0, 0, 0, 0.36) }
          }
        }

        Rectangle {
          anchors.right: parent.right
          width: 1
          height: parent.height
          color: root.isLight ? root.fgColor : "#000000"
          opacity: root.isLight ? (0.21 + 0.07 * flute.localLit) : 0.36
        }
      }
    }
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0.00; color: root.isLight ? root.scaleCol(root.bgColor, 0.945, 0.26) : root.scaleCol(root.bgColor, 0.26, 0.38) }
      GradientStop { position: 0.24; color: "transparent" }
      GradientStop { position: 0.76; color: "transparent" }
      GradientStop { position: 1.00; color: root.isLight ? root.scaleCol(root.bgColor, 0.945, 0.30) : root.scaleCol(root.bgColor, 0.26, 0.42) }
    }
  }
}
