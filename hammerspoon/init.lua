-- Caps Lock is Hyper (⌃⌥⇧⌘) via Karabiner. Everything here hangs off it.
-- Avoid Hyper + , . / — macOS reserves those for sysdiagnose.
local hyper = { "cmd", "alt", "ctrl", "shift" }

-- Lets the `hs` CLI talk to this config (reload, inspect hotkeys, etc.)
require("hs.ipc")

hs.window.animationDuration = 0
hs.dockIcon(false)
hs.autoLaunch(true)

-- The macOS menu bar shows up as an invisible window that Hammerspoon's default
-- filter doesn't skip. Rejecting it here (before any other filter is made) keeps
-- it out of Alt+Tab and left/right focus below.
hs.window.filter.default:rejectApp("MenuBarAgent")

---------------------------------------------------------------------------
-- Apps: Hyper+key launches or focuses. Press again to cycle that app's windows.
-- A bundle ID, or a path for Safari web apps: those get a new bundle ID each
-- time they're added to the Dock, so theirs is looked up at each press.
---------------------------------------------------------------------------
local apps = {
  l = os.getenv("HOME") .. "/Applications/lists.app",
  t = "com.superlogical.rex",
  z = "dev.zed.Zed",
  b = "com.apple.Safari",
  c = "com.anthropic.claudefordesktop",
  o = "md.obsidian",
  f = "com.apple.finder",
  m = "com.apple.MobileSMS",
  s = "com.spotify.client",
  a = "com.ableton.live",
  i = "com.canva.affinity",
  r = "com.blackmagic-design.DaVinciResolve",
  d = "com.figma.Desktop",
  p = "com.apple.systempreferences",
}

local function standardWindows(app)
  local wins = hs.fnutils.filter(app:allWindows(), function(w)
    return w:isStandard() and w:isVisible()
  end)
  table.sort(wins, function(x, y) return x:id() < y:id() end)
  return wins
end

