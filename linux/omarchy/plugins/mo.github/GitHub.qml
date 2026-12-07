import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Port of config/sketchybar/items/github.lua: open PRs involving me, via the
// gh CLI, every five minutes. Click opens github.com/pulls. Hidden until gh
// answers (not installed, signed out or offline).
BarWidget {
  id: root
  moduleName: "mo.github"

  property int count: -1

  function refresh() {
    if (!proc.running) proc.running = true
  }

  visible: count >= 0
  implicitWidth: visible ? button.implicitWidth : 0
  implicitHeight: button.implicitHeight

  Process {
    id: proc
    command: ["gh", "search", "prs", "--state=open", "--involves=@me", "--limit", "100", "--json", "id", "--jq", "length"]
    stdout: StdioCollector {
      onStreamFinished: {
        var n = parseInt(String(this.text).trim(), 10)
        root.count = isNaN(n) ? -1 : n
      }
    }
    onExited: function(exitCode) {
      if (exitCode !== 0) root.count = -1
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
    // nf-md-source_pull, as on the Mac.
    text: "󰊢 " + Math.max(root.count, 0)
    tooltipText: "Open pull requests involving you"
    onPressed: function() {
      if (root.bar) root.bar.run("xdg-open https://github.com/pulls")
      root.refresh()
    }
  }
}
