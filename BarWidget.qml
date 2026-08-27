import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "bhagavad-gita"

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  function open() {
    console.log("[bhagavad-gita] BarWidget.open called")
    if (panelLoader.item) panelLoader.item.open()
  }

  function close() {
    console.log("[bhagavad-gita] BarWidget.close called")
    if (panelLoader.item) panelLoader.item.close()
  }

  function togglePanel() {
    console.log("[bhagavad-gita] BarWidget.togglePanel called, current opened=", root.opened)
    if (panelLoader.item) panelLoader.item.toggle()
  }

  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
    console.log("[bhagavad-gita] injectPanel completed, target.bar=", target.bar, "anchor=", target.anchorItem)
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      console.log("[bhagavad-gita] panelLoader loaded successfully")
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  IpcHandler {
    target: "bhagavad-gita"

    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.togglePanel() }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "🕮"
    labelVisible: true
    tooltipText: "Bhagavad Gita Explorer"

    onPressed: function(b) {
      console.log("[bhagavad-gita] WidgetButton pressed, button=", b)
      root.togglePanel()
    }
  }
}
