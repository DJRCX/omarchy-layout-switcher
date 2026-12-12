.pragma library

// Every layout option Hyprland exposes, mirroring the Hyprland wiki defaults.
// `numerical` enums are ints on the Hyprland side (force_split, focus_fit_method).

var LAYOUTS = [
  {
    id: "dwindle",
    name: "Dwindle",
    icon: "▦",
    options: [
      { key: "preserve_split", type: "bool", default: false, label: "Preserve split", description: "Split direction won't change when the container is resized" },
      { key: "force_split", type: "enum", numerical: true, default: 0, label: "Force split direction", description: "Force a split direction for new windows", choices: [
        { value: "0", label: "Follow mouse" },
        { value: "1", label: "Left / Top" },
        { value: "2", label: "Right / Bottom" }
      ] },
      { key: "smart_split", type: "bool", default: false, label: "Smart split", description: "Split direction is based on cursor position within the window (implies preserve_split)" },
      { key: "default_split_ratio", type: "float", default: 1.0, min: 0.1, max: 1.9, step: 0.05, label: "Default split ratio", description: "The default split ratio on window open; 1 means an even 50/50 split" },
      { key: "split_bias", type: "enum", numerical: true, default: 0, label: "Split bias", description: "Which window receives the split ratio", choices: [
        { value: "0", label: "Directional (top / left)" },
        { value: "1", label: "Current window" }
      ] },
      { key: "split_width_multiplier", type: "float", default: 1.0, min: 0.5, max: 3.0, step: 0.05, label: "Split width multiplier", description: "Specifies the auto-split width multiplier" },
      { key: "permanent_direction_override", type: "bool", default: false, label: "Permanent direction override", description: "If enabled, makes the preselected direction persist" },
      { key: "use_active_for_splits", type: "bool", default: true, label: "Use active for splits", description: "Whether to prefer the active window or the mouse position for splits" },
      { key: "smart_resizing", type: "bool", default: true, label: "Smart resizing", description: "If enabled, the resizing direction is determined by the mouse's position on the window" },
      { key: "precise_mouse_move", type: "bool", default: false, label: "Precise mouse move", description: "Moving a tiled window with the mouse drops it more precisely depending on cursor position" }
    ]
  },
  {
    id: "master",
    name: "Master",
    icon: "▥",
    options: [
      { key: "orientation", type: "enum", default: "left", label: "Orientation", description: "Default placement of the master area", choices: [
        { value: "left", label: "Left" },
        { value: "right", label: "Right" },
        { value: "top", label: "Top" },
        { value: "bottom", label: "Bottom" },
        { value: "center", label: "Center" }
      ] },
      { key: "mfact", type: "float", default: 0.55, min: 0.0, max: 1.0, step: 0.01, label: "Master factor", description: "Size of the master area as a fraction of the screen" },
      { key: "new_status", type: "enum", default: "slave", label: "New window status", description: "'master': new window becomes master; 'slave': new windows are added to the slave stack; 'inherit': inherit from the focused window", choices: [
        { value: "master", label: "Master" },
        { value: "slave", label: "Slave" },
        { value: "inherit", label: "Inherit" }
      ] },
      { key: "new_on_top", type: "bool", default: false, label: "New on top", description: "Whether a newly opened window should be on the top of the stack" },
      { key: "new_on_active", type: "enum", default: "none", label: "New window placement", description: "'before'/'after': place the new window relative to the focused window; 'none': place the new window according to new_on_top", choices: [
        { value: "before", label: "Before focused" },
        { value: "after", label: "After focused" },
        { value: "none", label: "None" }
      ] },
      { key: "slave_count_for_center_master", type: "int", default: 2, min: 0, max: 6, step: 1, label: "Slaves needed for centered master", description: "With orientation=center, center the master only when at least this many slaves are open (0 = always center)" },
      { key: "center_master_fallback", type: "enum", default: "left", label: "Center master fallback", description: "Fallback placement when fewer slaves than the centering threshold are open", choices: [
        { value: "left", label: "Left" },
        { value: "right", label: "Right" },
        { value: "top", label: "Top" },
        { value: "bottom", label: "Bottom" }
      ] },
      { key: "smart_resizing", type: "bool", default: true, label: "Smart resizing", description: "If enabled, the resizing direction is determined by the mouse's position on the window" },
      { key: "allow_small_split", type: "bool", default: false, label: "Allow small split", description: "Enable adding additional master windows in a horizontal split style" },
      { key: "drop_at_cursor", type: "bool", default: true, label: "Drop at cursor", description: "Dragging and dropping windows puts them at the cursor position" },
      { key: "always_keep_position", type: "bool", default: false, label: "Always keep position", description: "Keep the master window in its configured position when there are no slave windows" },
      { key: "focus_master_on_close", type: "bool", default: false, label: "Focus master on close", description: "When enabled, closing a window focuses the master window" }
    ]
  },
  {
    id: "scrolling",
    name: "Scrolling",
    icon: "☰",
    options: [
      { key: "column_width", type: "float", default: 0.5, min: 0.1, max: 1.0, step: 0.01, label: "Default column width", description: "Default width of a column as a fraction of the screen" },
      { key: "explicit_column_widths", type: "string", default: "0.333, 0.5, 0.667, 1.0", label: "Preset column widths", description: "Comma-separated widths cycled by the colresize +conf / -conf dispatchers" },
      { key: "direction", type: "enum", default: "right", label: "Scroll direction", description: "Direction in which new windows appear and the layout scrolls", choices: [
        { value: "right", label: "Right" },
        { value: "left", label: "Left" },
        { value: "down", label: "Down" },
        { value: "up", label: "Up" }
      ] },
      { key: "fullscreen_on_one_column", type: "bool", default: true, label: "Single column fullscreen", description: "When enabled, a single column on a workspace will always span the entire screen" },
      { key: "focus_fit_method", type: "enum", numerical: true, default: 1, label: "Focus fit method", description: "When a column is focused, the method used to bring it into view", choices: [
        { value: "0", label: "Center" },
        { value: "1", label: "Fit" }
      ] },
      { key: "follow_focus", type: "bool", default: true, label: "Follow focus", description: "Move the layout automatically to bring the focused window into view" },
      { key: "follow_min_visible", type: "float", default: 0.4, min: 0.0, max: 1.0, step: 0.05, label: "Minimum visible fraction", description: "When a window is focused, require that at least this fraction of it is visible for focus to follow" },
      { key: "wrap_focus", type: "bool", default: true, label: "Wrap focus", description: "Focus movement wraps around at the beginning and end" },
      { key: "wrap_swapcol", type: "bool", default: true, label: "Wrap swap column", description: "Swapping columns wraps around at the beginning and end" }
    ]
  }
]

