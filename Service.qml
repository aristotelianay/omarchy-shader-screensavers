import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
  id: root

  property var shell: null
  property var manifest: null

  readonly property string pluginId: (manifest && manifest.id) || "aristotelianay.shader-trio"
  readonly property bool sessionLocked: !!(root.shell && root.shell.sessionLocked)
  property int screensaverSeconds: 150
  property int lockSeconds: 300
  property bool autoSummoned: false
  property bool pendingRearm: false

  readonly property int triggerTimeout: screensaverSeconds > 0
    ? Math.max(5, screensaverSeconds - 2)
    : 0

  function parseConfig(raw) {
    let nextScreensaver = 150
    let nextLock = 300
    try {
      const cfg = raw ? JSON.parse(raw) : null
      if (cfg && cfg.idle) {
        if (typeof cfg.idle.screensaver === "number")
          nextScreensaver = Math.max(0, Math.round(cfg.idle.screensaver))
        if (typeof cfg.idle.lock === "number")
          nextLock = Math.max(0, Math.round(cfg.idle.lock))
      }
    } catch (err) {
      return
    }
    root.screensaverSeconds = nextScreensaver
    root.lockSeconds = nextLock
  }

  function retimeIdleMonitor() {
    if (idleMonitor.isIdle) {
      root.pendingRearm = true
      return
    }
    root.pendingRearm = false
    if (root.triggerTimeout > 0 && !root.sessionLocked)
      idleMonitorRearmTimer.restart()
  }

  function handleProbeResult(line) {
    if (String(line).trim() !== "ok") return
    if (!idleMonitor.isIdle || !root.shell) return
    if (root.shell.sessionLocked || root.shell.isPluginOpen(root.pluginId)) return

    root.shell.summon(root.pluginId, "{}")
    root.autoSummoned = true
    if (root.lockSeconds > root.screensaverSeconds) {
      autoLockTimer.interval = (root.lockSeconds - root.screensaverSeconds) * 1000
      autoLockTimer.restart()
    }
  }

  onTriggerTimeoutChanged: retimeIdleMonitor()
  onSessionLockedChanged: {
    autoLockTimer.stop()
    root.autoSummoned = false
    if (root.shell && root.shell.isPluginOpen(root.pluginId))
      root.shell.hide(root.pluginId)
  }

  FileView {
    id: shellConfigFile
    path: Quickshell.env("HOME") + "/.config/omarchy/shell.json"
    watchChanges: true
    printErrors: false
    onLoaded: root.parseConfig(text())
    onFileChanged: reload()
  }

  IdleMonitor {
    id: idleMonitor
    timeout: Math.max(1, root.triggerTimeout)
    enabled: root.triggerTimeout > 0
      && !root.sessionLocked
      && !idleMonitorRearmTimer.running
    respectInhibitors: true
    onIsIdleChanged: {
      if (isIdle) {
        if (!idleGateProbe.running) idleGateProbe.running = true
      } else {
        if (!(root.shell && root.shell.isPluginOpen(root.pluginId))) {
          autoLockTimer.stop()
          root.autoSummoned = false
        }
        if (root.pendingRearm) root.retimeIdleMonitor()
      }
    }
  }

  Timer {
    id: idleMonitorRearmTimer
    interval: 150
    repeat: false
  }

  Timer {
    id: autoLockTimer
    repeat: false
    onTriggered: {
      if (root.autoSummoned && root.shell && root.shell.isPluginOpen(root.pluginId)
        && !root.shell.sessionLocked) {
        root.shell.hide(root.pluginId)
        root.autoSummoned = false
        if (!lockProcess.running) lockProcess.running = true
      }
    }
  }

  Process {
    id: idleGateProbe
    command: [
      "bash",
      "-c",
      "[[ ! -f \"$HOME/.local/state/omarchy/toggles/screensaver-off\" ]] && omarchy-shell idle status 2>/dev/null | grep -q '\"enabled\":true' && echo ok || echo skip"
    ]
    stdout: SplitParser {
      onRead: function(line) { root.handleProbeResult(line) }
    }
  }

  Process {
    id: lockProcess
    command: ["omarchy-system-lock"]
  }
}
