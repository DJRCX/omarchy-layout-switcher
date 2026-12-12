import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import "Model.js" as Model

Item {
  id: root

  property var settings: ({})
  property var options: Model.defaults()
  property var liveValues: ({})
  property int activeWorkspaceId: 0
  property string activeLayout: ""
  property string lastError: ""
  property bool writing: false
  property var evalQueue: []
  property var pendingMkdirCb: null
  property var pendingEvalCommand: null
  property bool hyprlandGuiCleanupDone: false
  // One-shot regeneration of a toggles file that still holds options Hyprland
  // has deprecated. Waits for both files so saved values are never replaced
  // by defaults.
  property bool configReady: false
  property bool togglesReady: false
  property bool deprecatedChecked: false

  readonly property string home: Quickshell.env("HOME")
  readonly property string stateHome: {
    var value = Quickshell.env("XDG_STATE_HOME")
    return value && String(value).length ? String(value) : (home + "/.local/state")
  }
  readonly property string configPath: home + "/.config/omarchy/layout-switcher.json"
  readonly property string togglesDir: stateHome + "/omarchy/toggles/hypr"
  readonly property string togglesPath: togglesDir + "/layout-switcher.lua"
  readonly property string layoutsDir: stateHome + "/omarchy/workspace-layouts"
  readonly property string hyprlandGuiPath: home + "/.config/hypr/hyprland-gui.lua"

  // Effective value shown in the panel: Hyprland's live value when we could
  // read it, otherwise what the user saved, otherwise the wiki default.
  function optionValue(layoutId, opt) {
    var live = root.liveValues[layoutId + ":" + opt.key]
    if (live !== undefined && live !== null && live !== "") return live
    var section = root.options[layoutId]
    var saved = section ? section[opt.key] : undefined
    return saved !== undefined ? saved : opt.default
  }

  function setOption(layoutId, opt, value) {
    var next = JSON.parse(JSON.stringify(root.options))
    if (!next[layoutId]) next[layoutId] = {}
    next[layoutId][opt.key] = value
    root.options = next

    var live = JSON.parse(JSON.stringify(root.liveValues))
    live[layoutId + ":" + opt.key] = value
    root.liveValues = live

    root.writing = true
    configFile.setText(Model.stringifyConfig(next))

    pendingEvalCommand = Model.optionEvalCommand(layoutId, opt, value)
    writeToggles()
  }

  function setWorkspaceLayout(layoutId) {
    if (!root.activeWorkspaceId) return
    var ws = String(root.activeWorkspaceId)
    root.activeLayout = layoutId
    ensureDirs(function() {
      workspaceLayoutFile.path = root.layoutsDir + "/" + ws + ".lua"
      workspaceLayoutFile.setText(Model.workspaceRuleLua(ws, layoutId) + "\n")
    })
    enqueueEval(Model.workspaceRuleCommand(ws, layoutId))
    notify("Workspace " + ws + " layout set to " + layoutId)
  }

  function migrateDeprecatedToggles() {
    if (root.deprecatedChecked || !root.configReady || !root.togglesReady) return
    root.deprecatedChecked = true
    if (Model.hasDeprecatedKeys(togglesFile.text())) root.writeToggles()
  }

  function writeToggles() {
    ensureDirs(function() {
      togglesFile.setText(Model.togglesLua(root.options))
    })
  }

  // Explicit opt-in: atomically clean layout sections from hyprland-gui.lua
  // Preserves ALL unrelated bytes. Fails closed on unexpected file shape.
  function cleanupHyprlandGui() {
    hyprlandGuiCleanupFile.reload()
  }

  function ensureDirs(cb) {
    root.pendingMkdirCb = cb
    if (!mkdirProcess.running) mkdirProcess.running = true
  }

  function enqueueEval(argv) {
    root.evalQueue.push(argv)
    pumpEval()
  }

  function pumpEval() {
    if (evalProcess.running || !root.evalQueue.length) return
    evalProcess.command = root.evalQueue.shift()
    evalProcess.running = true
  }

  function notify(message) {
    notifyProcess.command = ["sh", "-c",
      'omarchy-notification-send "$1" >/dev/null 2>&1 || notify-send "Layout Switcher" "$1" >/dev/null 2>&1 || true',
      "sh", message]
    notifyProcess.running = true
  }

  function refreshActiveWorkspace() {
    if (!activeWorkspaceProcess.running) activeWorkspaceProcess.running = true
  }

  function applyActiveWorkspace(out) {
    try {
      var data = JSON.parse(String(out || ""))
      if (data && typeof data.id !== "undefined") {
        root.activeWorkspaceId = data.id
        if (data.tiledLayout) root.activeLayout = String(data.tiledLayout)
      }
    } catch (e) {}
  }

  function applyLiveRead(out) {
    var live = {}
    var lines = String(out || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i]
      var sep = line.indexOf("=")
      if (sep <= 0) continue
      var key = line.substring(0, sep)
      var value = Model.coerce(key.substring(0, key.indexOf(":")), key.substring(key.indexOf(":") + 1), line.substring(sep + 1))
      if (value !== null) live[key] = value
    }
    if (Object.keys(live).length) root.liveValues = live
  }

  FileView {
    id: configFile
    path: root.configPath
    watchChanges: true
    atomicWrites: true
    printErrors: false
    onLoaded: {
      if (!root.writing) root.options = Model.parseConfig(text())
      root.configReady = true
      root.migrateDeprecatedToggles()
    }
    onLoadFailed: root.options = Model.parseConfig("")
    onFileChanged: reload()
    onSaved: root.writing = false
  }

  FileView {
    id: togglesFile
    path: root.togglesPath
    watchChanges: false
    atomicWrites: true
    printErrors: false
    onLoaded: {
      if (root.pendingEvalCommand) {
        root.enqueueEval(root.pendingEvalCommand)
        root.pendingEvalCommand = null
      }
      root.togglesReady = true
      root.migrateDeprecatedToggles()
    }
  }

  // Atomic, bounded cleanup of hyprland-gui.lua — ONLY runs on explicit user action
  // Reads file, strips ONLY layout sections (dwindle/master/scrolling) from the
  // MAIN hl.config({...}) block, preserves EVERYTHING else. Fails closed if the
  // file doesn't have the expected structure.
  FileView {
    id: hyprlandGuiCleanupFile
    path: root.hyprlandGuiPath
    watchChanges: false
    atomicWrites: true
    printErrors: false
    onLoaded: {
      var cleaned = Model.cleanupHyprlandGui(text())
      if (cleaned !== null && cleaned !== text()) {
        hyprlandGuiCleanupFile.setText(cleaned)
        root.hyprlandGuiCleanupDone = true
        notify("Hyprland GUI config cleaned — layout settings now managed by plugin")
      } else if (cleaned === null) {
        notify("Could not clean hyprland-gui.lua: unexpected structure")
      } else {
        notify("hyprland-gui.lua already clean")
      }
    }
    onSaveFailed: {
      notify("Failed to write hyprland-gui.lua cleanup")
    }
  }

  FileView {
    id: workspaceLayoutFile
    path: root.layoutsDir + "/placeholder.lua"
    watchChanges: false
    atomicWrites: true
    printErrors: false
  }

  Process {
    id: mkdirProcess
    command: ["mkdir", "-p", root.togglesDir, root.layoutsDir]
    onExited: {
      if (root.pendingMkdirCb) {
        var cb = root.pendingMkdirCb
        root.pendingMkdirCb = null
        cb()
      }
    }
  }

  Process {
    id: evalProcess
    onExited: root.pumpEval()
  }

  Process {
    id: notifyProcess
  }

  Process {
    id: activeWorkspaceProcess
    command: ["hyprctl", "activeworkspace", "-j"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyActiveWorkspace(text)
    }
  }

  Process {
    id: liveReadProcess
    running: true
    command: ["sh", "-c", Model.liveReadScript()]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyLiveRead(text)
    }
  }

  Connections {
    target: Hyprland
    function onFocusedWorkspaceChanged() { root.refreshActiveWorkspace() }
    function onRawEvent(event) {
      var name = String(event && event.name ? event.name : "")
      if (name.indexOf("workspace") !== -1) root.refreshActiveWorkspace()
    }
  }

  Timer {
    interval: 3000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: root.refreshActiveWorkspace()
  }

  Component.onCompleted: {
    root.refreshActiveWorkspace()
    if (!mkdirProcess.running) mkdirProcess.running = true
  }
}