function layouts() {
  return LAYOUTS
}

function layoutById(id) {
  for (var i = 0; i < LAYOUTS.length; i++) {
    if (LAYOUTS[i].id === id) return LAYOUTS[i]
  }
  return null
}

function findOption(layoutId, key) {
  var layout = layoutById(layoutId)
  if (!layout) return null
  for (var i = 0; i < layout.options.length; i++) {
    if (layout.options[i].key === key) return layout.options[i]
  }
  return null
}

function defaults() {
  var out = {}
  for (var i = 0; i < LAYOUTS.length; i++) {
    var layout = LAYOUTS[i]
    var section = {}
    for (var j = 0; j < layout.options.length; j++) {
      section[layout.options[j].key] = layout.options[j].default
    }
    out[layout.id] = section
  }
  return out
}

function parseConfig(raw) {
  var merged = defaults()
  var parsed
  try {
    parsed = JSON.parse(String(raw || "{}"))
  } catch (e) {
    return merged
  }
  var saved = parsed && parsed.options ? parsed.options : {}
  for (var i = 0; i < LAYOUTS.length; i++) {
    var layout = LAYOUTS[i]
    var section = saved[layout.id]
    if (!section) continue
    for (var j = 0; j < layout.options.length; j++) {
      var opt = layout.options[j]
      var value = section[opt.key]
      if (value === undefined || value === null) continue
      if (opt.type === "bool") {
        merged[layout.id][opt.key] = (value === true || value === "true")
      } else if (opt.type === "float") {
        var n = Number(value)
        if (!isNaN(n)) merged[layout.id][opt.key] = n
      } else if (opt.type === "int") {
        var ni = Math.round(Number(value))
        if (!isNaN(ni)) merged[layout.id][opt.key] = ni
      } else if (opt.type === "enum") {
        if (opt.numerical) {
          var ne = Number(value)
          if (!isNaN(ne)) merged[layout.id][opt.key] = ne
        } else {
          merged[layout.id][opt.key] = String(value)
        }
      } else {
        merged[layout.id][opt.key] = String(value)
      }
    }
  }
  return merged
}

// Options this plugin used to write that Hyprland has since deprecated. Their
// presence in an existing toggles file means it must be regenerated, otherwise
// Hyprland keeps showing a deprecation notice until the user changes a setting.
// special_scale_factor: deprecated in Hyprland 0.57 in favour of workspace rules.
var DEPRECATED_KEYS = ["special_scale_factor"]

