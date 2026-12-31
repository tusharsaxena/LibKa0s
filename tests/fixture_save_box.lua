-- tests/fixture_save_box.lua — the bench the save-box suites share: tests/fixture_skin_paint.lua's
-- environment with edit boxes that behave as the client's do where the save box depends on it.
--
--   * SetText stores the text, cut to the box's letters, and fires OnTextChanged(false).
--   * SetTextInsets is recorded, and THE CLIENT'S RE-FIRE is queued: `box:__refire()` fires the
--     OnTextChanged(false) of the same text that the client fires a frame later.
--   * SetFocus and ClearFocus move the keys and fire the focus scripts, only on a change.
--   * HookScript chains after the script that was set.
--
-- `X.type(box, text)` is the player typing; `X.press(box, "Enter")` and `X.press(box, "Escape")` the keys.

local X = {}

local function fire(box, name, ...)
  local script = box.__sbScripts[name]
  if script then script(box, ...) end
end
X.fire = fire

--- Give edit box `f` the client's behavior.
function X.editBox(f)
  f.__sbScripts, f.__sbText, f.__sbLetters, f.__sbFocus, f.__sbInsetCalls = {}, "", 0, false, 0
  rawset(f, "SetScript", function(self, name, fn) self.__sbScripts[name] = fn end)
  rawset(f, "GetScript", function(self, name) return self.__sbScripts[name] end)
  rawset(f, "HookScript", function(self, name, fn)
    local had = self.__sbScripts[name]
    self.__sbScripts[name] = function(...)
      if had then had(...) end
      return fn(...)
    end
  end)
  rawset(f, "SetMaxLetters", function(self, n) self.__sbLetters = n or 0 end)
  rawset(f, "SetText", function(self, text)
    text = tostring(text)
    if self.__sbLetters > 0 then text = text:sub(1, self.__sbLetters) end
    self.__sbText = text
    fire(self, "OnTextChanged", false)
  end)
  rawset(f, "GetText", function(self) return self.__sbText end)
  rawset(f, "SetTextInsets", function(self, ...)
    self.__sbInsets, self.__sbInsetCalls, self.__sbQueued = { ... }, self.__sbInsetCalls + 1, true
  end)
  rawset(f, "__refire", function(self)
    if not self.__sbQueued then return false end
    self.__sbQueued = nil
    fire(self, "OnTextChanged", false)
    return true
  end)
  rawset(f, "HasFocus", function(self) return self.__sbFocus end)
  rawset(f, "SetFocus", function(self)
    if self.__sbFocus then return end
    self.__sbFocus = true
    fire(self, "OnEditFocusGained")
  end)
  rawset(f, "ClearFocus", function(self)
    if not self.__sbFocus then return end
    self.__sbFocus = false
    fire(self, "OnEditFocusLost")
  end)
  return f
end

--- Make every edit box `m.CreateFrame` builds from here on behave.
function X.install(m)
  local create = m.CreateFrame
  m.CreateFrame = function(kind, ...)
    local f = create(kind, ...)
    if kind == "EditBox" then X.editBox(f) end
    return f
  end
  return m
end

--- The player puts the keys in `box` and its text becomes `text`.
function X.type(box, text)
  box:SetFocus()
  box.__sbText = text
  fire(box, "OnTextChanged", true)
end

function X.press(box, key) fire(box, "On" .. key .. "Pressed") end

--- Bytes `f` leaves behind a call, once it has settled. Collected before each, or a string made anew on
--- every call would be found among the last one's garbage and cost nothing.
function X.garbage(f)
  for _ = 1, 3 do f() end
  local grown = 0
  for _ = 1, 3 do
    collectgarbage()
    collectgarbage("stop")
    local before = collectgarbage("count")
    f()
    grown = grown + collectgarbage("count") - before
    collectgarbage("restart")
  end
  return math.floor(grown * 1024 / 3 + 0.5)
end

--- Let every timer due run.
function X.wait(m) m.__fireTimers() end

-- ── AceGUI's EditBox ─────────────────────────────────────────────────────────────────────────

local function hideButton(w)
  w.button:Hide()
  w.editbox:SetTextInsets(0, 0, 3, 3)
end

--- AceGUIWidget-EditBox.lua's methods and scripts, on the widget tests/fixture_skin_ace.lua dressed.
local function aceEditBox(m, w)
  local eb = w.editbox
  w.SetText = function(self, text)
    self.lasttext = text or ""
    eb:SetText(text or "")
    hideButton(self)
  end
  w.GetText = function() return eb:GetText() end
  w.SetMaxLetters = function(_, n) eb:SetMaxLetters(n or 0) end
  w.ClearFocus = function() eb:ClearFocus() end
  w.DisableButton = function(self, off)
    self.disablebutton = off
    if off then hideButton(self) end
  end
  w.OnAcquire = function(self)
    self:SetDisabled(false)
    self:SetText()
    self:DisableButton(false)
    self:SetMaxLetters(0)
  end
  w.OnRelease = function(self) self:ClearFocus() end
  eb:SetScript("OnTextChanged", function()
    if eb:GetText() == w.lasttext then return end
    w.lasttext = eb:GetText()
    if not w.disablebutton then
      w.button:Show()
      eb:SetTextInsets(0, 20, 3, 3)
    end
  end)
  eb:SetScript("OnEnterPressed", function()
    if not w:__fire("OnEnterPressed", eb:GetText()) then hideButton(w) end
  end)
  eb:SetScript("OnEscapePressed", function() eb:ClearFocus() end)
  eb:SetScript("OnReceiveDrag", function()
    local kind, _, name = m.GetCursorInfo()
    if not kind then return end
    w:SetText(name)
    w:__fire("OnEnterPressed", name)
    hideButton(w)
    eb:ClearFocus()
  end)
  w.__sbReal = true
end

--- Make every EditBox the pooled fake `ace` hands out behave as AceGUI's.
function X.realAce(m, ace)
  X.install(m)
  local create = ace.Create
  ace.Create = function(self, kind)
    local w = create(self, kind)
    if kind == "EditBox" and not w.__sbReal then
      aceEditBox(m, w)
      w:OnAcquire()
    end
    return w
  end
end

return X
