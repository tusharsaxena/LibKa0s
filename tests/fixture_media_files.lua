-- tests/fixture_media_files.lua — what the two LibKa0s-Media-1.0 file suites share
-- (tests/test_media.lua and tests/test_media_fonts.lua): the payload's media folders, how many faces
-- FONTS ships, a directory listing and a locale-aware LibSharedMedia fake. Moved out of
-- tests/test_media.lua unchanged when its font inventory and license section peeled to a suite of
-- its own (LK-128 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP, LibKa0s#128), so the
-- face counts stay one number in one place.
--
-- Loaded as `dofile("tests/fixture_media_files.lua")`. Holds no state.

local F = {}

F.ICON_DIR = "LibKa0s/media/icons"
F.FONT_DIR = "LibKa0s/media/fonts"

-- How many faces FONTS ships, and how many of them draw Cyrillic and so land on a ruRU client. Every
-- count below reads these, so a payload change moves two numbers here rather than one per case.
-- Minor 10: JetBrains Mono and fourteen skin faces (Oxanium's two, Fira Sans Regular and Inter's two
-- left; Fira Sans Medium, Prototype and Expressway came), of which eleven and JetBrains Mono draw
-- Cyrillic. Minor 11 adds thirteen (LK-F01): Segoe UI's four, Open Sans's five and Avant Garde draw
-- Cyrillic, Friz Quadrata, Emblem and Doris PP do not. And the five minor 10 retired come back, since
-- v1.81.0 shipped them and every older face stays: Inter's two and Fira Sans Regular draw Cyrillic.
-- R3-L6 adds Ubuntu Regular, WoW Default's face, under the Ubuntu font license (UFL 1.0); it draws Cyrillic.
-- R3-L7 deletes Ka0s Friz Quadrata TT, western only: no skin draws it, and a stored pick moves to Ubuntu.
-- Minor 13 adds the Callout's two display faces: Russo One draws Cyrillic, Bebas Neue does not.
F.FONT_COUNT, F.RU_COUNT = 35, 27

--- The basenames on disk under `dir`, as a set. Lua 5.1 has no directory API and this repo does not
--- depend on LuaFileSystem, so the listing shells out — the same bargain tests/_kit/vendor_sync.lua
--- strikes for the same reason.
function F.listing(dir)
  local names = {}
  local pipe = io.popen(('ls -A "%s" 2>/dev/null'):format(dir))
  if not pipe then return nil end
  for line in pipe:lines() do
    local name = line:gsub("[\r\n]+$", "")
    if name ~= "" then names[name] = true end
  end
  pipe:close()
  return names
end

--- A LibSharedMedia fake that behaves as the real one does on a NON-WESTERN client: a font with no
--- langmask is refused (LibSharedMedia-3.0's `Register` returns false and stores nothing), and so is
--- a font whose mask lacks the client's locale bit. `clientBit` is that bit (2 for ruRU, 1 for
--- koKR, 128 for a western client), `store` records what actually landed, which `IsValid` reads,
--- and `masks` records the langmask each font was offered.
function F.localeLSM(clientBit, store, masks)
  return {
    MediaType = { FONT = "font", STATUSBAR = "statusbar" },
    LOCALE_BIT_koKR = 1, LOCALE_BIT_ruRU = 2, LOCALE_BIT_zhCN = 4, LOCALE_BIT_zhTW = 8,
    LOCALE_BIT_western = 128,
    Register = function(_, kind, key, path, langmask)
      if kind == "font" then
        masks[key] = langmask or "none"
        if not langmask or math.floor(langmask / clientBit) % 2 ~= 1 then return false end
      end
      store[kind] = store[kind] or {}
      if store[kind][key] then return false end
      store[kind][key] = path
      return true
    end,
    IsValid = function(_, kind, key)
      return store[kind] ~= nil and store[kind][key] ~= nil
    end,
  }
end

return F
