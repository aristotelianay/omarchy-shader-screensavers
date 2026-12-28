import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
  id: root

  property url shaderUrl: Qt.resolvedUrl("shaders/topograph.frag.qsb")
  property int fallbackVariant: 0
  property bool fallbackMode: false
  property bool compact: false
  property color bgColor: Commons.Color.background
  property color fgColor: Commons.Color.foreground
  property color accentColor: Commons.Color.accent
  property color warmColor: Commons.Color.warning
  property string titleText: "TOPOGRAPH"
  property string fontFamily: Style.font.menuFamily
  property bool active: true
  property real elapsed: 0
  property string clockText: currentClockText()
  property int lastClockSecond: -1

  function currentClockText() {
    var now = new Date()
    return String(now.getHours()).padStart(2, "0") + ":" + String(now.getMinutes()).padStart(2, "0")
  }

  onActiveChanged: if (root.active) root.clockText = root.currentClockText()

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
      layer.textureSize: Qt.size(Math.max(1, Math.round(width * 0.75)), Math.max(1, Math.round(height * 0.75)))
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

  Column {
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    anchors.margins: root.compact ? 18 : 34
    spacing: Style.spacing.xs

    Text {
      textFormat: Text.PlainText
      text: root.titleText
      font.family: root.fontFamily
      font.pixelSize: root.compact ? Style.font.caption : Style.font.body
      font.letterSpacing: root.compact ? 3 : 5
      color: root.fgColor
      opacity: 0.65
    }

    Text {
      visible: !root.compact
      textFormat: Text.PlainText
      text: root.clockText
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      font.letterSpacing: 3
      color: root.fgColor
      opacity: 0.38
    }
  }
}
