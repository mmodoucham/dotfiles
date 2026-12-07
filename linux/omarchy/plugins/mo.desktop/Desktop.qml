import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// Desktop widgets on the main monitor (DELL S2721HS), top right, on the
// layer between the wallpaper and windows: visible on empty workspaces,
// covered by windows, never takes clicks or focus.
//
//   clock + date      local time
//   world clocks      the cities of the bar's world clock (omarchy.elsewhen)
//   agenda            today and tomorrow, from ~/.config/mo/calendars
//   system            CPU, memory, disk, battery, network
//
// Data comes from linux/bin/desk-info and linux/bin/next-event (JSON).
Item {
  id: root

  // Injected by omarchy-shell.
  property var shell: null

  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/"
  readonly property string mainMonitor: "S2721HS"
  readonly property real cardWidth: Style.space(340)
  readonly property real pad: Style.space(16)

  property date now: new Date()
  property var world: []
  property var agenda: []
  property var stats: null

  readonly property var mainScreen: {
    var screens = Quickshell.screens
    for (var i = 0; i < screens.length; i++) {
      var s = screens[i]
      if ((String(s.model || "") + " " + String(s.name || "")).indexOf(root.mainMonitor) !== -1) return s
    }
    return screens.length > 0 ? screens[0] : null
  }

  // Cities from the bar's world clock, so there's one list to edit.
  readonly property var cities: {
    var cfg = shell && shell.shellConfig ? shell.shellConfig : null
    var layout = cfg && cfg.bar && cfg.bar.layout ? cfg.bar.layout : {}
    for (var section in layout) {
      var widgets = layout[section]
      if (!Array.isArray(widgets)) continue
      for (var i = 0; i < widgets.length; i++) {
        var w = widgets[i]
        if (w && w.id === "omarchy.elsewhen" && Array.isArray(w.cities)) return w.cities
      }
    }
    return []
  }

  readonly property var locale: Qt.locale(Commons.I18n.formatLocale)

  function parse(text, fallback) {
    try { return JSON.parse(String(text)) } catch (e) { return fallback }
  }

  function gb(bytes) {
    return (bytes / 1073741824).toFixed(bytes >= 107374182400 ? 0 : 1)
  }

  function rate(bytesPerSecond) {
    if (bytesPerSecond >= 1048576) return (bytesPerSecond / 1048576).toFixed(1) + " MB/s"
    return Math.round(bytesPerSecond / 1024) + " KB/s"
  }

  function percent(used, total) {
    return total > 0 ? Math.round(100 * used / total) : 0
  }

  function cityArgs() {
    var args = [root.bin + "desk-info", "world"]
    for (var i = 0; i < root.cities.length; i++) {
      var c = root.cities[i]
      if (c && c.zone) args.push(String(c.name || c.zone) + "=" + String(c.zone))
    }
    return args
  }

  function refreshWorld() {
    worldProc.command = cityArgs()
    if (!worldProc.running) worldProc.running = true
  }

  onCitiesChanged: refreshWorld()

  // Minute tick, aligned to the wall clock (epoch-based, safe across DST).
  Timer {
    id: minuteTick
    function arm() {
      interval = 60000 - (Date.now() % 60000) + 50
      restart()
    }
    onTriggered: {
      root.now = new Date()
      root.refreshWorld()
      arm()
    }
    Component.onCompleted: arm()
  }

  Process {
    id: worldProc
    stdout: StdioCollector { onStreamFinished: root.world = root.parse(this.text, []) }
  }

  Process {
    id: statsProc
    command: [root.bin + "desk-info", "stats"]
    stdout: StdioCollector { onStreamFinished: root.stats = root.parse(this.text, null) }
  }

  Process {
    id: agendaProc
    command: [root.bin + "next-event", "--agenda"]
    stdout: StdioCollector { onStreamFinished: root.agenda = root.parse(this.text, []) }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!statsProc.running) statsProc.running = true
  }

  Timer {
    interval: 300000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!agendaProc.running) agendaProc.running = true
  }

  Component.onCompleted: refreshWorld()

  // Everything shown is plain text: event titles come from the network.
  component Label: Text {
    textFormat: Text.PlainText
    color: Commons.Color.foreground
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    elide: Text.ElideRight
  }

  component Heading: Label {
    color: Commons.Color.accent
    font.pixelSize: Style.font.caption
    font.bold: true
    font.letterSpacing: 1.5
  }

  component Card: Rectangle {
    default property alias content: column.data
    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 2 * root.pad
    color: Qt.rgba(Commons.Color.background.r, Commons.Color.background.g, Commons.Color.background.b, 0.72)
    border.width: 1
    border.color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.12)

    ColumnLayout {
      id: column
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.pad }
      spacing: Style.space(6)
    }
  }

  component Meter: ColumnLayout {
    property string label: ""
    property string value: ""
    property real fraction: 0
    Layout.fillWidth: true
    spacing: Style.space(3)

    RowLayout {
      Layout.fillWidth: true
      Label { text: label; color: Commons.Color.muted }
      Item { Layout.fillWidth: true }
      Label { text: value }
    }
    Rectangle {
      Layout.fillWidth: true
      implicitHeight: Style.space(3)
      color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.12)
      Rectangle {
        width: parent.width * Math.max(0, Math.min(1, fraction))
        height: parent.height
        color: fraction > 0.85 ? Commons.Color.urgent : Commons.Color.accent
      }
    }
  }

  PanelWindow {
    id: window
    screen: root.mainScreen
    visible: root.mainScreen !== null
    color: "transparent"

    WlrLayershell.namespace: "mo-desktop-widgets"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    // Visual only: clicks go through to the desktop.
    mask: Region {}

    anchors { top: true; right: true }
    margins { top: Style.space(48); right: Style.space(28) }
    implicitWidth: root.cardWidth
    implicitHeight: stack.implicitHeight

    ColumnLayout {
      id: stack
      width: root.cardWidth
      spacing: Style.space(12)

      // Clock + date
      Card {
        Label {
          text: root.now.toLocaleTimeString(root.locale, "HH:mm")
          font.pixelSize: Style.space(64)
          font.weight: Font.Light
        }
        Label {
          text: root.now.toLocaleDateString(root.locale, "dddd d MMMM yyyy")
          color: Commons.Color.muted
          font.pixelSize: Style.font.heading
        }
      }

      // World clocks
      Card {
        visible: root.world.length > 0
        Heading { text: "WORLD" }
        Repeater {
          model: root.world
          RowLayout {
            required property var modelData
            Layout.fillWidth: true
            Label { text: modelData.name; Layout.fillWidth: true }
            Label { text: "UTC" + modelData.offset; color: Commons.Color.muted; font.pixelSize: Style.font.caption }
            Label { text: modelData.day; color: Commons.Color.muted; font.pixelSize: Style.font.caption; visible: text !== "" }
            Label { text: modelData.time; font.pixelSize: Style.font.title; font.bold: true }
          }
        }
      }

      // Agenda
      Card {
        Heading { text: "AGENDA" }
        Label {
          visible: root.agenda.length === 0
          text: "Nothing scheduled today or tomorrow"
          color: Commons.Color.muted
        }
        Repeater {
          model: root.agenda
          ColumnLayout {
            required property var modelData
            required property int index
            Layout.fillWidth: true
            spacing: Style.space(2)
            Label {
              visible: index === 0 || root.agenda[index - 1].day !== modelData.day
              Layout.topMargin: index === 0 ? 0 : Style.space(6)
              text: modelData.day
              color: Commons.Color.muted
              font.pixelSize: Style.font.caption
            }
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(10)
              Rectangle {
                implicitWidth: Style.space(3)
                implicitHeight: Style.font.title
                color: modelData.now ? Commons.Color.urgent : Commons.Color.accent
              }
              Label {
                text: modelData.time
                color: Commons.Color.muted
                Layout.preferredWidth: Style.space(52)
              }
              Label {
                text: modelData.title
                Layout.fillWidth: true
                font.bold: modelData.now
              }
            }
          }
        }
      }

      // System
      Card {
        visible: root.stats !== null
        Heading { text: "SYSTEM" }
        Meter {
          label: "CPU"
          value: root.stats ? root.stats.cpu + "%  ·  load " + root.stats.load : ""
          fraction: root.stats ? root.stats.cpu / 100 : 0
        }
        Meter {
          label: "Memory"
          value: root.stats ? root.gb(root.stats.memUsed) + " / " + root.gb(root.stats.memTotal) + " GB" : ""
          fraction: root.stats ? root.stats.memUsed / root.stats.memTotal : 0
        }
        Meter {
          label: "Disk"
          value: root.stats ? root.gb(root.stats.diskUsed) + " / " + root.gb(root.stats.diskTotal) + " GB" : ""
          fraction: root.stats ? root.stats.diskUsed / root.stats.diskTotal : 0
        }
        Meter {
          visible: !!(root.stats && root.stats.battery)
          label: "Battery"
          value: root.stats && root.stats.battery ? root.stats.battery.percent + "%  ·  " + root.stats.battery.status : ""
          fraction: root.stats && root.stats.battery ? root.stats.battery.percent / 100 : 0
        }
        RowLayout {
          Layout.fillWidth: true
          Label { text: "Network"; color: Commons.Color.muted }
          Item { Layout.fillWidth: true }
          Label { text: root.stats ? "↓ " + root.rate(root.stats.netDown) + "   ↑ " + root.rate(root.stats.netUp) : "" }
        }
      }
    }
  }
}
