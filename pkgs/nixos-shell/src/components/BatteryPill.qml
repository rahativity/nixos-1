pragma ComponentBehavior: Bound
import QtQuick
import "../services"

// Adaptive Duo-Tone animated Battery Pill:
// Bordered translucent capsule, smooth animated width fill, high-contrast dual-layer text,
// inline charging bolt with gentle breathing glow, and low-battery warning.
Rectangle {
  id: batBtn

  property color fgColor: Theme.fgSurface
  property bool useDarkFg: !Theme.isDarkMode
  property string tooltipTitle: ""
  property var tooltipRows: []
  property var tooltipScreen: null
  signal clicked(int button)

  readonly property int pct: Math.max(0, Math.min(100, BatteryService.percentage))
  readonly property bool hasBat: BatteryService.hasBattery
  readonly property bool charging: BatteryService.isCharging
  readonly property bool lowBattery: !charging && pct <= 15
  readonly property bool active: ShellState.powerMenuOpen
  readonly property bool hovered: batArea.containsMouse

  readonly property color fillColor: batBtn.lowBattery
    ? Theme.error
    : (batBtn.charging ? Theme.success : Theme.primary)
  readonly property color borderColor: batBtn.lowBattery
    ? Theme.applyAlpha(Theme.error, 0.85)
    : (batBtn.charging ? Theme.applyAlpha(Theme.success, 0.85) : Theme.applyAlpha(batBtn.fgColor, 0.45))
  readonly property color trackColor: batBtn.lowBattery
    ? Theme.applyAlpha(Theme.error, 0.22)
    : Theme.applyAlpha(batBtn.fgColor, 0.16)
  readonly property color textOverFill: batBtn.lowBattery
    ? Theme.fgError
    : (batBtn.charging ? Theme.fgSuccess : Theme.fgPrimary)
  readonly property color textOverTrack: batBtn.lowBattery ? Theme.error : batBtn.fgColor

  anchors.verticalCenter: parent ? parent.verticalCenter : undefined
  implicitWidth: hasBat ? (batGlyph.width + 10) : 24
  implicitHeight: Style.barHeight
  radius: Style.radiusFull
  color: "transparent"

  Rectangle {
    anchors.centerIn: parent
    width: parent.width
    height: Math.min(24, Style.barHeight - 4)
    radius: height / 2
    color: batBtn.active
      ? Theme.applyAlpha(batBtn.fgColor, 0.16)
      : (batBtn.hovered ? Theme.applyAlpha(batBtn.fgColor, 0.12) : "transparent")

    Behavior on color {
      ColorAnimation { duration: Style.hoverTransitionMs; easing.type: Easing.OutCubic }
    }
  }

  MaterialSymbol {
    visible: !batBtn.hasBat
    anchors.centerIn: parent
    text: "power"
    iconSize: Style.barIconSize
    weight: Font.Normal
    fill: 1
    color: batBtn.fgColor
  }

  Row {
    id: batGlyph
    visible: batBtn.hasBat
    anchors.centerIn: parent
    spacing: 2
    scale: batArea.pressed ? 0.92 : 1.0

    Behavior on scale {
      enabled: !Style.reduceMotion
      NumberAnimation { duration: Style.motionFast; easing.type: Easing.OutCubic }
    }

    Rectangle {
      id: batBody
      width: batBtn.charging ? 34 : 30
      height: 15
      radius: 5
      color: batBtn.trackColor
      border.width: 1.2
      border.color: batBtn.borderColor
      anchors.verticalCenter: parent.verticalCenter
      clip: true

      Behavior on width {
        enabled: !Style.reduceMotion
        NumberAnimation { duration: Style.motionFast; easing.type: Easing.OutCubic }
      }
      Behavior on border.color {
        enabled: Theme.animateColors
        ColorAnimation { duration: Style.colorTransitionMs; easing.type: Easing.InOutCubic }
      }

      // Base label over unfilled track
      Row {
        anchors.centerIn: parent
        spacing: 0.5

        MaterialSymbol {
          visible: batBtn.charging
          anchors.verticalCenter: parent.verticalCenter
          text: "bolt"
          iconSize: 10
          fill: 1
          color: batBtn.textOverTrack
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: String(batBtn.pct)
          textFormat: Text.PlainText
          color: batBtn.textOverTrack
          font.family: Style.fontFamily
          font.pixelSize: 10
          font.weight: Font.Bold
          font.features: Style.tabularNums
        }
      }

      // Smooth animated duo-tone charge fill + clipped contrast text
      Item {
        id: fillClip
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Math.max(0, Math.round(batBody.width * (batBtn.pct / 100)))
        clip: true

        Behavior on width {
          enabled: !Style.reduceMotion
          NumberAnimation { duration: Style.motionSlow; easing.type: Easing.OutCubic }
        }

        Rectangle {
          id: fillRect
          width: batBody.width
          height: batBody.height
          radius: batBody.radius
          color: batBtn.fillColor

          Behavior on color {
            enabled: Theme.animateColors
            ColorAnimation { duration: Style.colorTransitionMs; easing.type: Easing.InOutCubic }
          }

          SequentialAnimation {
            running: (batBtn.charging || batBtn.lowBattery) && !Style.reduceMotion
            loops: Animation.Infinite
            NumberAnimation { target: fillRect; property: "opacity"; from: 0.96; to: 0.68; duration: 950; easing.type: Easing.InOutSine }
            NumberAnimation { target: fillRect; property: "opacity"; from: 0.68; to: 0.96; duration: 950; easing.type: Easing.InOutSine }
          }
        }

        Row {
          x: (batBody.width - width) / 2
          y: (batBody.height - height) / 2
          spacing: 0.5

          MaterialSymbol {
            visible: batBtn.charging
            anchors.verticalCenter: parent.verticalCenter
            text: "bolt"
            iconSize: 10
            fill: 1
            color: batBtn.textOverFill
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            text: String(batBtn.pct)
            textFormat: Text.PlainText
            color: batBtn.textOverFill
            font.family: Style.fontFamily
            font.pixelSize: 10
            font.weight: Font.Bold
            font.features: Style.tabularNums
          }
        }
      }
    }

    // Rounded battery terminal nub
    Rectangle {
      width: 2
      height: 6
      radius: 1
      color: batBtn.borderColor
      anchors.verticalCenter: parent.verticalCenter
    }
  }

  MouseArea {
    id: batArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: function(mouse) {
      TooltipService.hideAll()
      batBtn.clicked(mouse.button)
    }
  }

  TooltipTrigger {
    enabledTooltip: batBtn.tooltipTitle !== "" || (Array.isArray(batBtn.tooltipRows) && batBtn.tooltipRows.length > 0)
    targetScreen: batBtn.tooltipScreen
    tooltipTitle: batBtn.tooltipTitle
    tooltipRows: batBtn.tooltipRows
  }
}
