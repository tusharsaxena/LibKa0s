-- tests/fixture_tooltip_block.lua — a fake client tooltip for LibKa0s-TooltipBlock-1.0's suites
-- (LK-124B of Ka0sAddonsCommonTasks docs/2026-11-30-LIBKA0S_ISSUES_112_125). The kit's frame mock
-- has no tooltip lines, so this fixture models just what the block reads and writes: named lines
-- whose font strings are the `<name>TextLeft<n>` / `<name>TextRight<n>` globals, reused across
-- fills as the client's are; a font object per string; textures with points; HookScript / HasScript
-- with OnHide and OnTooltipCleared fired by Hide and ClearLines, and OnShow fired by a Show of a
-- hidden tooltip (every Show counted in `__showCalls`); the width and spacing setters; and
-- CreateFont, TooltipDataProcessor and Enum.TooltipDataType installed on demand and restored.
--
-- Returns F: F.font(face, size, flags), F.tip(opts), F.install(opts) -> restore, F.counter.

local F = {}

local seq = 0

--- A font object: GetFont / SetFont, a shadow and a justification.
function F.font(face, size, flags, name)
  local o = { __face = face, __size = size, __flags = flags or "", __name = name,
              __shadowX = 1, __shadowY = -1, __shadow = { 0, 0, 0, 1 }, __justify = "LEFT", __sets = 0 }
  function o:GetFont() return self.__face, self.__size, self.__flags end
  function o:SetFont(f, s, fl) self.__face, self.__size, self.__flags = f, s, fl; self.__sets = self.__sets + 1 end
  function o:GetShadowOffset() return self.__shadowX, self.__shadowY end
  function o:SetShadowOffset(x, y) self.__shadowX, self.__shadowY = x, y end
  function o:GetShadowColor() local c = self.__shadow; return c[1], c[2], c[3], c[4] end
  function o:SetShadowColor(r, g, b, a) self.__shadow = { r, g, b, a } end
  function o:GetJustifyH() return self.__justify end
  function o:SetJustifyH(j) self.__justify = j end
  return o
end

-- A font string drawn in `obj`; an explicit SetFont beats the object, as the client's does.
local function fontString(obj)
  local fs = { __obj = obj, __shown = true, __setFonts = 0 }
  function fs:GetFont()
    if self.__own then return self.__own[1], self.__own[2], self.__own[3] end
    if not self.__obj then return nil end
    return self.__obj:GetFont()
  end
  function fs:SetFont(f, s, fl) self.__own = { f, s, fl }; self.__setFonts = self.__setFonts + 1 end
  function fs:GetFontObject() return self.__obj end
  function fs:SetFontObject(o) self.__obj = o end
  function fs:SetText(t) self.__text = t end
  return fs
end