function hasDeprecatedKeys(luaText) {
  var text = String(luaText || "")
  for (var i = 0; i < DEPRECATED_KEYS.length; i++) {
    if (new RegExp("\\b" + DEPRECATED_KEYS[i] + "\\s*=").test(text)) return true
  }
  return false
}

function stringifyConfig(options) {
  return JSON.stringify({ options: options }, null, 2) + "\n"
}

function luaString(value) {
  return '"' + String(value).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"'
}

function luaOptionValue(opt, value) {
  if (opt.type === "bool") return (value === true || value === "true") ? "true" : "false"
  if (opt.type === "float") return String(Number(value))
  if (opt.type === "int") return String(Math.round(Number(value)))
  if (opt.type === "enum") return opt.numerical ? String(Number(value)) : luaString(value)
  return luaString(value)
}

function configLua(layoutId, options) {
  var layout = layoutById(layoutId)
  if (!layout) return ""
  var section = options && options[layoutId] ? options[layoutId] : {}
  var pairs = []
  for (var i = 0; i < layout.options.length; i++) {
    var opt = layout.options[i]
    var value = section[opt.key] !== undefined ? section[opt.key] : opt.default
    pairs.push(opt.key + " = " + luaOptionValue(opt, value))
  }
  return "hl.config({ " + layoutId + " = { " + pairs.join(", ") + " } })"
}

function togglesLua(options) {
  var header = [
    "-- Generated by Layout Switcher (io.github.djrcx.layout-switcher).",
    "-- Applied on every Hyprland config (re)load. Delete this file to revert to defaults.",
    ""
  ].join("\n")
  var body = []
  for (var i = 0; i < LAYOUTS.length; i++) {
    body.push(configLua(LAYOUTS[i].id, options))
  }
  return header + body.join("\n") + "\n"
}

function workspaceRuleLua(workspaceId, layoutId) {
  return 'hl.workspace_rule({ workspace = "' + workspaceId + '", layout = "' + layoutId + '" })'
}

// hyprctl eval speaks Lua on Omarchy Quattro; fall back to hyprctl keyword for
// legacy hyprland.conf setups.
function optionEvalCommand(layoutId, opt, value) {
  var lua = "hl.config({ " + layoutId + " = { " + opt.key + " = " + luaOptionValue(opt, value) + " } })"
  var keywordValue = opt.type === "bool"
    ? ((value === true || value === "true") ? "true" : "false")
    : opt.type === "int" ? String(Math.round(Number(value))) : String(value)
  return ["sh", "-c",
    'hyprctl eval "$1" >/dev/null 2>&1 || hyprctl keyword "$2" "$3" >/dev/null 2>&1',
    "sh", lua, layoutId + ":" + opt.key, keywordValue]
}

function workspaceRuleCommand(workspaceId, layoutId) {
  var lua = workspaceRuleLua(workspaceId, layoutId)
  return ["sh", "-c",
    'hyprctl eval "$1" >/dev/null 2>&1 || hyprctl keyword workspace "$2" >/dev/null 2>&1',
    "sh", lua, workspaceId + ", layout:" + layoutId]
}

// One shell pass over every option so the panel can show Hyprland's live
// values instead of our saved copies. Output is `category:key=value` lines.
function liveReadScript() {
  var opts = []
  for (var i = 0; i < LAYOUTS.length; i++) {
    for (var j = 0; j < LAYOUTS[i].options.length; j++) {
      opts.push(LAYOUTS[i].id + ":" + LAYOUTS[i].options[j].key)
    }
  }
  // Hyprland >= 0.56 (Lua config) returns typed fields in getoption -j:
  // {"option": "...", "bool": true} / {"int": 2} / {"float": 1.0} / {"str": "..."}.
  // Older versions put everything in "str". Handle both.
  return "for opt in " + opts.join(" ") + "; do\n" +
    "  v=$(hyprctl getoption \"$opt\" -j 2>/dev/null | jq -r 'if has(\"bool\") then (.bool|tostring) elif has(\"int\") then (.int|tostring) elif has(\"float\") then (.float|tostring) elif has(\"str\") then .str else empty end' 2>/dev/null)\n" +
    "  [ -n \"$v\" ] && [ \"$v\" != \"null\" ] && echo \"$opt=$v\"\n" +
    "done"
}

// cleanupHyprlandGui removes layout sections (dwindle, master, scrolling) from
// the MAIN hl.config({...}) block in hyprland-gui.lua.
// - Preserves ALL unrelated bytes: comments, env vars, decoration, ecosystem, general, misc, etc.
// - Only strips the three layout sections from the FIRST hl.config({...}) call.
// - Returns null (fails closed) if file lacks expected structure (no hl.config, unbalanced braces).
// - Idempotent: running multiple times produces same output.
var LAYOUT_KEYS = ["dwindle", "master", "scrolling"]

