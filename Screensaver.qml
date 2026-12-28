import QtQuick

Item {
  id: root

  property real time: 0
  property int fps: 30
  property var colors: ({})
  property string branding: ""

  readonly property var scenes: [
    "screensavers/aether/aether.frag.qsb",
    "screensavers/prism/prism.frag.qsb",
    "screensavers/eclipse/eclipse.frag.qsb",
    "screensavers/topograph/topograph.frag.qsb",
    "screensavers/monolith/monolith.frag.qsb"
  ]

  readonly property real cycleSec: 45.0
  readonly property int sceneIndex: Math.floor(Math.max(0, root.time) / cycleSec) % scenes.length
  readonly property real phase: Math.max(0, root.time) % cycleSec
  readonly property real fadeSec: 0.75
  readonly property real scrimOpacity: (root.time >= cycleSec && phase < fadeSec)
    ? (1.0 - phase / fadeSec)
    : (phase > cycleSec - fadeSec ? (phase - (cycleSec - fadeSec)) / fadeSec : 0.0)

  ShaderEffect {
    anchors.fill: parent
    blending: false
    property color uBg: root.colors.background ?? "#121212"
    property color uFg: root.colors.foreground ?? "#bebebe"
    property color uAccent: root.colors.accent ?? "#e68e0d"
    property color uWarm: root.colors.yellow ?? root.colors.orange ?? root.colors.accent ?? "#d4a24c"
    property real uTime: root.time % 3600.0
    property real uAspect: width / Math.max(1, height)
    fragmentShader: root.scenes[root.sceneIndex]
  }

  Rectangle {
    anchors.fill: parent
    color: root.colors.background ?? "#121212"
    opacity: root.scrimOpacity
    visible: opacity > 0.001
  }
}
