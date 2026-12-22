-- tests/test_export_window_pin.lua -- LibKa0s-Export-1.0's export modal for a descriptor that passes
-- none of ExportWindow 4's fields (FU-LK-163 of Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS/,
-- LibKa0s#163). Ka0s Bank Ledger and Ka0s Loot History pass none of `memory`, `rows`, `chat`,
-- `available`, `hideSingleFormat` or `chevron`, and their modal must be drawn exactly as minor 3 drew
-- it: the same frames, made in the same order, and the same calls on them.
--
-- THE TRACE BELOW WAS RECORDED UNDER MINOR 3, before ExportWindow 4 existed, and pasted in as it
-- stood. Every frame the shared client makes is numbered in creation order and every layout, text
-- and visibility call on it is written down, its frame arguments as those numbers. A change that
-- makes one more frame, moves one point or writes one more label for such a descriptor turns this red.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local E, mocks = T.export, T.mocks
local FX = dofile("tests/fixture_export.lua")

-- What minor 3 did for two datasets, then the same handle reopened with one, then closed.
local MINOR_3 = {
  "new #1 Frame named UIParent BackdropTemplate",
  "#1:SetSize(372,182)",
  "#1:SetPoint(CENTER)",
  "#1:SetFrameStrata(DIALOG)",
  "#1:SetToplevel(true)",
  "#1:EnableMouse(true)",
  "#1:SetMovable(true)",
  "#1:SetClampedToScreen(true)",
  "new #2 Frame  #1 nil",
  "#2:SetPoint(TOPLEFT,1,-1)",
  "#2:SetPoint(TOPRIGHT,-1,-1)",
  "#2:SetHeight(30)",
  "#2:EnableMouse(true)",
  "#2:RegisterForDrag(LeftButton)",
  "#2:SetPoint(CENTER)",
  "#2:SetText(Export)",
  "new #3 Button  #2 nil",
  "#3:SetSize(18,18)",
  "#3:SetPoint(CENTER)",
  "#3:SetSize(12,12)",
  "#3:SetPoint(RIGHT,#2,RIGHT,-6,0)",
  "new #4 Button  #1 BackdropTemplate",
  "#4:SetSize(340,20)",
  "#4:SetPoint(LEFT,6,0)",
  "#4:SetPoint(RIGHT,-16,0)",
  "#4:SetJustifyH(LEFT)",
  "#4:SetWordWrap(false)",
  "#4:SetSize(12,12)",
  "#4:SetPoint(RIGHT,-4,0)",
  "new #5 Button  #1 BackdropTemplate",
  "#5:SetSize(340,20)",
  "#5:SetPoint(LEFT,6,0)",
  "#5:SetPoint(RIGHT,-16,0)",
  "#5:SetJustifyH(LEFT)",
  "#5:SetWordWrap(false)",
  "#5:SetSize(12,12)",
  "#5:SetPoint(RIGHT,-4,0)",
  "#4:SetHeight(24)",
  "#5:SetHeight(24)",
  "new #6 Button  #1 UIPanelButtonTemplate",
  "#6:SetSize(340,24)",
  "#6:SetText(Export to CSV)",
  "new #7 Frame  #1 BackdropTemplate",
  "#7:SetPoint(TOPLEFT,1,-1)",
  "#7:SetPoint(BOTTOMRIGHT,-1,1)",
  "#1:Hide()",
  "#2:SetText(T)",
  "#4:Show()",
  "#4:ClearAllPoints()",
  "#4:SetPoint(TOPLEFT,16,-40)",
  "#4:SetPoint(TOPRIGHT,-16,-40)",
  "#5:ClearAllPoints()",
  "#5:SetPoint(TOPLEFT,16,-72)",
  "#5:SetPoint(TOPRIGHT,-16,-72)",
  "#6:ClearAllPoints()",
  "#6:SetPoint(TOPLEFT,16,-104)",
  "#6:SetPoint(TOPRIGHT,-16,-104)",
  "#1:SetHeight(182)",
  "#5:SetText(Format: CSV)",
  "#6:SetText(Export to CSV)",
  "#4:SetText(Data set: A)",
  "#1:ClearAllPoints()",
  "#1:SetPoint(CENTER,UIParent,CENTER,0,0)",
  "#1:Show()",
  "--",
  "#2:SetText(T)",
  "#4:Hide()",
  "#5:ClearAllPoints()",
  "#5:SetPoint(TOPLEFT,16,-40)",
  "#5:SetPoint(TOPRIGHT,-16,-40)",
  "#6:ClearAllPoints()",
  "#6:SetPoint(TOPLEFT,16,-72)",
  "#6:SetPoint(TOPRIGHT,-16,-72)",
  "#1:SetHeight(150)",
  "#5:SetText(Format: CSV)",
  "#6:SetText(Export to CSV)",
  "#4:SetText(Data set: A)",
  "#1:ClearAllPoints()",
  "#1:SetPoint(CENTER,UIParent,CENTER,0,0)",
  "#1:Hide()",
}

local REC = { "SetPoint", "SetSize", "SetHeight", "SetWidth", "ClearAllPoints", "Show", "Hide", "SetText",
  "SetFrameStrata", "SetToplevel", "EnableMouse", "SetMovable", "SetClampedToScreen", "RegisterForDrag",
  "SetJustifyH", "SetWordWrap" }

--- Run `fn` with every frame the shared client makes numbered and its REC calls written to `trace`.
local function traced(fn)
  local ids, n, trace = {}, 0, {}
  local function idOf(x)
    if x == mocks.UIParent then return "UIParent" end
    if type(x) == "table" and ids[x] then return "#" .. ids[x] end
    return tostring(x)
  end
  local real = mocks.CreateFrame
  mocks.CreateFrame = function(kind, name, parent, tmpl)
    local f = real(kind, name, parent, tmpl)
    n = n + 1
    ids[f] = n
    trace[#trace + 1] = ("new #%d %s %s %s %s"):format(n, tostring(kind), name and "named" or "", idOf(parent),
      tostring(tmpl))
    for _, m in ipairs(REC) do
      local orig = f[m]
      rawset(f, m, function(self, ...)
        local a = { ... }
        for i = 1, select("#", ...) do a[i] = idOf(a[i]) end
        trace[#trace + 1] = ("#%d:%s(%s)"):format(ids[self] or 0, m, table.concat(a, ","))
        if type(orig) == "function" then return orig(self, ...) end
      end)
    end
    return f
  end
  local ok, err = pcall(fn, trace)
  mocks.CreateFrame = real
  if not ok then error(err, 0) end
  return trace
end

T.test("exportwindow pin: a descriptor with no minor 4 field draws minor 3's modal, call for call", function()
  local trace = traced(function(trace)
    local win = E.Window({ addonName = "PinHost" })
    local sets = {
      { key = "a", label = "A", get = function() return FX.moneyTable() end },
      { key = "b", label = "B", get = function() return FX.moneyTable() end },
    }
    win:Open({ title = "T", datasets = sets })
    trace[#trace + 1] = "--"
    win:Open({ title = "T", datasets = { sets[1] } })
    win:Hide()
  end)
  for i = 1, math.max(#trace, #MINOR_3) do
    assertEqual(trace[i], MINOR_3[i], "call " .. i)
  end
end)
