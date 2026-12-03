import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Port of config/sketchybar/items/next_event.lua: the next event in the
// coming 24 hours, refreshed every five minutes. Events come from the iCal
// URLs in ~/.config/mo/calendars via linux/bin/next-event, which fetches them
// at most every 15 minutes. Hidden when nothing is scheduled. Click opens
// Google Calendar; right-click refreshes.
BarWidget {
  id: root
  moduleName: "mo.calendar"

  property string label: ""

  // Event titles come from the network: keep them plain, short and one line
  // (WidgetButton's text would read markup as rich text).
  function plain(value) {
    return String(value).replace(/[<>&]/g, " ").replace(/\s+/g, " ").trim().slice(0, 40)
  }

  function refresh() {
    if (!proc.running) proc.running = true
  }

  visible: label !== ""
  implicitWidth: visible ? button.implicitWidth : 0
  implicitHeight: button.implicitHeight

  Process {
    id: proc
    command: [Quickshell.env("HOME") + "/.local/bin/next-event"]
    stdout: StdioCollector {
      onStreamFinished: root.label = root.plain(this.text)
    }
    onExited: function(exitCode) {
      if (exitCode !== 0) root.label = ""
    }
  }

  Timer {
    interval: 300000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    // nf-md-calendar_clock, as on the Mac.
    text: "󰃭 " + root.label
    tooltipText: "Next event · click: open calendar · right-click: refresh"
    onPressed: function(button) {
      if (button === Qt.RightButton) {
        root.refresh()
        return
      }
      if (root.bar) root.bar.run("xdg-open https://calendar.google.com/")
    }
  }
}
