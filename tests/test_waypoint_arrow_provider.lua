-- tests/test_waypoint_arrow_provider.lua — WaypointArrowProvider.lua: who shows a waypoint (LibKa0s#141).
--
-- The shared TomTom adapter, the provider choice over auto / tomtom / arrow / chat, the settings row,
-- the one chat line and the saved-value migration that Character Ledger, Trade Craft and Item Search
-- each carried a copy of. The bench is tests/fixture_waypoint_arrow.lua; a case that needs TomTom
-- installs it through `before(m)`: `m.C_AddOns.IsAddOnLoaded` answers for the folder and `m.TomTom`
-- is the global. The TomTom here is invented: an AddWaypoint that records its calls.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local F = dofile("tests/fixture_waypoint_arrow.lua")

-- A world where the addon folder `loaded` answers IsAddOnLoaded and `global` is TomTom's table.
local function withTomTom(loaded, global, extra)
  return function(m)
    m.__addonAsked = {}
    m.C_AddOns = m.C_AddOns or {}
    m.C_AddOns.IsAddOnLoaded = function(name)
      m.__addonAsked[#m.__addonAsked + 1] = name
      if name == "TomTom" and loaded then return true, true end
      return false, false
    end
    m.TomTom = global
    if extra then extra(m) end
  end
end

-- An invented TomTom whose AddWaypoint records its calls (and raises when `raises` is set).
local function fakeTomTom(raises)
  local tt = { calls = {} }
  function tt.AddWaypoint(self, mapID, x, y, opts)
    if raises then error("TomTom broke") end
    self.calls[#self.calls + 1] = { self = self, mapID = mapID, x = x, y = y, opts = opts }
    return "uid-1"
  end
  return tt
end

-- ── the module row and its pairing ──────────────────────────────────────────────────────────

test("provider: the file is on the major at minor 1, paired on the arrow's minor", function()
  local _, Arrow = F.env()
  assertEqual(Arrow.MODULES.WaypointArrowProvider, 1)
  assertEqual(Arrow.__providerMinor, 1)
  assertEqual(Arrow.__providerShellMinor, Arrow.MINOR)
end)

test("provider: the shared list is auto, tomtom, arrow, chat with auto the default", function()
  local _, Arrow = F.env()
  assertEqual(table.concat(Arrow.PROVIDERS, ","), "auto,tomtom,arrow,chat")
  assertEqual(Arrow.DEFAULT_PROVIDER, "auto")
  assertEqual(Arrow.TOMTOM_ADDON, "TomTom")
  assertTrue(Arrow.IsProvider("chat"))
  assertFalse(Arrow.IsProvider("native"))
  assertFalse(Arrow.IsProvider(nil))
end)

-- ── TomTomLoaded ─────────────────────────────────────────────────────────────────────────────

test("provider: TomTomLoaded asks for the TomTom folder by name and wants its AddWaypoint", function()
  local m, Arrow = F.env(withTomTom(true, fakeTomTom()))
  assertTrue(Arrow.TomTomLoaded())
  assertEqual(m.__addonAsked[1], "TomTom")
end)

test("provider: another addon answering TomTom's API without the folder is not TomTom", function()
  local _, Arrow = F.env(withTomTom(false, fakeTomTom()))
  assertFalse(Arrow.TomTomLoaded())
end)

test("provider: the folder loaded with no usable global is not TomTom", function()
  local _, Arrow = F.env(withTomTom(true, nil))
  assertFalse(Arrow.TomTomLoaded(), "no global")
  local _, Arrow2 = F.env(withTomTom(true, { AddWaypoint = "not a function" }))
  assertFalse(Arrow2.TomTomLoaded(), "AddWaypoint is not a function")
  local _, Arrow3 = F.env(withTomTom(true, fakeTomTom(), function(m)
    m.issecretvalue = function(v) return v == m.TomTom end
  end))
  assertFalse(Arrow3.TomTomLoaded(), "a secret global")
end)

test("provider: TomTomLoaded is false with no C_AddOns reader, or one that raises", function()
  local _, Arrow = F.env(function(m)
    m.C_AddOns = { GetAddOnMetadata = m.C_AddOns and m.C_AddOns.GetAddOnMetadata }
    m.TomTom = fakeTomTom()
  end)
  assertFalse(Arrow.TomTomLoaded(), "no IsAddOnLoaded")
  local _, Arrow2 = F.env(function(m)
    m.C_AddOns = nil
    m.TomTom = fakeTomTom()
  end)
  assertFalse(Arrow2.TomTomLoaded(), "no C_AddOns")
  local _, Arrow3 = F.env(function(m)
    m.C_AddOns = { IsAddOnLoaded = function() error("no") end }
    m.TomTom = fakeTomTom()
  end)
  assertFalse(Arrow3.TomTomLoaded(), "a reader that raises")
end)

-- ── AddTomTomWaypoint ───────────────────────────────────────────────────────────────────────

test("provider: AddTomTomWaypoint hands TomTom the map point, the title and the source", function()
  local tt = fakeTomTom()
  local m, Arrow = F.env(withTomTom(true, tt))
  assertTrue(Arrow.AddTomTomWaypoint({ mapID = 1429, x = 0.42, y = 0.65, title = "Hogger" }, "Item Search"))
  local c = tt.calls[1]
  assertTrue(c.self == m.TomTom, "called as a method")
  assertEqual(c.mapID, 1429)
  assertEqual(c.x, 0.42)
  assertEqual(c.y, 0.65)
  assertEqual(c.opts.title, "Hogger")
  assertEqual(c.opts.from, "Item Search")
end)

test("provider: AddTomTomWaypoint reads label when there is no title, and passes the three flags", function()
  local tt = fakeTomTom()
  local _, Arrow = F.env(withTomTom(true, tt))
  assertTrue(Arrow.AddTomTomWaypoint({ mapID = 1, x = 0.1, y = 0.2, label = "Trainer",
    persistent = false, minimap = true, world = true }, "Character Ledger"))
  local o = tt.calls[1].opts
  assertEqual(o.title, "Trainer")
  assertEqual(o.persistent, false)
  assertEqual(o.minimap, true)
  assertEqual(o.world, true)
end)

test("provider: AddTomTomWaypoint is false without TomTom, without a plain point, or when TomTom raises", function()
  local _, none = F.env(withTomTom(false, fakeTomTom()))
  assertFalse(none.AddTomTomWaypoint({ mapID = 1, x = 0.1, y = 0.2 }, "X"), "no TomTom")
  local tt = fakeTomTom()
  local _, Arrow = F.env(withTomTom(true, tt, function(m)
    m.issecretvalue = function(v) return v == 0.777 end
  end))
  assertFalse(Arrow.AddTomTomWaypoint(nil, "X"), "no spec")
  assertFalse(Arrow.AddTomTomWaypoint({ x = 0.1, y = 0.2 }, "X"), "no map")
  assertFalse(Arrow.AddTomTomWaypoint({ mapID = 1, x = "a", y = 0.2 }, "X"), "x not a number")
  assertFalse(Arrow.AddTomTomWaypoint({ mapID = 1, x = 0.1, y = 0 / 0 }, "X"), "y NaN")
  assertFalse(Arrow.AddTomTomWaypoint({ mapID = 1, x = 0.777, y = 0.2 }, "X"), "a secret x")
  assertEqual(#tt.calls, 0, "TomTom was never called")
  local _, broken = F.env(withTomTom(true, fakeTomTom(true)))
  assertFalse(broken.AddTomTomWaypoint({ mapID = 1, x = 0.1, y = 0.2 }, "X"), "AddWaypoint raised")
end)

-- ── Resolve ─────────────────────────────────────────────────────────────────────────────────

-- Every choice against every (tomtom, arrow) pair: the whole truth table.
test("provider: Resolve over every choice and every (TomTom, arrow) pair", function()
  local _, Arrow = F.env()
  local R = Arrow.Resolve
  local cases = {
    -- choice     tomtom  arrow   ->
    { "auto",     true,   true,   "tomtom" },
    { "auto",     false,  true,   "arrow" },
    { "auto",     true,   false,  "tomtom" },
    { "auto",     false,  false,  "chat" },
    { "tomtom",   true,   true,   "tomtom" },
    { "tomtom",   false,  true,   "arrow" },
    { "tomtom",   true,   false,  "tomtom" },
    { "tomtom",   false,  false,  "chat" },
    { "arrow",    true,   true,   "arrow" },
    { "arrow",    false,  true,   "arrow" },
    { "arrow",    true,   false,  "tomtom" },
    { "arrow",    false,  false,  "chat" },
    { "chat",     true,   true,   "chat" },
    { "chat",     false,  true,   "chat" },
    { "chat",     true,   false,  "chat" },
    { "chat",     false,  false,  "chat" },
  }
  for _, c in ipairs(cases) do
    assertEqual(R(c[1], c[2], c[3]), c[4], ("%s, tomtom %s, arrow %s"):format(c[1], tostring(c[2]), tostring(c[3])))
  end
end)

test("provider: Resolve reads an unknown or missing choice as auto, and only true as present", function()
  local _, Arrow = F.env()
  assertEqual(Arrow.Resolve(nil, true, true), "tomtom")
  assertEqual(Arrow.Resolve("native", false, true), "arrow")
  assertEqual(Arrow.Resolve(42, false, false), "chat")
  assertEqual(Arrow.Resolve("auto", 1, "yes"), "chat", "a truthy non-boolean is not presence")
end)

-- ── the words and the settings row ──────────────────────────────────────────────────────────

test("provider: ProviderValues names the four choices in order, the arrow's word the host's", function()
  local _, Arrow = F.env()
  local values, texts = {}, {}
  for i, v in ipairs(Arrow.ProviderValues()) do values[i], texts[i] = v.value, v.text end
  assertEqual(table.concat(values, ","), "auto,tomtom,arrow,chat")
  assertEqual(table.concat(texts, ","), "Automatic,TomTom,This addon's arrow,Chat only")
  local own = Arrow.ProviderValues(nil, { arrowLabel = "Item Search's arrow" })
  assertEqual(own[3].text, "Item Search's arrow")
  local L = { PROVIDER_AUTO = "Auto", PROVIDER_CHAT = "Chat" }
  local loc = Arrow.ProviderValues(L)
  assertEqual(loc[1].text, "Auto")
  assertEqual(loc[4].text, "Chat")
  assertEqual(loc[2].text, "TomTom", "a word L leaves out stays English")
end)

test("provider: ProviderValues keeps a host's subset in the shared order", function()
  local _, Arrow = F.env()
  local values = {}
  for i, v in ipairs(Arrow.ProviderValues(nil, { choices = { "chat", "tomtom", "bogus", "auto" } })) do
    values[i] = v.value
  end
  assertEqual(table.concat(values, ","), "auto,tomtom,chat")
end)

test("provider: ProviderLabel names a provider, Resolve's answers and auto alike", function()
  local _, Arrow = F.env()
  assertEqual(Arrow.ProviderLabel("tomtom"), "TomTom")
  assertEqual(Arrow.ProviderLabel("arrow"), "This addon's arrow")
  assertEqual(Arrow.ProviderLabel("arrow", { arrowLabel = "Trade Craft's arrow" }), "Trade Craft's arrow")
  assertEqual(Arrow.ProviderLabel("chat"), "Chat only")
  assertEqual(Arrow.ProviderLabel("auto"), "Automatic")
  assertEqual(Arrow.ProviderLabel("nonsense"), "Chat only", "anything else is chat")
end)

test("provider: ProviderRow is one path row on the host's path with the four choices", function()
  local _, Arrow = F.env()
  local seen = {}
  local row = Arrow.ProviderRow({ path = "waypoints.provider", page = "search", group = "Waypoints",
    subgroup = "Pins", arrowLabel = "Item Search's arrow", onChange = function(v) seen[#seen + 1] = v end })
  assertEqual(row.key, "provider")
  assertEqual(row.path, "waypoints.provider")
  assertEqual(row.type, "string")
  assertEqual(row.default, "auto")
  assertEqual(row.page, "search")
  assertEqual(row.group, "Waypoints")
  assertEqual(row.subgroup, "Pins")
  assertEqual(row.label, "Show waypoints with")
  assertTrue(type(row.desc) == "string" and row.desc:find("TomTom", 1, true) ~= nil, "the tip names TomTom")
  assertEqual(#row.values, 4)
  assertEqual(row.values[3].text, "Item Search's arrow")
  row.onChange("chat")
  assertEqual(seen[1], "chat")
end)

test("provider: ProviderRow takes a host's default and subset, and no path is no row", function()
  local _, Arrow = F.env()
  assertNil(Arrow.ProviderRow({}), "no path")
  assertNil(Arrow.ProviderRow(nil), "no opts")
  local row = Arrow.ProviderRow({ path = "p", default = "tomtom", choices = { "tomtom", "arrow" },
    L = { PROVIDER = "Arrow source", PROVIDER_TIP = "Which arrow points." } })
  assertEqual(row.default, "tomtom")
  assertEqual(#row.values, 2)
  assertEqual(row.label, "Arrow source")
  assertEqual(row.desc, "Which arrow points.")
  assertNil(row.onChange, "no onChange given, none on the row")
  local bad = Arrow.ProviderRow({ path = "p", default = "native" })
  assertEqual(bad.default, "auto", "a default off the list reads as auto")
  local narrow = Arrow.ProviderRow({ path = "p", choices = { "arrow", "chat" } })
  assertEqual(narrow.default, "arrow", "a default outside the subset is the subset's first")
end)

-- ── SetLine ─────────────────────────────────────────────────────────────────────────────────

test("provider: SetLine is the shared chat line, the point in map percent", function()
  local _, Arrow = F.env()
  local line = Arrow.SetLine({ mapID = 1429, x = 0.4215, y = 0.6549, title = "Hogger", zone = "Elwynn Forest" }, "TomTom")
  assertEqual(line, "Waypoint set: Hogger (Elwynn Forest, 42.1, 65.5), shown by TomTom.")
  assertEqual(Arrow.PROVIDER_STRINGS.SET_LINE, "Waypoint set: %s (%s, %.1f, %.1f), shown by %s.")
end)

test("provider: SetLine reads the zone from the map, else Map N, and the label when there is no title", function()
  local _, Arrow = F.env(function(m)
    m.C_Map.GetMapInfo = function(id) if id == 12 then return { name = "Elwynn Forest" } end return nil end
  end)
  assertEqual(Arrow.SetLine({ mapID = 12, x = 0.5, y = 0.5, label = "Trainer" }, "Chat only"),
    "Waypoint set: Trainer (Elwynn Forest, 50.0, 50.0), shown by Chat only.")
  assertEqual(Arrow.SetLine({ mapID = 99, x = 0.1, y = 0.2 }, "TomTom"),
    "Waypoint set:  (Map 99, 10.0, 20.0), shown by TomTom.")
end)

test("provider: SetLine takes the host's own format, and a broken one falls back to the shared", function()
  local _, Arrow = F.env()
  local spec = { mapID = 1, x = 0.1, y = 0.2, title = "T", zone = "Z" }
  assertEqual(Arrow.SetLine(spec, "TomTom", "Wegpunkt: %s (%s, %.1f, %.1f) via %s"),
    "Wegpunkt: T (Z, 10.0, 20.0) via TomTom")
  assertEqual(Arrow.SetLine(spec, "TomTom", "%d %d"),
    "Waypoint set: T (Z, 10.0, 20.0), shown by TomTom.")
end)

test("provider: SetLine is nil without a plain map point or a provider's name", function()
  local _, Arrow = F.env(function(m)
    m.issecretvalue = function(v) return v == 0.777 or v == "secret" end
  end)
  assertNil(Arrow.SetLine(nil, "TomTom"))
  assertNil(Arrow.SetLine({ x = 0.1, y = 0.2 }, "TomTom"), "no map")
  assertNil(Arrow.SetLine({ mapID = 1, x = 0.777, y = 0.2 }, "TomTom"), "a secret x")
  assertNil(Arrow.SetLine({ mapID = 1, x = 0.1, y = 0.2 }, nil), "no provider name")
  assertNil(Arrow.SetLine({ mapID = 1, x = 0.1, y = 0.2 }, ""), "an empty provider name")
  assertEqual(Arrow.SetLine({ mapID = 1, x = 0.1, y = 0.2, title = "secret", zone = "secret" }, "TomTom"),
    "Waypoint set:  (Map 1, 10.0, 20.0), shown by TomTom.", "a secret title and zone are left out")
end)

-- ── MigrateProvider ─────────────────────────────────────────────────────────────────────────

test("provider: MigrateProvider maps Item Search's saved auto / tomtom / arrow one to one", function()
  local _, Arrow = F.env()
  local M = Arrow.MigrateProvider
  assertEqual(M("auto", "ItemSearch"), "auto")
  assertEqual(M("tomtom", "ItemSearch"), "tomtom")
  assertEqual(M("arrow", "ItemSearch"), "arrow")
  assertEqual(M("bogus", "ItemSearch"), "auto", "a value the addon never stored reads as auto")
  assertNil(M(nil, "ItemSearch"), "nothing saved: nothing to write")
end)

test("provider: MigrateProvider maps Trade Craft's saved tomtom / arrow / chat one to one", function()
  local _, Arrow = F.env()
  local M = Arrow.MigrateProvider
  assertEqual(M("tomtom", "TradeCraft"), "tomtom")
  assertEqual(M("arrow", "TradeCraft"), "arrow")
  assertEqual(M("chat", "TradeCraft"), "chat")
  assertNil(M(nil, "TradeCraft"))
end)

test("provider: MigrateProvider folds Character Ledger's provider and method into one value", function()
  local _, Arrow = F.env()
  local M = Arrow.MigrateProvider
  assertEqual(M({ method = "chat", provider = "tomtom" }, "CharacterLedger"), "chat", "Chat only wins")
  assertEqual(M({ method = "chat" }, "CharacterLedger"), "chat")
  assertEqual(M({ method = "auto", provider = "arrow" }, "CharacterLedger"), "arrow")
  assertEqual(M({ provider = "tomtom" }, "CharacterLedger"), "tomtom")
  assertNil(M({ method = "auto" }, "CharacterLedger"), "the defaults alone: nothing to write")
  assertNil(M({}, "CharacterLedger"))
  assertNil(M(nil, "CharacterLedger"))
  assertEqual(M({ provider = "weird" }, "CharacterLedger"), "auto")
end)

test("provider: MigrateProvider takes a host's own map table or function, and checks its answer", function()
  local _, Arrow = F.env()
  local M = Arrow.MigrateProvider
  assertEqual(M("on", { on = "tomtom", off = "chat" }), "tomtom")
  assertEqual(M("off", { on = "tomtom", off = "chat" }), "chat")
  assertEqual(M("sideways", { on = "tomtom" }), "auto", "a value the map does not know")
  assertEqual(M("x", { x = "native" }), "auto", "a map answering off the list")
  assertEqual(M(true, function(old) return old and "arrow" or "chat" end), "arrow")
  assertEqual(M("x", function() error("broken") end), "auto", "a map that raises")
  assertEqual(M("chat", nil), "chat", "no map: a shared value is kept")
  assertEqual(M("nope", "NoSuchAddon"), "auto", "an unknown named map: a shared value or auto")
end)

test("provider: the named maps are published for the three addons", function()
  local _, Arrow = F.env()
  local maps = Arrow.PROVIDER_MIGRATIONS
  assertTrue(type(maps.ItemSearch) == "table")
  assertTrue(type(maps.TradeCraft) == "table")
  assertTrue(type(maps.CharacterLedger) == "function")
end)