local function focusApp(bundleID)
  local app = hs.application.get(bundleID)
  if app and app:isFrontmost() then
    local wins = standardWindows(app)
    local current = hs.window.focusedWindow()
    for i, w in ipairs(wins) do
      if current and w:id() == current:id() then
        wins[i % #wins + 1]:focus()
        return
      end
    end
    if wins[1] then wins[1]:focus() end
    return
  end

  -- A running Finder brings back or opens a window on its own when focused,
  -- but a freshly launched one (it's quittable) opens none, so open home.
  if bundleID == "com.apple.finder" and not app then
    hs.task.new("/usr/bin/open", nil, { os.getenv("HOME") }):start()
    return
  end
  hs.application.launchOrFocusByBundleID(bundleID)
end

local function bundleIDFor(target)
  if target:sub(-4) ~= ".app" then return target end
  local info = hs.application.infoForBundlePath(target)
  return info and info.CFBundleIdentifier
end

for key, target in pairs(apps) do
  hs.hotkey.bind(hyper, key, function()
    local bundleID = bundleIDFor(target)
    if bundleID then focusApp(bundleID) else hs.alert.show("not installed: " .. target) end
  end)
end

---------------------------------------------------------------------------
-- Windows: Hyper+arrows. ← → snap to a side, press again for ½ → ⅓ → ⅔.
-- ↑ maximize, ↓ centered.
---------------------------------------------------------------------------
local function place(unit)
  return function()
    local w = hs.window.focusedWindow()
    if w then w:moveToUnit(unit) end
  end
end

local widths = { 1 / 2, 1 / 3, 2 / 3 }
local lastSnap = {} -- the window, side, width and frame from the last press

local function near(a, b) return math.abs(a - b) < 20 end
local function sameFrame(a, b)
  return near(a.x, b.x) and near(a.y, b.y) and near(a.w, b.w) and near(a.h, b.h)
end

local function snap(side)
  return function()
    local w = hs.window.focusedWindow()
    if not w then return end
    local screen, f = w:screen():frame(), w:frame()

    -- Which width is it at now? If it's where the last press left it, that one
    -- (apps with a minimum width, like Safari, won't be exactly ⅓). Otherwise
    -- judge by its frame, so windows sized by hand count too.
    local current
    if lastSnap.id == w:id() and lastSnap.side == side and sameFrame(lastSnap.frame, f) then
      current = lastSnap.i
    else
      for i, width in ipairs(widths) do
        local x = side == "left" and screen.x or screen.x + screen.w * (1 - width)
        if sameFrame(f, { x = x, y = screen.y, w = screen.w * width, h = screen.h }) then
          current = i
          break
        end
      end
    end

    local i = current and current % #widths + 1 or 1
    local width = widths[i]
    w:moveToUnit({ side == "left" and 0 or 1 - width, 0, width, 1 })

    -- An app with a minimum width comes out wider than asked; keep it on screen.
    local nf = w:frame()
    if side == "right" and nf.x + nf.w > screen.x + screen.w then
      nf.x = screen.x + screen.w - nf.w
      w:setFrame(nf)
    end
    lastSnap = { id = w:id(), side = side, i = i, frame = w:frame() }
  end
end

hs.hotkey.bind(hyper, "left", snap("left"))
hs.hotkey.bind(hyper, "right", snap("right"))
hs.hotkey.bind(hyper, "up", place({ 0, 0, 1, 1 }))
hs.hotkey.bind(hyper, "down", place({ 0.15, 0.08, 0.7, 0.84 }))

---------------------------------------------------------------------------
-- Hyper+J / Hyper+K: focus the window to the left / right of this one.
-- Only windows on this Space that aren't hidden behind another window.
---------------------------------------------------------------------------
local spaceWindows = hs.window.filter.new():setCurrentSpace(true)

hs.hotkey.bind(hyper, "j", function() spaceWindows:focusWindowWest(nil, true) end)
hs.hotkey.bind(hyper, "k", function() spaceWindows:focusWindowEast(nil, true) end)

---------------------------------------------------------------------------
-- Alt+Tab: no popup. Each Tab brings the next window on this Space to the
-- front, most recent first. Shift goes back. The order is frozen while Alt
-- is held, so you step through the list, and one tap flips back to the last
-- window.
---------------------------------------------------------------------------
local cycle = {}

-- Watches for Alt being let go, which ends the cycle. Only runs mid-cycle.
local altWatcher
altWatcher = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, function(e)
  if not e:getFlags().alt then altWatcher:stop() end
  return false
end)

local function cycleWindows(step)
  if not altWatcher:isEnabled() then
    cycle = { wins = spaceWindows:getWindows(hs.window.filter.sortByFocusedLast), i = 1 }
    altWatcher:start()
  end
  local n = #cycle.wins
  if n < 2 then return end
  cycle.i = (cycle.i - 1 + step) % n + 1
  cycle.wins[cycle.i]:focus()
end

hs.hotkey.bind({ "alt" }, "tab", function() cycleWindows(1) end)
hs.hotkey.bind({ "alt", "shift" }, "tab", function() cycleWindows(-1) end)

---------------------------------------------------------------------------
-- Hyper+H: cheatsheet
---------------------------------------------------------------------------
hs.hotkey.bind(hyper, "h", function()
  local keys = {}
  for key in pairs(apps) do table.insert(keys, key) end
  table.sort(keys)

  local lines = {
    "j k    focus left / right",
    "← →    ½, again for ⅓ / ⅔",
    "↑ ↓    maximize / center",
    "⌥tab   cycle all windows",
    "",
  }
  for _, key in ipairs(keys) do
    local bundleID = bundleIDFor(apps[key])
    table.insert(lines, key .. "      " .. (bundleID and hs.application.nameForBundleID(bundleID) or apps[key]))
  end
  hs.alert.show(table.concat(lines, "\n"), { textFont = "Menlo", textSize = 16 }, 4)
end)

---------------------------------------------------------------------------
-- Reload on save. Global so it isn't garbage collected.
---------------------------------------------------------------------------
configWatcher = hs.pathwatcher.new(hs.fs.pathToAbsolute(hs.configdir), function(files)
  for _, file in ipairs(files) do
    if file:sub(-4) == ".lua" then
      hs.reload()
      return
    end
  end
end):start()

hs.alert.show("Hammerspoon loaded")
