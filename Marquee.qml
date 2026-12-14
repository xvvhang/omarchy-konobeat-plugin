import QtQuick

// Two copies keep long metadata readable without a blank traversal interval.
Item {
  id: root
  property string text: ""
  property color color: "white"
  property alias font: first.font
  property bool active: true
  property real speed: 28
  property real gap: 28
  readonly property bool overflowing: first.implicitWidth > width + 0.5
  readonly property bool scrolling: motion.running
  readonly property real textWidth: first.implicitWidth
  property real offset: 0
  implicitHeight: first.implicitHeight
  implicitWidth: first.implicitWidth
  clip: true

  function reset() {
    motion.stop()
    offset = 0
    if (active && overflowing) motion.start()
  }
  onTextChanged: Qt.callLater(reset)
  onWidthChanged: Qt.callLater(reset)
  onActiveChanged: Qt.callLater(reset)
  onTextWidthChanged: Qt.callLater(reset)
  Component.onCompleted: Qt.callLater(reset)

  // Step at about 30 FPS, like the visualizer. An animation would redraw the
  // whole bar at the display's full refresh rate.
  Timer {
    id: motion
    property double lastTick: 0
    property double pauseUntil: 0
    interval: 33
    repeat: true
    onRunningChanged: if (running) {
      lastTick = Date.now()
      pauseUntil = lastTick + 1000
    }
    onTriggered: {
      var now = Date.now()
      var elapsed = Math.min(100, now - lastTick)
      lastTick = now
      if (now < pauseUntil) return
      var next = root.offset - root.speed * elapsed / 1000
      if (next <= -(first.implicitWidth + root.gap)) {
        next = 0
        pauseUntil = now + 1000
      }
      root.offset = next
    }
  }

  Text {
    id: first
    textFormat: Text.PlainText
    text: root.text
    color: root.color
    x: root.offset
    anchors.verticalCenter: parent.verticalCenter
  }
  Text {
    visible: root.overflowing
    textFormat: Text.PlainText
    text: root.text
    font: first.font
    color: root.color
    x: root.offset + first.implicitWidth + root.gap
    anchors.verticalCenter: parent.verticalCenter
  }
}
