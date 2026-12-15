import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "art.cpu"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // Share of CPU time spent busy since the previous sample, 0 to 100.
  property int usage: 0
  property real lastBusy: -1
  property real lastTotal: -1
  readonly property int alertAbove: 85

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // The first line of /proc/stat: "cpu user nice system idle iowait irq softirq steal ..."
  function sample(line) {
    var parts = line.trim().split(/\s+/)
    if (parts.length < 5 || parts[0] !== "cpu") return

    var total = 0
    for (var i = 1; i < parts.length && i <= 8; i++) total += Number(parts[i])
    var idle = Number(parts[4]) + Number(parts[5] || 0)
    var busy = total - idle

    if (lastTotal >= 0 && total > lastTotal) {
      var share = (busy - lastBusy) / (total - lastTotal)
      root.usage = Math.max(0, Math.min(100, Math.round(share * 100)))
    }
    lastBusy = busy
    lastTotal = total
  }

  Process {
    id: statProc
    command: ["head", "-n", "1", "/proc/stat"]
    stdout: StdioCollector {
      onStreamFinished: root.sample(text)
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!statProc.running) statProc.running = true
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰻠 " + root.usage + "%"
    active: root.usage >= root.alertAbove
    tooltipText: strings.t("tooltip")
    onPressed: function(mouseButton) {
      root.bar.run("omarchy-launch-or-focus-tui btop")
    }
  }
}
