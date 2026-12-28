import QtQuick
import qs.Commons as Commons

Canvas {
  id: root

  property int sheetSize: 512
  width: sheetSize
  height: sheetSize
  renderTarget: Canvas.Image
  smooth: true
  antialiasing: true

  property url maskSource
  property color coreColor: Commons.Color.foreground
  property color primaryColor: Commons.Color.accent
  property color secondaryColor: Commons.Color.warning
  property real coreStop: 0.26
  property bool radialTint: true
  property real angleRad: 0.6
  property bool dirty: true

  function cssRgba(c, a) {
    return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")"
  }

  function scheduleTint() {
    dirty = true
    if (visible && available)
      requestPaint()
  }

  onMaskSourceChanged: {
    dirty = true
    if (available && maskSource.toString() !== "")
      loadImage(maskSource)
    if (visible && available)
      requestPaint()
  }
  onCoreColorChanged: scheduleTint()
  onPrimaryColorChanged: scheduleTint()
  onSecondaryColorChanged: scheduleTint()
  onCoreStopChanged: scheduleTint()
  onRadialTintChanged: scheduleTint()
  onAngleRadChanged: scheduleTint()
  onSheetSizeChanged: scheduleTint()

  onAvailableChanged: {
    if (available && maskSource.toString() !== "" && !isImageLoaded(maskSource))
      loadImage(maskSource)
    if (visible && available && dirty)
      requestPaint()
  }

  onVisibleChanged: {
    if (visible && available && dirty)
      requestPaint()
  }

  onImageLoaded: {
    if (visible && available)
      requestPaint()
  }

  onPaint: {
    if (maskSource.toString() === "")
      return
    if (!isImageLoaded(maskSource)) {
      loadImage(maskSource)
      return
    }
    var ctx = getContext("2d")
    ctx.globalCompositeOperation = "source-over"
    ctx.clearRect(0, 0, width, height)
    ctx.drawImage(maskSource, 0, 0, width, height)
    ctx.globalCompositeOperation = "source-in"
    var cx = width * 0.5
    var cy = height * 0.5
    var grad
    if (radialTint) {
      grad = ctx.createRadialGradient(cx, cy, width * 0.02, cx, cy, width * 0.49)
    } else {
      const dx = Math.cos(angleRad) * cx
      const dy = Math.sin(angleRad) * cy
      grad = ctx.createLinearGradient(cx - dx, cy - dy, cx + dx, cy + dy)
    }
    grad.addColorStop(0.0, cssRgba(coreColor, 1.0))
    grad.addColorStop(Math.max(0.05, Math.min(0.95, coreStop)), cssRgba(primaryColor, 1.0))
    grad.addColorStop(1.0, cssRgba(secondaryColor, 1.0))
    ctx.fillStyle = grad
    ctx.fillRect(0, 0, width, height)
    ctx.globalCompositeOperation = "source-over"
    dirty = false
  }
}
