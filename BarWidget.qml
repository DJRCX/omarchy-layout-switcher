import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Ui
import "Model.js" as Model

BarWidget {
  id: root
  moduleName: "io.github.djrcx.layout-switcher"

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false
  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)
  readonly property bool showLabel: root.setting("showLabel", true)
  // Hide the bar host's centered mark — this widget is a single chip.
  readonly property real openPanelIndicatorWidth: 0.01
  readonly property real openPanelIndicatorHeight: 0.01

  readonly property var activeLayoutInfo: Model.layoutById(service.activeLayout) || Model.layoutById("dwindle")

  function open() {
    if (panelLoader.item) panelLoader.item.open()
  }

  function close() {
    if (panelLoader.item) panelLoader.item.close()
  }

  function toggle() {
    if (panelLoader.item) panelLoader.item.toggle()
  }

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = chipButton
    if ("hostWidget" in target) target.hostWidget = root
    if ("service" in target) target.service = service
  }

  implicitWidth: chipRow.implicitWidth + trailingGap
  implicitHeight: chipRow.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Service {
    id: service
    settings: root.settings
  }

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  IpcHandler {
    target: "io.github.djrcx.layout-switcher"

    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
  }

  GridLayout {
    id: chipRow
    anchors.fill: parent
    columns: 1
    columnSpacing: 0
    rowSpacing: 0

    Item {
      implicitWidth: chipButton.implicitWidth
      implicitHeight: chipButton.implicitHeight
      Layout.fillWidth: root.vertical
      Layout.fillHeight: root.vertical

      WidgetButton {
        id: chipButton
        anchors.fill: parent
        bar: root.bar
        text: root.activeLayoutInfo
          ? root.activeLayoutInfo.icon + (root.showLabel ? " " + root.activeLayoutInfo.name : "")
          : "▦"
        tooltipText: "Tiling layout — click to switch (dwindle / master / scrolling)"
        horizontalMargin: 8
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : -1
        fixedHeight: root.barSize
        onPressed: function() { root.toggle() }
      }
    }
  }
}
