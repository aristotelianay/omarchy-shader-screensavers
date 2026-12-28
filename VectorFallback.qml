import QtQuick
import qs.Commons as Commons

Item {
  id: root

  property real elapsed: 0
  property bool compact: false
  property color bgColor: Commons.Color.background
  property color fgColor: Commons.Color.foreground
  property color accentColor: Commons.Color.accent
  property color warmColor: Commons.Color.warning
  property int variant: 0

  Loader {
    anchors.fill: parent
    active: root.visible
    sourceComponent: root.variant === 1
      ? prismComponent
      : (root.variant === 2
        ? eclipseComponent
        : (root.variant === 3
          ? topographComponent
          : (root.variant === 4 ? monolithComponent : aetherComponent)))
  }

  Component {
    id: aetherComponent

    CpuAether {
      elapsed: root.elapsed
      bgColor: root.bgColor
      fgColor: root.fgColor
      accentColor: root.accentColor
      warmColor: root.warmColor
    }
  }

  Component {
    id: prismComponent

    CpuPrism {
      elapsed: root.elapsed
      bgColor: root.bgColor
      fgColor: root.fgColor
      accentColor: root.accentColor
      warmColor: root.warmColor
    }
  }

  Component {
    id: eclipseComponent

    CpuEclipse {
      elapsed: root.elapsed
      bgColor: root.bgColor
      fgColor: root.fgColor
      accentColor: root.accentColor
      warmColor: root.warmColor
    }
  }

  Component {
    id: topographComponent

    CpuTopograph {
      elapsed: root.elapsed
      bgColor: root.bgColor
      fgColor: root.fgColor
      accentColor: root.accentColor
      warmColor: root.warmColor
    }
  }

  Component {
    id: monolithComponent

    CpuMonolith {
      elapsed: root.elapsed
      bgColor: root.bgColor
      fgColor: root.fgColor
      accentColor: root.accentColor
      warmColor: root.warmColor
    }
  }
}
