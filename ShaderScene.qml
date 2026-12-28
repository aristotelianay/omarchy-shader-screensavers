import QtQuick
import QtQuick.Window
import qs.Commons
import qs.Commons as Commons

Item {
  id: root

  readonly property real dpr: Math.min(Math.max(Screen.devicePixelRatio || 1.0, 1.0), 2.0)
  property url shaderUrl: Qt.resolvedUrl("shaders/aether.frag.qsb")
  property int fallbackVariant: 0
  property bool fallbackMode: false
  property bool compact: false
  property color bgColor: Commons.Color.background
  property color fgColor: Commons.Color.foreground
  property color accentColor: Commons.Color.accent
  property color warmColor: Commons.Color.warning
  property string fontFamily: Style.font.menuFamily
  property string clockFormat: ""
  property bool active: true
  property real elapsed: 0
  property string clockText: currentClockText()
  property int lastClockSecond: -1

  function currentClockText() {
    const now = new Date()
    const loc = Qt.locale()
    let fmt = ""
    if (root.clockFormat) {
      const stripped = root.clockFormat.replace(/'[^']*'/g, "")
      const match = stripped.match(/[Hh]{1,2}:mm(?::ss)?(?:\s*[Aa][Pp])?/)
      if (match) fmt = match[0]
    }
    if (!fmt) fmt = loc.timeFormat(Locale.ShortFormat)
    return now.toLocaleTimeString(loc, fmt)
  }

  onActiveChanged: if (root.active) root.clockText = root.currentClockText()
  onClockFormatChanged: root.clockText = root.currentClockText()

  Behavior on bgColor { ColorAnimation { duration: 450; easing.type: Easing.InOutCubic } }
  Behavior on fgColor { ColorAnimation { duration: 450; easing.type: Easing.InOutCubic } }
  Behavior on accentColor { ColorAnimation { duration: 450; easing.type: Easing.InOutCubic } }
  Behavior on warmColor { ColorAnimation { duration: 450; easing.type: Easing.InOutCubic } }

  FrameAnimation {
    running: root.active
    onTriggered: {
      root.elapsed += frameTime
      var sec = Math.floor(root.elapsed)
      if (sec !== root.lastClockSecond) {
        root.lastClockSecond = sec
        root.clockText = root.currentClockText()
      }
    }
  }

  Rectangle {
    anchors.fill: parent
    color: root.bgColor
  }

  Loader {
    id: shaderLoader
    anchors.fill: parent
    active: !root.fallbackMode && root.visible
    sourceComponent: shaderComponent
  }

  Component {
    id: shaderComponent

    ShaderEffect {
      anchors.fill: parent
      layer.enabled: true
      layer.smooth: true
      layer.textureSize: Qt.size(Math.max(1, Math.round(width * root.dpr)), Math.max(1, Math.round(height * root.dpr)))
      property real uTime: root.elapsed
      property real uAspect: height > 0 ? width / height : 1.0
      property color uBg: root.bgColor
      property color uFg: root.fgColor
      property color uAccent: root.accentColor
      property color uWarm: root.warmColor
      fragmentShader: root.shaderUrl
    }
  }

  VectorFallback {
    anchors.fill: parent
    visible: root.fallbackMode
    compact: root.compact
    elapsed: root.elapsed
    bgColor: root.bgColor
    fgColor: root.fgColor
    accentColor: root.accentColor
    warmColor: root.warmColor
    variant: root.fallbackVariant
  }

  Text {
    visible: !root.compact
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    anchors.margins: 34
    textFormat: Text.PlainText
    text: root.clockText
    font.family: root.fontFamily
    font.pixelSize: Style.font.caption
    font.letterSpacing: 2.5
    color: root.fgColor
    opacity: 0.45
  }
}
