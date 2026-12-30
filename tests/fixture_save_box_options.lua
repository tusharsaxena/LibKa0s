-- tests/fixture_save_box_options.lua — a settings host for the two Options save-box suites: the pooled
-- AceGUI of tests/fixture_skin_ace.lua with AceGUI's own EditBox behavior (tests/fixture_save_box.lua),
-- an Options instance over a nested settings table, and one drawn page.

local A = dofile("tests/fixture_skin_ace.lua")
local X = dofile("tests/fixture_save_box.lua")
local T = _G.LK_TEST

local B = { A = A, F = A.F, X = X, OWNER = A.OWNER }

local function walk(db, path)
  local t, parts = db, {}
  for part in path:gmatch("[^%.]+") do parts[#parts + 1] = part end
  for i = 1, #parts - 1 do t = type(t) == "table" and t[parts[i]] or nil end
  return t, parts[#parts]
end

local function files(noWidgets)
  local out = {}
  for _, f in ipairs(A.FILES) do out[#out + 1] = f end
  out[#out + 1] = "OptionsSaveBox"
  if not noWidgets then
    for _, f in ipairs({ "Widgets", "WidgetsDropdown", "WidgetsSaveBox" }) do out[#out + 1] = f end
  end
  return out
end

--- A host over settings table `db`, its owner on `skin`. `h.veto` refuses writes, `h.tidy(v)` rewrites
--- one, `h.after()` runs once after the next, `h.answer` is what `set` answers. `h.get(path)` replaces the
--- reads. A reset writes `row.default` where the row has one, and answers nothing unless `h.resets(row)` does.
function B.host(db, skin, noWidgets)
  local h = { db = db, rows = {} }
  local m, Skin, lib, ace = A.env({ files = files(noWidgets) })
  X.realAce(m, ace)
  if skin then A.F.owner(Skin, A.OWNER, skin) end
  h.m, h.Skin, h.ace = m, Skin, ace
  h.O = lib:New({
    parentTitle = "Save Host", mainPanelName = "SaveHostMain", addonName = A.OWNER,
    print = function() end,
    get = function(path)
      if h.get then return h.get(path) end
      local t, k = walk(h.db, path)
      return type(t) == "table" and t[k] or nil
    end,
    set = function(path, v)
      if h.veto then return h.answer end
      local t, k = walk(h.db, path)
      t[k] = h.tidy and h.tidy(v) or v
      local after = h.after
      h.after = nil
      if after then after() end
      return h.answer
    end,
    applyDefault = function(row)
      if h.resets then return h.resets(row) end
      if row.default == nil then return end
      local t, k = walk(h.db, row.path)
      t[k] = row.default
    end,
    rowsForPage = function() return h.rows end,
    allRows = function() return h.rows end,
  })
  --- Draw `row` on a page of its own. Answers its widget.
  function h.draw(row)
    h.page = h.O.AceGUI:Create("SimpleGroup")
    h.ctx = { refreshers = {} }
    h.widget = h.O.RenderField(h.ctx, row, h.page, 0.5)
    return h.widget
  end
  function h.release()
    h.ctx = { refreshers = {} }
    h.O.AceGUI:Release(h.widget)
  end
  function h.redraw(row) h.release(); return h.draw(row) end
  function h.refresh() for _, fn in ipairs(h.ctx.refreshers) do fn() end end
  function h.face(w) return rawget(w.editbox, "__lkSaveBox").face end
  function h.click(w) local b = h.face(w).save; b:GetScript("OnClick")(b) end
  function h.state(w, want, why) T.assertEqual(h.O.SaveBoxState(w), want, why) end
  return h
end

return B
