-- tests/fixture_feed_style.lua -- what the two LibKa0s-Feed-1.0 look suites share
-- (tests/test_feed_style.lua and tests/test_feed_style_43.lua): the skinned bench, the region and
-- string readers, the facade spy and the countdown bar's bench. Moved out of tests/test_feed_style.lua
-- unchanged when its Loot History #43 cases peeled to a suite of their own (LKA-4 of
-- Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP, layout-§1's size band).
--
-- Loaded as `dofile("tests/fixture_feed_style.lua")`; answers the table FS, whose `F` is the
-- tests/fixture_feed.lua bench both suites drive.

local F = dofile("tests/fixture_feed.lua")
local FS = { F = F }

local OWNER = "FeedHost"

--- Content that copies the payload into the spec: plain fields as given, `lines` into the spec's own
--- three line tables.
local function copyContent(spec, payload)
  for k, v in pairs(payload) do
    if k == "lines" then
      for i, part in ipairs(v) do
        for pk, pv in pairs(part) do spec.lines[i][pk] = pv end
      end
    else
      spec[k] = v
    end
  end
end

--- A feed on the skinned bench, its owner registered (unless `unregistered`). Answers the feed,
--- the environment, the Skin major and the owner's facade.
local function skinned(d, unregistered)
  d = d or {}
  d.owner = d.owner or OWNER
  d.content = d.content or copyContent
  d.motion = d.motion or { smooth = false }
  local feed, m = F.feed(d, { skinned = true })
  local Skin = m.LibStub("LibKa0s-Skin-1.0")
  local S = nil
  if not unregistered then S = Skin:RegisterOwner(d.owner) or Skin:For(d.owner) end
  return feed, m, Skin, S
end

--- The row frame on screen nearest the anchor.
local function row(feed) return F.rows(feed)[1] end

--- The row's regions of `kind` in `layer` (and `sublevel` when given).
local function regions(frame, kind, layer, sublevel)
  local out = {}
  for _, r in ipairs({ frame:GetRegions() }) do
    if r:GetObjectType() == kind and (layer == nil or select(1, r:GetDrawLayer()) == layer)
      and (sublevel == nil or select(2, r:GetDrawLayer()) == sublevel) then
      out[#out + 1] = r
    end
  end
  return out
end

local function rgba(c) return ("%.2f,%.2f,%.2f,%.2f"):format(c[1], c[2], c[3], c[4] or 1) end

--- The row's title string: the one whose text is `title`.
local function stringTitled(frame, title)
  for _, fs in ipairs(regions(frame, "FontString")) do
    if fs:GetText() == title then return fs end
  end
  return nil
end

--- Wrap facade member `name` with a recorder; answers the call list.
local function spy(S, name)
  local calls, fn = {}, S[name]
  S[name] = function(...)
    local call = { n = select("#", ...), ... }
    for i = 1, call.n do   -- a shallow copy of each table argument: a caller may reuse its opts
      if type(call[i]) == "table" and not call[i].GetObjectType then
        local copy = {}
        for k, v in pairs(call[i]) do copy[k] = v end
        call[i] = copy
      end
    end
    calls[#calls + 1] = call
    return fn(...)
  end
  return calls
end

--- The row's bar (ARTWORK, not the track's sublevel) and its track (ARTWORK -1), or nil.
local function barParts(frame)
  local bar, track
  for _, t in ipairs(regions(frame, "Texture", "ARTWORK")) do
    if select(2, t:GetDrawLayer()) == -1 then track = track or t else bar = bar or t end
  end
  return bar, track
end

--- A plain feed whose style is `style` (a table the case may swap: the descriptor reads it through a
--- getter), one row pushed and stepped until `left` of its hold is left (0.6 by default, so neither
--- direction's width sits on a rounding edge).
local function barFeed(style, left)
  local box = { style = style or {} }
  local feed, m, _, Feed = F.feed({ content = copyContent, style = function() return box.style end,
    motion = { timerBar = true, smooth = false } })
  feed:Push("a", { title = "A" })
  for _ = 1, 10 do F.step(feed, Feed.ENTER_TIME / 10) end
  F.settle(feed, Feed.HOLD * (1 - (left or 0.6)))
  return feed, m, Feed, box
end


--- Every string of `frame` answers a width of `per` px for each byte of its text.
local function measured(frame, per)
  for _, fs in ipairs(regions(frame, "FontString")) do
    rawset(fs, "GetUnboundedStringWidth", function(self) return #(self:GetText() or "") * per end)
  end
end

FS.OWNER, FS.copyContent, FS.skinned, FS.row = OWNER, copyContent, skinned, row
FS.regions, FS.rgba, FS.stringTitled, FS.spy = regions, rgba, stringTitled, spy
FS.barParts, FS.barFeed, FS.measured = barParts, barFeed, measured

return FS