function cleanupHyprlandGui(oldContent) {
  var content = oldContent || ""
  // Find the first hl.config({...}) block
  var configStart = content.indexOf("hl.config({")
  if (configStart === -1) return null

  // Find the matching closing }}) for that hl.config call
  var depth = 0
  var configEnd = -1
  var inString = false
  var stringChar = ""
  var escapeNext = false

  for (var i = configStart; i < content.length; i++) {
    var ch = content[i]
    if (escapeNext) { escapeNext = false; continue }
    if (ch === "\\") { escapeNext = true; continue }
    if (inString) {
      if (ch === stringChar) inString = false
      continue
    }
    if (ch === '"' || ch === "'") { inString = true; stringChar = ch; continue }
    if (ch === "{") depth++
    if (ch === "}") {
      depth--
      if (depth === 0) { configEnd = i; break }
    }
  }
  if (configEnd === -1) return null

  // Extract the config block content (inside the braces)
  var beforeConfig = content.substring(0, configStart)
  var configBlock = content.substring(configStart, configEnd + 1)
  var afterConfig = content.substring(configEnd + 1)

  // Parse the config block to remove layout keys from the table
  // The configBlock is like: hl.config({ decoration = {...}, dwindle = {...}, ... })
  // We need to remove the three layout keys from the top-level table
  var cleanedConfig = removeLayoutKeysFromConfig(configBlock)
  if (cleanedConfig === null) return null

  return beforeConfig + cleanedConfig + afterConfig
}

// Remove dwindle/master/scrolling keys from a hl.config({...}) block string
function removeLayoutKeysFromConfig(configBlock) {
  var tableStart = configBlock.indexOf("{")
  if (tableStart === -1) return null

  var depth = 0
  var tableEnd = -1
  var inString = false
  var stringChar = ""
  var escapeNext = false

  for (var i = tableStart; i < configBlock.length; i++) {
    var ch = configBlock[i]
    if (escapeNext) { escapeNext = false; continue }
    if (ch === "\\") { escapeNext = true; continue }
    if (inString) {
      if (ch === stringChar) inString = false
      continue
    }
    if (ch === '"' || ch === "'") { inString = true; stringChar = ch; continue }
    if (ch === "{") depth++
    if (ch === "}") {
      depth--
      if (depth === 0) { tableEnd = i; break }
    }
  }
  if (tableEnd === -1) return null

  var tableContent = configBlock.substring(tableStart + 1, tableEnd)

  var lines = tableContent.split("\n")
  var out = []
  var insideLayout = false
  var lineDepth = 0

  for (var i = 0; i < lines.length; i++) {
    var line = lines[i]
    if (!insideLayout) {
      var isLayoutStart = false
      for (var k = 0; k < LAYOUT_KEYS.length; k++) {
        var key = LAYOUT_KEYS[k]
        if (new RegExp("^\\s*" + key + "\\s*=").test(line)) {
          isLayoutStart = true
          insideLayout = true
          lineDepth = 0
          break
        }
      }
      if (isLayoutStart) {
        lineDepth += (line.match(/\{/g) || []).length
        lineDepth -= (line.match(/\}/g) || []).length
        if (lineDepth <= 0) insideLayout = false
        continue
      }
      out.push(line)
    } else {
      lineDepth += (line.match(/\{/g) || []).length
      lineDepth -= (line.match(/\}/g) || []).length
      if (lineDepth <= 0) insideLayout = false
    }
  }

  if (out.length === lines.length) return configBlock
  var prefix = configBlock.substring(0, tableStart + 1)
  var suffix = configBlock.substring(tableEnd)
  return prefix + out.join("\n") + suffix
}

function coerce(layoutId, key, raw) {
  var opt = findOption(layoutId, key)
  if (!opt) return null
  var s = String(raw === undefined || raw === null ? "" : raw).trim()
  if (s === "") return null
  if (opt.type === "bool") {
    if (s === "true") return true
    if (s === "false") return false
    return null
  }
  if (opt.type === "float") {
    var n = Number(s)
    return isNaN(n) ? null : n
  }
  if (opt.type === "int") {
    var ni = Math.round(Number(s))
    return isNaN(ni) ? null : ni
  }
  if (opt.type === "enum") {
    if (opt.numerical) {
      var ne = Number(s)
      return isNaN(ne) ? null : ne
    }
    for (var i = 0; i < opt.choices.length; i++) {
      if (opt.choices[i].value === s) return s
    }
    return null
  }
  return s
}
