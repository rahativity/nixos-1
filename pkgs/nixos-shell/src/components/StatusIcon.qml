pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "../services"

// Adaptive Duo-Tone animated top-bar status icons:
// kind: "bell" | "wifi" | "bluetooth" | "brightness" | "volume"
// Zero Canvas / zero extra pollers; each instance mounts only its own Shape via Loader.
Rectangle {
  id: root

  property string kind: "bell"
  property color fgColor: Theme.fgSurface
  property color accentColor: Theme.primary
  property color dangerColor: Theme.error
  property color badgeBorderColor: Theme.surfaceSheet
  property bool active: false
  property bool badgeDot: false
  property int badgeCount: 0
  property string tooltipTitle: ""
  property var tooltipRows: []
  property var tooltipScreen: null
  property string hoverKey: ""

  // Per-kind live state
  property bool dnd: false
  property int signalBars: 3       // wifi: 0..3
  property bool ethernet: false    // wifi: wired mode
  property bool offline: false     // wifi: off / disconnected
  property bool btEnabled: false   // bluetooth
  property bool btConnected: false // bluetooth
  property int level: 60           // brightness (0..100) or volume (0..150)
  property bool muted: false       // volume

  // Incremented to fire lightweight icon micro-animations without untyped Loader.item calls
  property int animTrigger: 0
  readonly property bool hovered: area.containsMouse
  readonly property bool pressed: area.pressed
  readonly property color mutedColor: Theme.applyAlpha(root.fgColor, 0.35)
  readonly property color duoFill: Theme.applyAlpha(root.fgColor, 0.22)

  signal clicked(int button)
  signal scrolled(int deltaY)

  onBadgeCountChanged: if (kind === "bell" && badgeCount > 0) animTrigger += 1
  onBtConnectedChanged: if (kind === "bluetooth" && btConnected) animTrigger += 1
  onLevelChanged: if (kind === "volume") animTrigger += 1
  onMutedChanged: if (kind === "volume") animTrigger += 1

  anchors.verticalCenter: parent ? parent.verticalCenter : undefined
  implicitWidth: row.implicitWidth + 8
  implicitHeight: Style.barHeight
  radius: Style.radiusFull
  color: "transparent"

  Rectangle {
    anchors.centerIn: parent
    width: parent.width
    height: Math.min(24, Style.barHeight - 4)
    radius: height / 2
    color: root.active
      ? Theme.applyAlpha(root.fgColor, 0.16)
      : (root.hovered ? Theme.applyAlpha(root.fgColor, 0.12) : "transparent")

    Behavior on color {
      ColorAnimation { duration: Style.hoverTransitionMs; easing.type: Easing.OutCubic }
    }
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: root.badgeCount > 0 ? 4 : 0
    scale: root.pressed ? 0.90 : 1.0

    Behavior on scale {
      enabled: !Style.reduceMotion
      NumberAnimation { duration: Style.motionFast; easing.type: Easing.OutCubic }
    }

    Item {
      id: iconBox
      anchors.verticalCenter: parent.verticalCenter
      width: 17
      height: 17

      Loader {
        anchors.fill: parent
        sourceComponent: {
          if (root.kind === "wifi") return wifiComp
          if (root.kind === "bluetooth") return btComp
          if (root.kind === "brightness") return sunComp
          if (root.kind === "volume") return volComp
          return bellComp
        }
      }

      // Pulsing unread / captive-portal dot with crisp cutout border
      Rectangle {
        id: dotBadge
        visible: root.badgeDot && root.badgeCount <= 0 && !root.dnd
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: -1
        anchors.rightMargin: -1
        width: 7
        height: 7
        radius: 3.5
        color: root.accentColor
        border.width: 1.5
        border.color: root.badgeBorderColor

        SequentialAnimation {
          running: dotBadge.visible && !Style.reduceMotion
          loops: Animation.Infinite
          NumberAnimation { target: dotBadge; property: "scale"; from: 1.0; to: 1.22; duration: 1100; easing.type: Easing.InOutSine }
          NumberAnimation { target: dotBadge; property: "scale"; from: 1.22; to: 1.0; duration: 1100; easing.type: Easing.InOutSine }
        }
      }
    }

    Rectangle {
      visible: root.badgeCount > 0
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: Math.max(16, badgeTxt.implicitWidth + 8)
      height: 16
      radius: 8
      color: Theme.primary

      Text {
        id: badgeTxt
        anchors.centerIn: parent
        text: root.badgeCount > 99 ? "99+" : String(root.badgeCount)
        textFormat: Text.PlainText
        color: Theme.fgPrimary
        font.family: Style.fontFamily
        font.pixelSize: Style.textXs
        font.weight: Font.Bold
        font.features: Style.tabularNums
      }
    }
  }

  // ── 1. Notifications Bell (Adaptive Duo-Tone + damped pendulum ring) ──────
  Component {
    id: bellComp

    Item {
      id: bellHost
      anchors.fill: parent
      property real swingAngle: 0

      transform: Rotation {
        origin.x: bellHost.width / 2
        origin.y: 2
        angle: bellHost.swingAngle
      }

      SequentialAnimation {
        id: ringAnim
        NumberAnimation { target: bellHost; property: "swingAngle"; to: 15; duration: 85; easing.type: Easing.OutCubic }
        NumberAnimation { target: bellHost; property: "swingAngle"; to: -13; duration: 95; easing.type: Easing.InOutCubic }
        NumberAnimation { target: bellHost; property: "swingAngle"; to: 9; duration: 90; easing.type: Easing.InOutCubic }
        NumberAnimation { target: bellHost; property: "swingAngle"; to: -5; duration: 85; easing.type: Easing.InOutCubic }
        NumberAnimation { target: bellHost; property: "swingAngle"; to: 2; duration: 75; easing.type: Easing.InOutCubic }
        NumberAnimation { target: bellHost; property: "swingAngle"; to: 0; duration: 70; easing.type: Easing.OutCubic }
      }

      Connections {
        target: root
        function onAnimTriggerChanged() {
          if (!Style.reduceMotion && !root.dnd) ringAnim.restart()
        }
        function onHoveredChanged() {
          if (root.hovered && !Style.reduceMotion && !root.dnd) ringAnim.restart()
        }
      }

      Shape {
        width: 24
        height: 24
        scale: parent.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
          strokeColor: root.dnd ? root.mutedColor : root.fgColor
          fillColor: root.dnd ? "transparent" : root.duoFill
          strokeWidth: 1.9
          capStyle: ShapePath.RoundCap
          joinStyle: ShapePath.RoundJoin
          PathSvg { path: "M 18 8 A 6 6 0 0 0 6 8 C 6 15 3 17 3 17 L 21 17 C 21 17 18 15 18 8 Z" }
        }

        ShapePath {
          strokeColor: root.dnd ? root.mutedColor : root.fgColor
          fillColor: "transparent"
          strokeWidth: 1.9
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 13.73 21 A 2 2 0 0 1 10.27 21" }
        }

        ShapePath {
          strokeColor: root.dnd ? root.dangerColor : "transparent"
          fillColor: "transparent"
          strokeWidth: 2.1
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 3 3 L 21 21" }
        }
      }
    }
  }

  // ── 2. Wi-Fi / Ethernet (3-arc cascading duo-tone signal) ─────────────────
  Component {
    id: wifiComp

    Item {
      id: wifiHost
      anchors.fill: parent
      property real waveDot: 1.0
      property real wave1: 1.0
      property real wave2: 1.0
      property real wave3: 1.0

      ParallelAnimation {
        id: wifiRipple
        SequentialAnimation {
          NumberAnimation { target: wifiHost; property: "waveDot"; to: 0.25; duration: 150 }
          NumberAnimation { target: wifiHost; property: "waveDot"; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
          PauseAnimation { duration: 75 }
          NumberAnimation { target: wifiHost; property: "wave1"; to: 0.25; duration: 150 }
          NumberAnimation { target: wifiHost; property: "wave1"; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
          PauseAnimation { duration: 150 }
          NumberAnimation { target: wifiHost; property: "wave2"; to: 0.25; duration: 150 }
          NumberAnimation { target: wifiHost; property: "wave2"; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
        }
        SequentialAnimation {
          PauseAnimation { duration: 225 }
          NumberAnimation { target: wifiHost; property: "wave3"; to: 0.25; duration: 150 }
          NumberAnimation { target: wifiHost; property: "wave3"; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
        }
      }

      Connections {
        target: root
        function onAnimTriggerChanged() {
          if (!Style.reduceMotion && !root.offline && !root.ethernet) wifiRipple.restart()
        }
        function onHoveredChanged() {
          if (root.hovered && !Style.reduceMotion && !root.offline && !root.ethernet) wifiRipple.restart()
        }
      }

      Shape {
        visible: !root.ethernet
        width: 24
        height: 24
        scale: parent.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        // Outer arc (duo-tone accent when strong signal)
        ShapePath {
          strokeColor: Theme.applyAlpha(
            (!root.offline && root.signalBars >= 3) ? root.accentColor : root.mutedColor,
            (!root.offline && root.signalBars >= 3) ? wifiHost.wave3 : 0.35
          )
          fillColor: "transparent"
          strokeWidth: 2.1
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 2.5 8.8 A 14.5 14.5 0 0 1 21.5 8.8" }
        }

        // Middle arc
        ShapePath {
          strokeColor: Theme.applyAlpha(
            (!root.offline && root.signalBars >= 2) ? root.fgColor : root.mutedColor,
            (!root.offline && root.signalBars >= 2) ? wifiHost.wave2 : 0.35
          )
          fillColor: "transparent"
          strokeWidth: 2.1
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 6.2 12.6 A 9.5 9.5 0 0 1 17.8 12.6" }
        }

        // Inner arc
        ShapePath {
          strokeColor: Theme.applyAlpha(
            (!root.offline && root.signalBars >= 1) ? root.fgColor : root.mutedColor,
            (!root.offline && root.signalBars >= 1) ? wifiHost.wave1 : 0.35
          )
          fillColor: "transparent"
          strokeWidth: 2.1
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 9.8 16.3 A 4.5 4.5 0 0 1 14.2 16.3" }
        }

        // Base dot
        ShapePath {
          strokeColor: "transparent"
          fillColor: Theme.applyAlpha(
            (!root.offline && root.signalBars >= 1) ? root.fgColor : root.mutedColor,
            (!root.offline && root.signalBars >= 1) ? wifiHost.waveDot : 0.35
          )
          PathSvg { path: "M 12 18.2 A 1.4 1.4 0 1 0 12 21.0 A 1.4 1.4 0 1 0 12 18.2 Z" }
        }

        // Offline slash
        ShapePath {
          strokeColor: root.offline ? root.dangerColor : "transparent"
          fillColor: "transparent"
          strokeWidth: 2.1
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 3 3 L 21 21" }
        }
      }

      // Wired Ethernet duo-tone icon
      Shape {
        visible: root.ethernet
        width: 24
        height: 24
        scale: parent.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
          strokeColor: root.fgColor
          fillColor: root.duoFill
          strokeWidth: 1.9
          capStyle: ShapePath.RoundCap
          joinStyle: ShapePath.RoundJoin
          PathSvg { path: "M 4 5 H 20 V 15 H 4 Z" }
        }

        ShapePath {
          strokeColor: root.accentColor
          fillColor: "transparent"
          strokeWidth: 2.0
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 12 15 V 20 M 8 20 H 16" }
        }
      }
    }
  }

  // ── 3. Bluetooth (Duo-Tone rune + twin connected accent dots + spring pop) ─
  Component {
    id: btComp

    Item {
      id: btHost
      anchors.fill: parent
      property real popScale: 1.0
      scale: popScale

      SequentialAnimation {
        id: btPop
        NumberAnimation { target: btHost; property: "popScale"; to: 1.18; duration: 120; easing.type: Easing.OutCubic }
        NumberAnimation { target: btHost; property: "popScale"; to: 1.0; duration: 200; easing.type: Easing.OutBack }
      }

      Connections {
        target: root
        function onAnimTriggerChanged() {
          if (!Style.reduceMotion) btPop.restart()
        }
        function onHoveredChanged() {
          if (root.hovered && !Style.reduceMotion) btPop.restart()
        }
      }

      Shape {
        width: 24
        height: 24
        scale: parent.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
          strokeColor: !root.btEnabled ? root.mutedColor : (root.btConnected ? root.accentColor : root.fgColor)
          fillColor: "transparent"
          strokeWidth: 2.0
          capStyle: ShapePath.RoundCap
          joinStyle: ShapePath.RoundJoin
          PathSvg { path: "M 6.5 6.5 L 17.5 17.5 L 12 22 L 12 2 L 17.5 6.5 L 6.5 17.5" }
        }

        // Twin flanking accent dots when connected
        ShapePath {
          strokeColor: "transparent"
          fillColor: (root.btEnabled && root.btConnected) ? root.accentColor : "transparent"
          PathSvg { path: "M 3.2 10.4 A 1.6 1.6 0 1 0 3.2 13.6 A 1.6 1.6 0 1 0 3.2 10.4 Z M 20.8 10.4 A 1.6 1.6 0 1 0 20.8 13.6 A 1.6 1.6 0 1 0 20.8 10.4 Z" }
        }
      }
    }
  }

  // ── 4. Brightness Sun (Duo-Tone 8-ray sun rotating smoothly with level) ───
  Component {
    id: sunComp

    Item {
      id: sunHost
      anchors.fill: parent
      rotation: (root.level * 1.8) + (root.hovered ? 45 : 0)

      Behavior on rotation {
        enabled: !Style.reduceMotion
        NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
      }

      Shape {
        width: 24
        height: 24
        scale: parent.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        // Duo-tone glowing core
        ShapePath {
          strokeColor: root.fgColor
          fillColor: Theme.applyAlpha(root.accentColor, 0.38)
          strokeWidth: 1.9
          PathSvg { path: "M 12 7.8 A 4.2 4.2 0 1 0 12 16.2 A 4.2 4.2 0 1 0 12 7.8 Z" }
        }

        // 8 crisp rays
        ShapePath {
          strokeColor: root.fgColor
          fillColor: "transparent"
          strokeWidth: 1.95
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 12 2.4 V 5.1 M 12 18.9 V 21.6 M 2.4 12 H 5.1 M 18.9 12 H 21.6 M 5.2 5.2 L 7.1 7.1 M 16.9 16.9 L 18.8 18.8 M 18.8 5.2 L 16.9 7.1 M 7.1 16.9 L 5.2 18.8" }
        }
      }
    }
  }

  // ── 5. Volume (Duo-Tone speaker + dynamic waves + red mute X + bounce) ────
  Component {
    id: volComp

    Item {
      id: volHost
      anchors.fill: parent
      property real bounceScale: 1.0
      readonly property bool isMuted: root.muted || root.level <= 0
      scale: bounceScale

      SequentialAnimation {
        id: volBounce
        NumberAnimation { target: volHost; property: "bounceScale"; to: 1.15; duration: 95; easing.type: Easing.OutCubic }
        NumberAnimation { target: volHost; property: "bounceScale"; to: 1.0; duration: 170; easing.type: Easing.OutBack }
      }

      Connections {
        target: root
        function onAnimTriggerChanged() {
          if (!Style.reduceMotion) volBounce.restart()
        }
        function onHoveredChanged() {
          if (root.hovered && !Style.reduceMotion) volBounce.restart()
        }
      }

      Shape {
        width: 24
        height: 24
        scale: parent.width / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        // Speaker cone (duo-tone fill when unmuted)
        ShapePath {
          strokeColor: volHost.isMuted ? root.mutedColor : root.fgColor
          fillColor: volHost.isMuted ? "transparent" : root.duoFill
          strokeWidth: 1.95
          capStyle: ShapePath.RoundCap
          joinStyle: ShapePath.RoundJoin
          PathSvg { path: "M 10.5 5.5 L 6 9.5 L 2.5 9.5 L 2.5 14.5 L 6 14.5 L 10.5 18.5 Z" }
        }

        // Inner sound wave (> 0%)
        ShapePath {
          strokeColor: volHost.isMuted ? "transparent" : root.fgColor
          fillColor: "transparent"
          strokeWidth: 2.0
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 14.5 9.0 A 4.4 4.4 0 0 1 14.5 15.0" }
        }

        // Outer sound wave (>= 50%, duo-tone accent)
        ShapePath {
          strokeColor: (!volHost.isMuted && root.level >= 50)
            ? root.accentColor
            : (volHost.isMuted ? "transparent" : root.mutedColor)
          fillColor: "transparent"
          strokeWidth: 2.0
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 17.8 6.2 A 8.4 8.4 0 0 1 17.8 17.8" }
        }

        // Red X when muted
        ShapePath {
          strokeColor: volHost.isMuted ? root.dangerColor : "transparent"
          fillColor: "transparent"
          strokeWidth: 2.1
          capStyle: ShapePath.RoundCap
          PathSvg { path: "M 15.5 9.5 L 20.5 14.5 M 20.5 9.5 L 15.5 14.5" }
        }
      }
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onEntered: {
      if (root.hoverKey !== "") TooltipService.hoverKey = root.hoverKey
    }
    onExited: {
      if (root.hoverKey !== "" && TooltipService.hoverKey === root.hoverKey) {
        TooltipService.hoverKey = ""
      }
    }
    onClicked: function(mouse) {
      TooltipService.hideAll()
      root.animTrigger += 1
      root.clicked(mouse.button)
    }
    onWheel: function(wheel) {
      root.scrolled(wheel.angleDelta.y)
    }
  }

  TooltipTrigger {
    enabledTooltip: root.tooltipTitle !== "" || (Array.isArray(root.tooltipRows) && root.tooltipRows.length > 0)
    targetScreen: root.tooltipScreen
    tooltipTitle: root.tooltipTitle
    tooltipRows: root.tooltipRows
  }
}
