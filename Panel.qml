import QtQuick
import Quickshell
import qs.Commons
import qs.Ui
import "Model.js" as Model

Panel {
  id: root
  moduleName: "io.github.djrcx.layout-switcher"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  property var service: null
  property int selectedTab: 0

  readonly property var barIdentity: hostWidget || root
  readonly property color contentForeground: bar ? bar.barForeground : Color.foreground
  readonly property string contentFontFamily: bar ? bar.fontFamily : Style.font.family
  readonly property color dim: Qt.darker(contentForeground, 1.55)
  readonly property var layout: Model.layouts()[selectedTab] || null

  function open() {
    if (service) service.refreshActiveWorkspace()
    root.controller.show()
  }

  function close() {
    root.controller.hide()
  }

  function toggle() {
    opened ? close() : open()
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(420))
    contentHeight: panel.fittedContentHeight(content.implicitHeight, Style.space(640))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()

      Flickable {
        id: scroller
        anchors.fill: parent
        contentWidth: width
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
          id: content
          width: scroller.width
          spacing: Style.space(10)

          Text {
            width: parent.width
            text: "LAYOUT SWITCHER"
            color: root.contentForeground
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.title
            font.bold: true
          }

          Text {
            width: parent.width
            text: root.service && root.service.activeWorkspaceId
              ? "Workspace " + root.service.activeWorkspaceId + " · currently " + (root.service.activeLayout || "dwindle")
              : "Pick a tiling layout for the active workspace"
            color: root.dim
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.caption
          }

          Row {
            id: tabsRow
            width: parent.width
            spacing: Style.space(6)

            Repeater {
              model: Model.layouts()

              delegate: BorderSurface {
                id: tab
                required property var modelData
                required property int index

                readonly property bool isCurrent: root.service ? root.service.activeLayout === modelData.id : false
                readonly property bool isSelected: root.selectedTab === index
                readonly property bool hot: tabMouse.containsMouse
                readonly property var _borderSpec: Border.controlSpec(
                  isSelected ? "focus" : (hot ? "hover-cursor" : "normal"),
                  root.contentForeground, Color.accent)

                width: (tabsRow.width - 2 * tabsRow.spacing) / 3
                height: Style.space(44)
                radius: Style.cornerRadius
                color: Style.controlFill(isSelected, hot, root.contentForeground, Color.accent)
                borderSpec: _borderSpec

                Column {
                  anchors.centerIn: parent
                  spacing: Style.space(2)

                  Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tab.modelData.icon
                    color: root.contentForeground
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.subtitle
                  }

                  Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tab.modelData.name
                    color: root.contentForeground
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.caption
                    font.bold: tab.isCurrent || tab.isSelected
                  }
                }

                MouseArea {
                  id: tabMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.selectedTab = tab.index
                }
              }
            }
          }

          BorderSurface {
            id: applyButton
            width: parent.width
            height: Style.space(38)
            radius: Style.cornerRadius
            readonly property bool isCurrent: root.service && root.layout
              ? root.service.activeLayout === root.layout.id : false
            readonly property bool hot: applyMouse.containsMouse
            readonly property var _borderSpec: Border.controlSpec(
              hot ? "hover-cursor" : "normal", root.contentForeground, Color.accent)
            color: Style.controlFill(false, hot, root.contentForeground, Color.accent)
            borderSpec: _borderSpec
            opacity: isCurrent ? 0.55 : 1

            Text {
              anchors.centerIn: parent
              text: applyButton.isCurrent
                ? "Active workspace already uses " + (root.layout ? root.layout.name : "")
                : "Apply " + (root.layout ? root.layout.name : "") + " to workspace " + (root.service ? root.service.activeWorkspaceId : "")
              color: root.contentForeground
              font.family: root.contentFontFamily
              font.pixelSize: Style.font.body
              font.bold: true
            }

            MouseArea {
              id: applyMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              enabled: !applyButton.isCurrent
              onClicked: if (root.service && root.layout) root.service.setWorkspaceLayout(root.layout.id)
            }
          }

          Text {
            width: parent.width
            text: "Tabs browse each layout's options; the button above applies a layout to the active workspace."
            color: root.dim
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          PanelSeparator {
            width: parent.width
            foreground: root.contentForeground
          }

          PanelSectionHeader {
            width: parent.width
            text: root.layout ? root.layout.name + " options" : ""
            foreground: root.contentForeground
            fontFamily: root.contentFontFamily
          }

          Repeater {
            model: root.layout ? root.layout.options : []

            delegate: Column {
              id: optRow
              required property var modelData
              readonly property var opt: modelData
              readonly property var svc: root.service
              readonly property string layoutId: root.layout ? root.layout.id : ""
              width: parent.width
              spacing: Style.space(4)

              // bool
              Toggle {
                visible: optRow.opt.type === "bool"
                width: parent.width
                label: optRow.opt.label
                description: optRow.opt.description
                checked: optRow.svc ? optRow.svc.optionValue(optRow.layoutId, optRow.opt) === true : false
                foreground: root.contentForeground
                accent: Color.accent
                fontFamily: root.contentFontFamily
                onClicked: optRow.svc.setOption(optRow.layoutId, optRow.opt, !checked)
              }

              // enum
              Row {
                visible: optRow.opt.type === "enum"
                width: parent.width
                spacing: Style.space(8)

                Column {
                  width: parent.width - enumDropdown.width - parent.spacing
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.space(2)

                  Text {
                    width: parent.width
                    text: optRow.opt.label
                    color: root.contentForeground
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.subtitle
                    font.bold: true
                    elide: Text.ElideRight
                  }

                  Text {
                    width: parent.width
                    text: optRow.opt.description
                    color: root.dim
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.caption
                    wrapMode: Text.WordWrap
                  }
                }

                Dropdown {
                  id: enumDropdown
                  anchors.verticalCenter: parent.verticalCenter
                  showLabel: false
                  width: Style.space(150)
                  value: String(optRow.svc ? optRow.svc.optionValue(optRow.layoutId, optRow.opt) : "")
                  options: optRow.opt.choices
                  foreground: root.contentForeground
                  accent: Color.accent
                  fontFamily: root.contentFontFamily
                  onChanged: function(value) {
                    optRow.svc.setOption(optRow.layoutId, optRow.opt,
                      optRow.opt.numerical ? Number(value) : value)
                  }
                }
              }

              // float / int
              Column {
                visible: optRow.opt.type === "float" || optRow.opt.type === "int"
                width: parent.width
                spacing: Style.space(4)
                readonly property bool isInt: optRow.opt.type === "int"
                readonly property bool atDefault: optRow.svc
                  ? Number(optRow.svc.optionValue(optRow.layoutId, optRow.opt)) === Number(optRow.opt.default)
                  : true

                Row {
                  width: parent.width
                  spacing: Style.space(8)

                  Text {
                    width: parent.width - numberValue.width - numberReset.width - 2 * parent.spacing
                    text: optRow.opt.label
                    color: root.contentForeground
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.subtitle
                    font.bold: true
                    elide: Text.ElideRight
                  }

                  Text {
                    id: numberValue
                    text: {
                      var v = Number(optRow.svc ? optRow.svc.optionValue(optRow.layoutId, optRow.opt) : 0)
                      return parent.parent.isInt ? String(Math.round(v)) : v.toFixed(2)
                    }
                    color: Color.accent
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.body
                    font.bold: true
                  }

                  Text {
                    id: numberReset
                    text: "↺"
                    color: parent.parent.atDefault ? Qt.darker(root.contentForeground, 2.2) : Color.accent
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.body
                    font.bold: true

                    MouseArea {
                      anchors.fill: parent
                      anchors.margins: -6
                      hoverEnabled: true
                      cursorShape: Qt.PointingHandCursor
                      onClicked: optRow.svc.setOption(optRow.layoutId, optRow.opt, optRow.opt.default)
                    }
                  }
                }

                Text {
                  width: parent.width
                  text: optRow.opt.description
                  color: root.dim
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.caption
                  wrapMode: Text.WordWrap
                }

                PanelSlider {
                  width: parent.width
                  bar: root.bar
                  value: Number(optRow.svc ? optRow.svc.optionValue(optRow.layoutId, optRow.opt) : 0)
                  minimum: optRow.opt.min !== undefined ? optRow.opt.min : 0
                  maximum: optRow.opt.max !== undefined ? optRow.opt.max : 1
                  step: optRow.opt.step !== undefined ? optRow.opt.step : 0.05
                  integer: parent.isInt
                  onReleased: function(value) {
                    optRow.svc.setOption(optRow.layoutId, optRow.opt,
                      parent.isInt ? Math.round(value) : Math.round(value * 1000) / 1000)
                  }
                }
              }

              // string
              Column {
                visible: optRow.opt.type === "string"
                width: parent.width
                spacing: Style.space(4)

                Text {
                  width: parent.width
                  text: optRow.opt.label
                  color: root.contentForeground
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.subtitle
                  font.bold: true
                  elide: Text.ElideRight
                }

                Text {
                  width: parent.width
                  text: optRow.opt.description
                  color: root.dim
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.caption
                  wrapMode: Text.WordWrap
                }

                TextField {
                  width: parent.width
                  text: String(optRow.svc ? optRow.svc.optionValue(optRow.layoutId, optRow.opt) : "")
                  foreground: root.contentForeground
                  accent: Color.accent
                  onEditingFinished: {
                    if (optRow.svc && text !== String(optRow.svc.optionValue(optRow.layoutId, optRow.opt)))
                      optRow.svc.setOption(optRow.layoutId, optRow.opt, text)
                  }
                }
              }
            }
          }

          PanelSeparator {
            width: parent.width
            foreground: root.contentForeground
          }

          Text {
            width: parent.width
            text: "Changes apply to Hyprland instantly and persist across reloads (~/.local/state/omarchy/toggles/hypr/layout-switcher.lua)."
            color: root.dim
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }
        }
      }
    }
  }
}
