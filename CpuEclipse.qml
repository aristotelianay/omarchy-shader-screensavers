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
  readonly property real radius: Math.min(height * 0.32, width * 0.34)
  readonly property real coronaScale: Math.max(1, radius) / 144.0
  readonly property real coronaBreath: 0.88 + 0.16 * Math.sin(elapsed * 0.90)
  readonly property real orbitRot: -elapsed * 33.23
  readonly property real sunAngle: -0.68 - elapsed * 0.58

  readonly property color sumiDiscTop: Qt.rgba(
    fgColor.r * 0.93 + bgColor.r * 0.07,
    fgColor.g * 0.93 + bgColor.g * 0.07,
    fgColor.b * 0.93 + bgColor.b * 0.07, 1.0
  )
  readonly property color sumiDiscCore: Qt.rgba(
    fgColor.r * 0.96 + bgColor.r * 0.04,
    fgColor.g * 0.96 + bgColor.g * 0.04,
    fgColor.b * 0.96 + bgColor.b * 0.04, 1.0
  )
  readonly property color darkCoronaMid: Qt.rgba(
    accentColor.r * 0.38 + warmColor.r * 0.62,
    accentColor.g * 0.38 + warmColor.g * 0.62,
    accentColor.b * 0.38 + warmColor.b * 0.62, 1.0
  )
  readonly property color darkLimbCore: Qt.rgba(
    warmColor.r * 0.20 + fgColor.r * 0.80,
    warmColor.g * 0.20 + fgColor.g * 0.80,
    warmColor.b * 0.20 + fgColor.b * 0.80, 1.0
  )
  readonly property color darkLensTint: Qt.rgba(
    accentColor.r * 0.42 + warmColor.r * 0.20 + fgColor.r * 0.38,
    accentColor.g * 0.42 + warmColor.g * 0.20 + fgColor.g * 0.38,
    accentColor.b * 0.42 + warmColor.b * 0.20 + fgColor.b * 0.38, 1.0
  )
  readonly property color lightSolarGold: Qt.rgba(
    bgColor.r * 0.30 + warmColor.r * 0.70,
    bgColor.g * 0.30 + warmColor.g * 0.70,
    bgColor.b * 0.30 + warmColor.b * 0.70, 1.0
  )
  readonly property color lightOuterSilk: Qt.rgba(
    bgColor.r * 0.40 + accentColor.r * 0.60,
    bgColor.g * 0.40 + accentColor.g * 0.60,
    bgColor.b * 0.40 + accentColor.b * 0.60, 1.0
  )
  readonly property color lightOrbitCobalt: Qt.rgba(
    accentColor.r * 0.82 + fgColor.r * 0.18,
    accentColor.g * 0.82 + fgColor.g * 0.18,
    accentColor.b * 0.82 + fgColor.b * 0.18, 1.0
  )
  readonly property url coronaUrl: Qt.resolvedUrl("assets/eclipse_corona.png")
  readonly property url arcUrl: Qt.resolvedUrl("assets/eclipse_arc.png")

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.968, root.bgColor.g * 0.966, root.bgColor.b * 0.958, 1.0)
          : Qt.rgba(root.bgColor.r * 0.27, root.bgColor.g * 0.27, root.bgColor.b * 0.27, 1.0)
      }
      GradientStop {
        position: 0.50
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.997, root.bgColor.g * 0.996, root.bgColor.b * 0.994, 1.0)
          : Qt.rgba(root.bgColor.r * 0.39, root.bgColor.g * 0.39, root.bgColor.b * 0.39, 1.0)
      }
      GradientStop {
        position: 1.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.962, root.bgColor.g * 0.960, root.bgColor.b * 0.952, 1.0)
          : Qt.rgba(root.bgColor.r * 0.26, root.bgColor.g * 0.26, root.bgColor.b * 0.26, 1.0)
      }
    }
  }

  OpticalSheet {
    maskSource: root.coronaUrl
    radialTint: true
    coreStop: root.isLight ? 0.62 : 0.58
    coreColor: root.isLight ? root.warmColor : root.darkLimbCore
    primaryColor: root.isLight ? root.lightSolarGold : root.darkCoronaMid
    secondaryColor: root.isLight ? root.lightOuterSilk : root.accentColor
    x: root.width * 0.5 - 256
    y: root.height * 0.5 - 256
    scale: root.coronaScale * (0.97 + 0.045 * root.coronaBreath)
    rotation: root.orbitRot
    opacity: root.isLight ? 0.72 : 0.95
  }

  OpticalSheet {
    maskSource: root.coronaUrl
    radialTint: true
    coreStop: 0.56
    coreColor: root.isLight ? "#fffdf4" : root.fgColor
    primaryColor: root.isLight ? root.warmColor : root.darkLimbCore
    secondaryColor: root.isLight ? root.lightSolarGold : root.darkCoronaMid
    x: root.width * 0.5 - 256
    y: root.height * 0.5 - 256
    scale: root.coronaScale * (0.994 + 0.010 * Math.sin(root.elapsed * 0.90))
    rotation: root.orbitRot
    opacity: root.isLight ? 0.78 : 0.68
  }

  OpticalSheet {
    maskSource: root.arcUrl
    radialTint: true
    coreStop: 0.68
    coreColor: root.isLight ? root.lightOrbitCobalt : root.darkLensTint
    primaryColor: root.isLight ? root.accentColor : root.darkLensTint
    secondaryColor: root.accentColor
    x: root.width * 0.5 - 256
    y: root.height * 0.5 - 256
    scale: root.coronaScale * (0.952 + 0.049 * root.coronaBreath)
    rotation: root.elapsed * 23.93
    opacity: root.isLight ? 0.86 : 0.28
  }

  Rectangle {
    x: root.width * 0.5 - root.radius + Math.cos(root.sunAngle) * (root.isLight ? 2.2 : 1.9)
    y: root.height * 0.5 - root.radius + Math.sin(root.sunAngle) * (root.isLight ? 2.2 : 1.9)
    width: root.radius * 2
    height: width
    radius: root.radius
    antialiasing: true
    color: root.isLight ? root.warmColor : root.darkCoronaMid
    opacity: root.isLight ? 0.94 : 0.88
  }

  Rectangle {
    x: root.width * 0.5 - root.radius + Math.cos(root.sunAngle) * 1.3
    y: root.height * 0.5 - root.radius + Math.sin(root.sunAngle) * 1.3
    width: root.radius * 2
    height: width
    radius: root.radius
    antialiasing: true
    color: root.isLight ? "#fffef6" : "#fff7ee"
    opacity: root.isLight ? 0.96 : 0.95
  }

  Rectangle {
    anchors.centerIn: parent
    width: root.radius * 2
    height: width
    radius: root.radius
    antialiasing: true
    border.width: 1.0
    border.color: root.isLight
      ? Qt.rgba(root.accentColor.r * 0.65 + root.warmColor.r * 0.35, root.accentColor.g * 0.65 + root.warmColor.g * 0.35, root.accentColor.b * 0.65 + root.warmColor.b * 0.35, 0.11)
      : Qt.rgba(root.fgColor.r * 0.52 + root.accentColor.r * 0.48, root.fgColor.g * 0.52 + root.accentColor.g * 0.48, root.fgColor.b * 0.52 + root.accentColor.b * 0.48, 0.11)
    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: root.isLight
          ? root.sumiDiscTop
          : Qt.rgba(root.bgColor.r * 0.30, root.bgColor.g * 0.30, root.bgColor.b * 0.30, 1.0)
      }
      GradientStop {
        position: 1.0
        color: root.isLight
          ? root.sumiDiscCore
          : Qt.rgba(root.bgColor.r * 0.22, root.bgColor.g * 0.22, root.bgColor.b * 0.22, 1.0)
      }
    }
  }
}