-- A region (texture or host frame) that records its points, size, color and visibility.
local function region()
  local r = { __points = {}, __shown = true, __sets = 0 }
  function r:SetTexture(t) self.__texture = t end
  function r:SetAlpha(a) self.__alpha = a end
  function r:SetVertexColor(cr, cg, cb, ca) self.__color = { cr, cg, cb, ca } end
  function r:SetSnapToPixelGrid(b) self.__snap = b end
  function r:SetTexelSnappingBias(v) self.__bias = v end
  function r:SetHeight(h) self.__height = h; self.__sets = self.__sets + 1 end
  function r:ClearAllPoints() self.__points = {}; self.__sets = self.__sets + 1 end
  function r:SetPoint(p, rel, rp, x, y)
    self.__points[#self.__points + 1] = { point = p, rel = rel, relPoint = rp, x = x, y = y }
    self.__sets = self.__sets + 1
  end
  function r:Show() self.__shown = true end
  function r:Hide() self.__shown = false end
  function r:IsShown() return self.__shown end
  return r
end
F.region = region

--- A tooltip named `opts.name` (unique by default). opts: forbidden, noCleared (HasScript answers
--- false for OnTooltipCleared), unnamed, secretLines (NumLines answers `opts.secretLines`), font
--- (the lines' font object), noCreateTexture, hidden (made hidden), showFires (every Show fires
--- OnShow, a shown tooltip's too, to prove a re-entry guard).
function F.tip(opts)
  opts = opts or {}
  seq = seq + 1
  local name = opts.name or ("FakeBlockTooltip" .. seq)
  local font = opts.font or F.font("Fonts\\FRIZQT__.TTF", 12, "")
  local t = { __name = name, __n = 0, __hooks = {}, __shown = not opts.hidden, __textures = {}, __lines = {},
              __showCalls = 0,
              __minWidth = nil, __spacing = nil, __font = font, forbidden = opts.forbidden }
  function t:GetName() if opts.unnamed then return nil end return opts.secretName or self.__name end
  function t:IsForbidden() return self.forbidden == true end
  function t.GetObjectType(_) return "GameTooltip" end
  function t:GetEffectiveScale() return self.__scale or 1 end
  function t:IsShown() return self.__shown end
  function t:NumLines()
    if opts.secretLines then return opts.secretLines end
    return self.__n
  end
  local function line(k, side)
    local g = name .. side .. k
    if not rawget(_G, g) then rawset(_G, g, fontString(font)) end
    return rawget(_G, g)
  end
  function t:AddLine(text, r, g, b, wrap)
    self.__n = self.__n + 1
    line(self.__n, "TextLeft").__text = text
    self.__lines[self.__n] = { text = text, r = r, g = g, b = b, wrap = wrap }
  end
  function t:AddDoubleLine(l, rt, lr, lg, lb, rr, rg, rb)
    self.__n = self.__n + 1
    line(self.__n, "TextLeft").__text = l
    line(self.__n, "TextRight").__text = rt
    self.__lines[self.__n] = { text = l, right = rt, r = lr, g = lg, b = lb, rr = rr, rg = rg, rb = rb }
  end
  function t.HasScript(_, s)
    if s == "OnTooltipCleared" then return not opts.noCleared end
    return s == "OnHide" or s == "OnShow"
  end
  function t:HookScript(s, fn)
    self.__hooks[s] = self.__hooks[s] or {}
    local list = self.__hooks[s]
    list[#list + 1] = fn
  end
  local function fire(self, s)
    for _, fn in ipairs(self.__hooks[s] or {}) do fn(self) end
  end
  function t:ClearLines() self.__n = 0; self.__lines = {}; fire(self, "OnTooltipCleared") end
  function t:Hide() self.__shown = false; fire(self, "OnHide") end
  function t:Show()
    local was = self.__shown
    self.__shown = true
    self.__showCalls = self.__showCalls + 1
    if opts.showFires or not was then fire(self, "OnShow") end
  end
  if not opts.noCreateTexture then
    function t:CreateTexture(_, layer)
      local tex = region()
      tex.__layer = layer
      self.__textures[#self.__textures + 1] = tex
      return tex
    end
  end
  function t:SetMinimumWidth(w) self.__minWidth = w end
  function t:SetCustomLineSpacing(s) self.__spacing = s end
  function t:GetItem() return nil, self.__link end
  --- The line `k` font strings (made when absent).
  function t.Left(_, k) return line(k, "TextLeft") end
  function t.Right(_, k) return line(k, "TextRight") end
  --- Every global this tooltip made, removed.
  function t.Dispose(_)
    for k = 1, 64 do
      rawset(_G, name .. "TextLeft" .. k, nil)
      rawset(_G, name .. "TextRight" .. k, nil)
    end
  end
  return t
end

--- Install, in the loader's mock table `mocks` (which library chunks read before _G), CreateFont
--- (counting its calls in F.counter.fonts; opts.noFonts removes it), and with opts.tdp a
--- TooltipDataProcessor recording its post calls in `F.postCalls` and an Enum (a copy of the mock's)
--- whose TooltipDataType is opts.types (default Item = 0, Currency = 21). Returns a restore function
--- that puts back every value it replaced.
F.counter = { fonts = 0 }
function F.install(mocks, opts)
  opts = opts or {}
  local saved = { CreateFont = mocks.CreateFont, TooltipDataProcessor = mocks.TooltipDataProcessor,
                  Enum = mocks.Enum }
  F.counter.fonts = 0
  F.created = {}
  if not opts.noFonts then
    mocks.CreateFont = function(fname)
      F.counter.fonts = F.counter.fonts + 1
      local o = F.font(nil, nil, nil, fname)
      F.created[#F.created + 1] = o
      return o
    end
  else
    mocks.CreateFont = false
  end
  F.postCalls = {}
  if opts.tdp then
    mocks.TooltipDataProcessor = {
      AddTooltipPostCall = function(kind, fn) F.postCalls[#F.postCalls + 1] = { kind = kind, fn = fn } end,
    }
    local enum = {}
    for k, v in pairs(saved.Enum or {}) do enum[k] = v end
    enum.TooltipDataType = opts.types or { Item = 0, Currency = 21 }
    mocks.Enum = enum
  else
    mocks.TooltipDataProcessor = false
  end
  return function()
    for k in pairs(saved) do mocks[k] = saved[k] end
  end
end

--- Fire every post call registered for `kind` with (tip, data).
function F.post(kind, tip, data)
  for _, pc in ipairs(F.postCalls) do
    if pc.kind == kind then pc.fn(tip, data) end
  end
end

return F
