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
  readonly property real diag: Math.max(1, Math.sqrt(width * width + height * height))
  readonly property real baseScale: Math.max(height * 1.92, diag * 1.18) / 768.0
  readonly property real mapScale: baseScale * (1.0 + 0.032 * Math.sin(elapsed * 0.36))
  readonly property real driftX: Math.cos(elapsed * 0.23) * width * 0.068 + Math.sin(elapsed * 0.14) * height * 0.032
  readonly property real driftY: Math.sin(elapsed * 0.19) * height * 0.074 - Math.cos(elapsed * 0.12) * height * 0.028
  readonly property real mapRot: 2.4 * Math.sin(elapsed * 0.15)
  readonly property real strataPhase: elapsed * 1.13
  readonly property real strataPulseA: Math.pow(0.5 + 0.5 * Math.cos(strataPhase), 2.2)
  readonly property real strataPulseB: Math.pow(0.5 - 0.5 * Math.cos(strataPhase), 2.2)

  readonly property color activeHue: Qt.rgba(
    accentColor.r * 0.45 + warmColor.r * 0.154 + fgColor.r * 0.396,
    accentColor.g * 0.45 + warmColor.g * 0.154 + fgColor.g * 0.396,
    accentColor.b * 0.45 + warmColor.b * 0.154 + fgColor.b * 0.396, 1.0
  )
  readonly property color darkMajorRest: Qt.rgba(
    accentColor.r * 0.84 + fgColor.r * 0.16,
    accentColor.g * 0.84 + fgColor.g * 0.16,
    accentColor.b * 0.84 + fgColor.b * 0.16, 1.0
  )
  readonly property color darkMajorPeak: Qt.rgba(
    activeHue.r * 0.32 + fgColor.r * 0.68,
    activeHue.g * 0.32 + fgColor.g * 0.68,
    activeHue.b * 0.32 + fgColor.b * 0.68, 1.0
  )
  readonly property color lightReliefShade: Qt.rgba(
    bgColor.r * 0.42 + fgColor.r * 0.58,
    bgColor.g * 0.42 + fgColor.g * 0.58,
    bgColor.b * 0.42 + fgColor.b * 0.58, 1.0
  )
  readonly property color lightMinorInk: Qt.rgba(
    fgColor.r * 0.84 + accentColor.r * 0.16,
    fgColor.g * 0.84 + accentColor.g * 0.16,
    fgColor.b * 0.84 + accentColor.b * 0.16, 1.0
  )
  readonly property color lightMajorPeak: Qt.rgba(
    accentColor.r * 0.72 + fgColor.r * 0.28,
    accentColor.g * 0.72 + fgColor.g * 0.28,
    accentColor.b * 0.72 + fgColor.b * 0.28, 1.0
  )

  readonly property url topoReliefUrl: Qt.resolvedUrl("assets/topo_relief.png")
  readonly property url topoMinorUrl: Qt.resolvedUrl("assets/topo_minor.png")
  readonly property url topoBandAUrl: Qt.resolvedUrl("assets/topo_band_a.png")
  readonly property url topoBandBUrl: Qt.resolvedUrl("assets/topo_band_b.png")

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.986, root.bgColor.g * 0.984, root.bgColor.b * 0.978, 1.0)
          : Qt.rgba(root.bgColor.r * 0.50, root.bgColor.g * 0.50, root.bgColor.b * 0.50, 1.0)
      }
      GradientStop {
        position: 0.50
        color: root.isLight
          ? Qt.rgba(Math.min(1.0, root.bgColor.r * 1.004), Math.min(1.0, root.bgColor.g * 1.004), Math.min(1.0, root.bgColor.b * 1.004), 1.0)
          : Qt.rgba(root.bgColor.r * 0.70, root.bgColor.g * 0.70, root.bgColor.b * 0.70, 1.0)
      }
      GradientStop {
        position: 1.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.972, root.bgColor.g * 0.970, root.bgColor.b * 0.962, 1.0)
          : Qt.rgba(root.bgColor.r * 0.46, root.bgColor.g * 0.46, root.bgColor.b * 0.46, 1.0)
      }
    }
  }

  // Single co-registered transform rig guarantees zero intersecting contour lines.
  Item {
    id: terrainRig
    width: 768
    height: 768
    x: root.width * 0.5 - 384 + root.driftX
    y: root.height * 0.5 - 384 + root.driftY
    scale: root.mapScale
    rotation: root.mapRot

    OpticalSheet {
      sheetSize: 768
      maskSource: root.topoReliefUrl
      radialTint: false
      angleRad: 0.785
      coreStop: 0.50
      coreColor: root.isLight ? root.lightReliefShade : "#000000"
      primaryColor: root.isLight ? root.lightReliefShade : "#000000"
      secondaryColor: root.isLight ? root.fgColor : "#000000"
      opacity: root.isLight ? 0.095 : 0.48
    }

    OpticalSheet {
      sheetSize: 768
      maskSource: root.topoMinorUrl
      radialTint: false
      angleRad: -0.62
      coreStop: 0.52
      coreColor: root.isLight ? root.lightMinorInk : root.accentColor
      primaryColor: root.isLight ? root.lightMinorInk : root.accentColor
      secondaryColor: root.isLight ? root.fgColor : root.darkMajorRest
      opacity: root.isLight
        ? (0.36 + 0.06 * root.strataPulseA)
        : (0.30 + 0.16 * (0.5 * root.strataPulseA + 0.5 * root.strataPulseB))
    }

    OpticalSheet {
      sheetSize: 768
      maskSource: root.topoBandAUrl
      radialTint: false
      angleRad: 0.54
      coreStop: 0.48
      coreColor: root.isLight ? root.accentColor : root.darkMajorRest
      primaryColor: root.isLight ? root.accentColor : root.accentColor
      secondaryColor: root.isLight ? root.lightMajorPeak : root.activeHue
      opacity: root.isLight
        ? (0.86 + 0.13 * root.strataPulseA)
        : (0.66 + 0.33 * root.strataPulseA)
    }

    OpticalSheet {
      sheetSize: 768
      maskSource: root.topoBandBUrl
      radialTint: false
      angleRad: -0.85
      coreStop: 0.44
      coreColor: root.isLight ? root.lightMajorPeak : root.darkMajorPeak
      primaryColor: root.isLight ? root.accentColor : root.activeHue
      secondaryColor: root.isLight ? root.accentColor : root.darkMajorRest
      opacity: root.isLight
        ? (0.86 + 0.13 * root.strataPulseB)
        : (0.64 + 0.35 * root.strataPulseB)
    }
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.962, root.bgColor.g * 0.962, root.bgColor.b * 0.962, 0.22)
          : Qt.rgba(root.bgColor.r * 0.36, root.bgColor.g * 0.36, root.bgColor.b * 0.36, 0.34)
      }
      GradientStop { position: 0.24; color: "transparent" }
      GradientStop { position: 0.76; color: "transparent" }
      GradientStop {
        position: 1.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.962, root.bgColor.g * 0.962, root.bgColor.b * 0.962, 0.26)
          : Qt.rgba(root.bgColor.r * 0.36, root.bgColor.g * 0.36, root.bgColor.b * 0.36, 0.38)
      }
    }
  }
}
