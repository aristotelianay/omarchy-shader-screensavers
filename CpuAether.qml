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
  readonly property real t: elapsed * 1.30
  readonly property real coronaBreath: 0.88 + 0.16 * Math.sin(elapsed * 1.45)
  readonly property real phi: elapsed * 1.08 + 0.48
  readonly property real lensPhi: -elapsed * 0.84 + 2.18
  readonly property real spanBase: Math.max(1.0, Math.max(width, height * 1.42))
  readonly property real sunShiftX: Math.sin(phi) * width * 0.30
  readonly property real sunShiftY: -0.09 * height * Math.sin(phi * 0.75)
  readonly property real lensShiftX: Math.sin(lensPhi) * width * 0.24

  function mixCol(a, b, w, alpha) {
    return Qt.rgba(a.r * (1.0 - w) + b.r * w, a.g * (1.0 - w) + b.g * w, a.b * (1.0 - w) + b.b * w, alpha)
  }
  function scaleCol(c, f, alpha) {
    return Qt.rgba(Math.min(1.0, c.r * f), Math.min(1.0, c.g * f), Math.min(1.0, c.b * f), alpha)
  }
  function bodyUrl(fam) {
    return fam === 1 ? body1Url : (fam === 2 ? body2Url : body0Url)
  }
  function crestUrl(fam) {
    return fam === 1 ? crest1Url : (fam === 2 ? crest2Url : crest0Url)
  }

  readonly property color pureWhite: "#ffffff"
  readonly property color darkCoronaGold: mixCol(accentColor, warmColor, 0.62, 1.0)
  readonly property color darkIvoryGold: mixCol(warmColor, fgColor, 0.80, 1.0)
  readonly property color lightWarmWash: mixCol(bgColor, warmColor, 0.72, 1.0)
  readonly property color lightCoolWash: mixCol(bgColor, accentColor, 0.66, 1.0)
  readonly property color lightCobaltInk: mixCol(accentColor, fgColor, 0.20, 1.0)
  readonly property color lightBurnishedGold: mixCol(warmColor, accentColor, 0.18, 1.0)
  readonly property color lightIvoryGold: mixCol(warmColor, pureWhite, 0.28, 1.0)

  readonly property url glowUrl: Qt.resolvedUrl("assets/aether_glow.png")
  readonly property url filamentUrl: Qt.resolvedUrl("assets/aether_filament.png")
  readonly property url body0Url: Qt.resolvedUrl("assets/aether_body_0.png")
  readonly property url body1Url: Qt.resolvedUrl("assets/aether_body_1.png")
  readonly property url body2Url: Qt.resolvedUrl("assets/aether_body_2.png")
  readonly property url crest0Url: Qt.resolvedUrl("assets/aether_crest_0.png")
  readonly property url crest1Url: Qt.resolvedUrl("assets/aether_crest_1.png")
  readonly property url crest2Url: Qt.resolvedUrl("assets/aether_crest_2.png")

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.968, root.bgColor.g * 0.965, root.bgColor.b * 0.956, 1.0)
          : root.scaleCol(root.bgColor, 0.28, 1.0)
      }
      GradientStop {
        position: 0.46
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.997, root.bgColor.g * 0.996, root.bgColor.b * 0.993, 1.0)
          : root.scaleCol(root.bgColor, 0.40, 1.0)
      }
      GradientStop {
        position: 1.0
        color: root.isLight
          ? Qt.rgba(root.bgColor.r * 0.960, root.bgColor.g * 0.958, root.bgColor.b * 0.949, 1.0)
          : root.scaleCol(root.bgColor, 0.25, 1.0)
      }
    }
  }

  OpticalSheet {
    sheetSize: 384
    maskSource: root.glowUrl
    radialTint: true
    coreStop: 0.48
    coreColor: root.isLight ? root.lightWarmWash : root.mixCol(root.warmColor, root.fgColor, 0.36, 1.0)
    primaryColor: root.isLight ? root.lightWarmWash : root.darkCoronaGold
    secondaryColor: root.isLight ? root.lightCoolWash : root.accentColor
    x: root.width * 0.5 - 192 + root.sunShiftX
    y: root.height * 0.34 - 192 + root.sunShiftY
    transform: [
      Scale {
        origin.x: 192
        origin.y: 192
        xScale: (root.spanBase * 1.26) / 384.0 * root.coronaBreath
        yScale: (Math.max(1.0, root.height) * 0.86) / 384.0 * root.coronaBreath
      }
    ]
    opacity: root.isLight ? 0.42 : 0.36
  }

  OpticalSheet {
    sheetSize: 384
    maskSource: root.filamentUrl
    radialTint: true
    coreStop: 0.52
    coreColor: root.isLight ? root.lightCobaltInk : root.darkIvoryGold
    primaryColor: root.isLight ? root.lightCobaltInk : root.darkCoronaGold
    secondaryColor: root.accentColor
    x: root.width * 0.5 - 192 + root.lensShiftX
    y: root.height * 0.26 - 192 + Math.sin(root.t * 0.72) * root.height * 0.022
    rotation: 1.9 * Math.sin(root.t * 0.48)
    transform: [
      Scale {
        origin.x: 192
        origin.y: 192
        xScale: (root.spanBase * 1.38) / 384.0
        yScale: (Math.max(1.0, root.height) * 0.42) / 384.0
      }
    ]
    opacity: root.isLight ? 0.78 : (0.48 + 0.18 * Math.cos(root.lensPhi))
  }

  // 7 painter's-order 3D-layered folded obsidian & sumi-ink optical silk wave ribbons.
  Repeater {
    model: 7

    Item {
      id: wave
      required property int index

      readonly property real depth: index / 6.0
      readonly property int fam: index % 3
      readonly property bool isHero: index >= 4
      readonly property real heroStep: Math.max(0.0, (index - 4) / 2.0)
      readonly property real dirSign: (index % 2 === 0) ? 1.0 : -1.0
      readonly property real flipSign: (index === 1 || index === 3 || index === 5) ? -1.0 : 1.0
      readonly property real baseY: root.height * (0.30 + 0.39 * depth)
      readonly property real slideX: dirSign * Math.sin(root.t * (0.52 + index * 0.055) + index * 1.15) * root.spanBase * (0.115 + 0.045 * depth)
        + Math.cos(root.t * (0.34 + index * 0.04) + index * 0.74) * root.spanBase * 0.042
      readonly property real heaveY: Math.sin(root.t * (0.66 + index * 0.05) + index * 0.92) * root.height * (0.024 + 0.012 * depth)
      readonly property real foldBreath: 1.0 + 0.18 * Math.sin(root.t * (0.58 + index * 0.065) + index * 1.08)
      readonly property real tiltDeg: dirSign * 2.1 * Math.sin(root.t * (0.44 + index * 0.045) + index * 0.86)
      readonly property real sunProx: Math.exp(-Math.pow((slideX - root.sunShiftX * 0.55) / Math.max(1.0, root.spanBase * 0.44), 2.0))
      readonly property real crestPulse: 0.68 + 0.32 * (0.55 * sunProx + 0.45 * (0.5 + 0.5 * Math.sin(root.t * (0.84 + index * 0.07) + index * 1.25)))
      readonly property color sumiBase: root.mixCol(root.fgColor, root.bgColor, 0.17 - 0.11 * heroStep, 1.0)
      readonly property color darkUpperRim: root.mixCol(root.scaleCol(root.bgColor, 0.33, 1.0), root.darkCoronaGold, 0.09 + 0.07 * depth, 1.0)

      width: 384
      height: 384
      x: root.width * 0.5 - 192 + slideX
      y: baseY - 192 + heaveY
      rotation: tiltDeg
      transform: [
        Scale {
          origin.x: 192
          origin.y: 192
          xScale: wave.flipSign * ((root.spanBase * (1.70 + 0.16 * wave.depth)) / 384.0)
          yScale: ((Math.max(1.0, root.height) * (0.35 + 0.14 * wave.depth)) / 384.0) * wave.foldBreath
        }
      ]

      OpticalSheet {
        sheetSize: 384
        maskSource: root.bodyUrl(wave.fam)
        radialTint: false
        angleRad: 1.5708
        coreStop: 0.46
        coreColor: root.isLight
          ? (wave.isHero ? root.mixCol(wave.sumiBase, root.warmColor, 0.12, 1.0) : root.lightWarmWash)
          : wave.darkUpperRim
        primaryColor: root.isLight
          ? (wave.isHero ? root.scaleCol(wave.sumiBase, 0.90, 1.0) : root.lightCoolWash)
          : root.scaleCol(root.bgColor, 0.18, 1.0)
        secondaryColor: root.isLight
          ? (wave.isHero ? wave.sumiBase : root.scaleCol(root.bgColor, 0.992, 1.0))
          : root.scaleCol(root.bgColor, 0.12, 1.0)
        opacity: root.isLight
          ? (wave.isHero ? 0.98 : (0.58 + 0.18 * wave.depth))
          : (0.88 + 0.11 * wave.depth)
      }

      OpticalSheet {
        sheetSize: 384
        maskSource: root.crestUrl(wave.fam)
        radialTint: true
        coreStop: 0.46
        coreColor: root.isLight
          ? (wave.isHero ? root.lightIvoryGold : root.mixCol(root.lightCobaltInk, root.warmColor, 0.24, 1.0))
          : root.darkIvoryGold
        primaryColor: root.isLight
          ? (wave.isHero ? root.lightBurnishedGold : root.lightCobaltInk)
          : root.darkCoronaGold
        secondaryColor: root.isLight ? root.lightCobaltInk : root.accentColor
        opacity: root.isLight
          ? ((wave.isHero ? (0.88 + 0.12 * wave.heroStep) : (0.74 + 0.18 * wave.depth)) * (0.84 + 0.16 * wave.crestPulse))
          : ((0.58 + 0.40 * wave.depth) * wave.crestPulse)
      }
    }
  }

  OpticalSheet {
    sheetSize: 384
    maskSource: root.glowUrl
    radialTint: true
    coreStop: 0.44
    coreColor: root.isLight ? root.lightWarmWash : root.darkIvoryGold
    primaryColor: root.isLight ? root.lightWarmWash : root.darkCoronaGold
    secondaryColor: root.isLight ? root.lightCoolWash : root.accentColor
    x: root.width * 0.5 - 192 + root.sunShiftX * 0.88
    y: root.height * 0.54 - 192 - root.sunShiftY * 0.55
    transform: [
      Scale {
        origin.x: 192
        origin.y: 192
        xScale: (root.spanBase * 0.84) / 384.0
        yScale: (Math.max(1.0, root.height) * 0.62) / 384.0
      }
    ]
    opacity: root.isLight ? 0.14 : 0.18
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: root.isLight ? root.scaleCol(root.bgColor, 0.956, 0.24) : root.scaleCol(root.bgColor, 0.24, 0.36)
      }
      GradientStop { position: 0.22; color: "transparent" }
      GradientStop { position: 0.78; color: "transparent" }
      GradientStop {
        position: 1.0
        color: root.isLight ? root.scaleCol(root.bgColor, 0.952, 0.28) : root.scaleCol(root.bgColor, 0.22, 0.42)
      }
    }
  }
}
