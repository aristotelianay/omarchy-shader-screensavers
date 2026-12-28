import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Item {
  id: root

  property var shell: null
  property var manifest: null
  property bool opened: false
  property int activeScene: 0
  property bool triptychMode: false
  property bool fallbackMode: false
  property double openedAtMs: 0
  property real anchorX: -1
  property real anchorY: -1
  readonly property bool sessionLocked: !!(root.shell && root.shell.sessionLocked)

  onSessionLockedChanged: {
    if (root.opened) root.dismiss()
  }

  readonly property var sceneUrls: [
    Qt.resolvedUrl("shaders/aether.frag.qsb"),
    Qt.resolvedUrl("shaders/prism.frag.qsb"),
    Qt.resolvedUrl("shaders/eclipse.frag.qsb"),
    Qt.resolvedUrl("shaders/topograph.frag.qsb"),
    Qt.resolvedUrl("shaders/monolith.frag.qsb")
  ]
  readonly property string systemClockFormat: {
    const layout = (root.shell && root.shell.barConfig && root.shell.barConfig.layout)
      || (root.shell && root.shell.shellConfig && root.shell.shellConfig.bar
        && root.shell.shellConfig.bar.layout)
    if (!layout) return ""
    const sections = ["left", "centerBegin", "center", "centerEnd", "right", "tray"]
    for (let i = 0; i < sections.length; i++) {
      const items = layout[sections[i]]
      if (!items || !items.length) continue
      for (let j = 0; j < items.length; j++) {
        const entry = items[j]
        if (entry && entry.id === "omarchy.clock" && typeof entry.format === "string")
          return entry.format
      }
    }
    return ""
  }

  function open(payloadJson) {
    if (root.sessionLocked) return
    root.openedAtMs = Date.now()
    root.anchorX = -1
    root.anchorY = -1
    root.opened = true
    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }
  function close() { root.opened = false }
  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide((root.manifest && root.manifest.id) || "aristotelianay.shader-trio")
  }
  function toggle() { if (root.opened) root.dismiss(); else root.open("{}") }

  IdleInhibitor {
    enabled: root.opened
    window: panel
  }

  OverlayWindow {
    id: panel
    shown: root.opened
    WlrLayershell.namespace: "omarchy-shader-trio"

    ShaderScene {
      anchors.fill: parent
      visible: !root.triptychMode
      active: root.opened && !root.triptychMode
      fallbackMode: root.fallbackMode
      fallbackVariant: root.activeScene
      shaderUrl: root.sceneUrls[root.activeScene]
      clockFormat: root.systemClockFormat
      bgColor: Commons.Color.background
      fgColor: Commons.Color.foreground
      accentColor: Commons.Color.accent
      warmColor: Commons.Color.warning
      fontFamily: Style.font.menuFamily
    }

    Row {
      anchors.fill: parent
      visible: root.triptychMode

      Repeater {
        model: 5

        Item {
          id: pane
          required property int index
          width: (parent.width - 4) / 5 + (index === 4 ? 0 : 1)
          height: parent.height

          ShaderScene {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: divider.visible ? divider.left : parent.right
            active: root.opened && root.triptychMode
            compact: true
            fallbackMode: root.fallbackMode
            fallbackVariant: pane.index
            shaderUrl: root.sceneUrls[pane.index]
            clockFormat: root.systemClockFormat
            bgColor: Commons.Color.background
            fgColor: Commons.Color.foreground
            accentColor: Commons.Color.accent
            warmColor: Commons.Color.warning
            fontFamily: Style.font.menuFamily
          }

          Rectangle {
            id: divider
            visible: pane.index < 4
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: 1
            color: Commons.Color.foreground
            opacity: 0.16
          }
        }
      }
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      onClicked: root.dismiss()
      onPositionChanged: function(mouse) {
        if (!root.opened) return
        if (Date.now() - root.openedAtMs < 700) {
          if (root.anchorX < 0) {
            root.anchorX = mouse.x
            root.anchorY = mouse.y
          }
          return
        }
        if (root.anchorX < 0) {
          root.anchorX = mouse.x
          root.anchorY = mouse.y
          return
        }
        const dx = mouse.x - root.anchorX
        const dy = mouse.y - root.anchorY
        if (dx * dx + dy * dy > 18 * 18) root.dismiss()
      }
    }

    Item {
      id: keyCatcher
      anchors.fill: parent
      focus: true

      Keys.priority: Keys.BeforeItem
      Keys.onPressed: function(event) {
        if (event.key >= Qt.Key_1 && event.key <= Qt.Key_5) {
          root.activeScene = event.key - Qt.Key_1
          root.triptychMode = false
          event.accepted = true
        } else if (event.key === Qt.Key_S) {
          root.triptychMode = !root.triptychMode
          event.accepted = true
        } else if (event.key === Qt.Key_F) {
          root.fallbackMode = !root.fallbackMode
          event.accepted = true
        } else if (event.key === Qt.Key_Escape || event.key === Qt.Key_Space
          || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
          root.dismiss()
          event.accepted = true
        }
      }
    }
  }
}
