-- tests/test_media_fonts.lua — the font inventory and its licenses: every face FONTS carries, the
-- file and the license text behind each, the notice its bytes carry, FONTS.md's record of it, and the
-- locale mask RegisterLSM offers it under. Peeled unchanged out of tests/test_media.lua (its section
-- "the skin faces and the Glass art (minor 6)", from the skin faces through the ruRU case) on
-- layout-§1's size band (LK-128 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP,
-- LibKa0s#128); the shared helpers are tests/fixture_media_files.lua's.

local T = _G.LK_TEST
local media = T.media
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local F = dofile("tests/fixture_media_files.lua")
local FONT_DIR = F.FONT_DIR
local FONT_COUNT, RU_COUNT = F.FONT_COUNT, F.RU_COUNT
local listing, localeLSM = F.listing, F.localeLSM

-- ── the skin faces (minor 6) ───────────────────────────────────────────────────────────────

-- The OFL faces the skins name (minor 8: a family per skin, the owner's round-5 notes), by
-- LSM key: the file behind each, its license, and whether it draws Cyrillic.
local SKIN_FACES = {
  ["Ka0s Nunito"]             = { file = "Nunito-Regular.ttf", license = "Nunito-OFL.txt", ru = true },
  ["Ka0s Nunito SemiBold"]    = { file = "Nunito-SemiBold.ttf", license = "Nunito-OFL.txt", ru = true },
  ["Ka0s Vollkorn"]           = { file = "Vollkorn-Regular.ttf", license = "Vollkorn-OFL.txt", ru = true },
  ["Ka0s Vollkorn Bold"]      = { file = "Vollkorn-Bold.ttf", license = "Vollkorn-OFL.txt", ru = true },
  ["Ka0s Bitter"]             = { file = "Bitter-Regular.ttf", license = "Bitter-OFL.txt", ru = true },
  ["Ka0s Bitter Bold"]        = { file = "Bitter-Bold.ttf", license = "Bitter-OFL.txt", ru = true },
  ["Ka0s Philosopher"]        = { file = "Philosopher-Regular.ttf", license = "Philosopher-OFL.txt", ru = true },
  ["Ka0s Philosopher Bold"]   = { file = "Philosopher-Bold.ttf", license = "Philosopher-OFL.txt", ru = true },
  ["Ka0s Fira Sans SemiBold"] = { file = "FiraSans-SemiBold.ttf", license = "FiraSans-OFL.txt", ru = true },
  ["Ka0s Fira Sans Medium"]   = { file = "FiraSans-Medium.ttf", license = "FiraSans-OFL.txt", ru = true },
  -- No skin names these; the owner's "keep all the older fonts" (minor 11) keeps them shipped.
  ["Ka0s Fira Sans"]          = { file = "FiraSans-Regular.ttf", license = "FiraSans-OFL.txt", ru = true },
  ["Ka0s Inter"]              = { file = "Inter-Regular.ttf", license = "Inter-OFL.txt", ru = true },
  ["Ka0s Inter SemiBold"]     = { file = "Inter-SemiBold.ttf", license = "Inter-OFL.txt", ru = true },
  ["Ka0s Oxanium SemiBold"]   = { file = "Oxanium-SemiBold.ttf", license = "Oxanium-OFL.txt" },
  ["Ka0s Oxanium Bold"]       = { file = "Oxanium-Bold.ttf", license = "Oxanium-OFL.txt" },
  ["Ka0s Atkinson"]           = { file = "AtkinsonHyperlegible-Regular.ttf",
                                  license = "AtkinsonHyperlegible-OFL.txt" },
  ["Ka0s Atkinson Bold"]      = { file = "AtkinsonHyperlegible-Bold.ttf",
                                  license = "AtkinsonHyperlegible-OFL.txt" },
  -- Minor 13: the Callout's display faces (LibKa0s-Callout-1.0), upstream's static files, unchanged.
  ["Ka0s Bebas Neue"]         = { file = "BebasNeue-Regular.ttf", license = "BebasNeue-OFL.txt" },
  ["Ka0s Russo One"]          = { file = "RussoOne-Regular.ttf", license = "RussoOne-OFL.txt", ru = true },
}

-- The families cut from a variable font upstream, whose license records the instancing.
local INSTANCED = { "Nunito-OFL.txt", "Vollkorn-OFL.txt", "Bitter-OFL.txt", "Oxanium-OFL.txt", "Inter-OFL.txt" }

-- The faces that ship under terms other than the OFL, each on a recorded owner ruling, by the file
-- that records its terms, with the phrases that file must carry verbatim. Minor 10: Prototype, whose
-- own name table says it is "freely distributed with Prototype.txt", so that text ships unchanged;
-- and Expressway, on the owner's ruling of 2026-10-30 ("Ship it anyways"), which overrides the
-- archive's EULA: the EULA and its quick guide ship beside it as the record of the terms it overrode.
-- `also` names a further terms file and its phrases; `ru` a face whose cmap has Cyrillic. R3-L6:
-- Ubuntu Regular under the Ubuntu font license, UFL 1.0, which allows redistribution and ships
-- verbatim. Its title is matched by a fragment: the license spells it the British way.
local NON_OFL = {
  ["Ubuntu-UFL.txt"] = {
    face = "Ka0s Ubuntu", file = "Ubuntu-Regular.ttf", ru = true,
    phrases = { "UBUNTU FONT LIC", "Version 1.0",
                "Each copy of the Font Software must contain the above copyright" },
    notice = "Copyright 2011 Canonical Ltd.",
  },
  ["Prototype.txt"] = {
    face = "Ka0s Prototype", file = "Prototype-Regular.ttf",
    phrases = { "free for personal use", "Please include this Prototype.txt file with any redistribution." },
    notice = "freely distributed with Prototype.txt",
  },
  ["Expressway-EULA.pdf"] = {
    face = "Ka0s Expressway", file = "Expressway-Bold.ttf", ru = true,
    phrases = { "Typodermic Font Software for Desktop End User License Agreement",
                "Desktop EULA version v260817" },
    notice = "(c) 2005 Typodermic",
    also = {
      ["Expressway-EULA-Guide.html"] = { "Free Desktop Font Quick Guide",
        "Embedding in an app, game, plug-in, program, or software product." },
    },
  },
}

-- The thirteen faces minor 11 adds (LK-F01, the owner's item 3), from the owner's WoW install. Open
-- Sans is Apache 2.0, whose text ships as a file of its own. The other eight have no license anyone can
-- ship, so `FONTS.md` records each one's name-table notice and the ruling it ships on; `notice` is
-- that notice as the file's own name table spells it, so a different cut goes red. `ru` as above.
local APACHE = "OpenSans-Apache-2.0.txt"
local RECORD = "FONTS.md"
local SEGOE = "Microsoft Corporation. All Rights Reserved"
local OPEN_SANS = "Google Corporation"
local RULED = {
  ["Ka0s Segoe UI"]          = { file = "SegoeUI-Regular.ttf", license = RECORD, notice = SEGOE, ru = true },
  ["Ka0s Segoe UI Bold"]     = { file = "SegoeUI-Bold.ttf", license = RECORD, notice = SEGOE, ru = true },
  ["Ka0s Segoe UI Light"]    = { file = "SegoeUI-Semilight.ttf", license = RECORD, notice = SEGOE, ru = true },
  ["Ka0s Segoe UI Semibold"] = { file = "SegoeUI-Semibold.ttf", license = RECORD, notice = SEGOE, ru = true },
  ["Ka0s Open Sans"]           = { file = "OpenSans-Regular.ttf", license = APACHE, notice = OPEN_SANS, ru = true },
  ["Ka0s Open Sans Bold"]      = { file = "OpenSans-Bold.ttf", license = APACHE, notice = OPEN_SANS, ru = true },
  ["Ka0s Open Sans Condensed"] = { file = "OpenSans-CondBold.ttf", license = APACHE, notice = OPEN_SANS, ru = true },
  ["Ka0s Open Sans Light"]     = { file = "OpenSans-Light.ttf", license = APACHE, notice = OPEN_SANS, ru = true },
  ["Ka0s Open Sans Semibold"]  = { file = "OpenSans-Semibold.ttf", license = APACHE, notice = OPEN_SANS, ru = true },
  ["Ka0s Emblem"]      = { file = "Emblem-Regular.ttf", license = RECORD, notice = "Weatherly Systems" },
  ["Ka0s Doris PP"]    = { file = "DorisPP-Bold.ttf", license = RECORD, notice = "Ares Software Corp" },
  ["Ka0s Avant Garde"] = { file = "AvantGarde-Regular.ttf", license = RECORD, notice = "ParaType, Inc.", ru = true },
}

--- Whether a TrueType name table carries `phrase`, in a Mac (single-byte) or Windows (UTF-16BE) record.
local function nameTableHas(body, phrase)
  return body:find(phrase, 1, true) ~= nil or body:find((phrase:gsub(".", "\0%0")), 1, true) ~= nil
end

test("media: FONTS carries every skin face beside JetBrains Mono", function()
  -- red under: minor 5, whose catalog was one monospace face; and minor 6's five, Barlow and Cinzel
  -- among them, which three skins shared. Minor 9 added Oxanium SemiBold and Bold, Ka0s Default's faces;
  -- minor 10 adds Fira Sans Medium and Prototype, and retires Oxanium and Fira Sans Regular.
  local n = 0
  for _ in pairs(media.FONTS) do n = n + 1 end
  assertEqual(n, FONT_COUNT, "JetBrains Mono and every skin face")
  for license, want in pairs(NON_OFL) do
    local entry = media.FONTS[want.face]
    assertTrue(entry ~= nil, "FONTS has no '" .. want.face .. "'")
    if entry then
      assertEqual(entry.file, want.file, want.face .. "'s file")
      assertEqual(entry.license, license, want.face .. "'s license")
      assertEqual(table.concat(entry.langmask or {}, ","), want.ru and "western,ruRU" or "western",
        want.face .. "'s locales, from its cmap")
    end
  end
  for _, faces in ipairs({ SKIN_FACES, RULED }) do
    for name, want in pairs(faces) do
      local entry = media.FONTS[name]
      assertTrue(entry ~= nil, "FONTS has no '" .. name .. "'")
      if entry then
        assertEqual(entry.file, want.file, name .. "'s file")
        assertEqual(entry.license, want.license, name .. "'s license")
      end
    end
  end
end)

test("media: each face names its own locales, and only a face with Cyrillic reaches ruRU", function()
  -- red under: minor 5's one global western+ruRU mask. Atkinson has no Cyrillic, so flagging it ruRU
  -- would draw a Russian player's text as boxes; the six families minor 8 adds all have it.
  for name, entry in pairs(media.FONTS) do
    assertTrue(type(entry.langmask) == "table" and #entry.langmask > 0,
      name .. " carries no langmask list")
  end
  assertEqual(table.concat(media.FONTS["JetBrains Mono"].langmask or {}, ","), "western,ruRU")
  for _, faces in ipairs({ SKIN_FACES, RULED }) do
    for name, want in pairs(faces) do
      local entry = media.FONTS[name] or {}
      assertEqual(table.concat(entry.langmask or {}, ","), want.ru and "western,ruRU" or "western",
        name .. "'s locales")
    end
  end
end)

local function readFile(path)
  local fh = io.open(path, "rb")
  if not fh then return nil end
  local body = fh:read("*a")
  fh:close()
  return body
end

test("media: every OFL face ships with its license text beside it", function()
  -- red under: minor 10 before NON_OFL, where Prototype.txt is the author's text, not the OFL. A
  -- face off the OFL is let through by its license file's name only, never by a missing check.
  for name, entry in pairs(media.FONTS) do
    local body = readFile(FONT_DIR .. "/" .. entry.license)
    assertTrue(body ~= nil, name .. ": " .. entry.license .. " is missing")
    if body and not NON_OFL[entry.license] and entry.license ~= RECORD and entry.license ~= APACHE then
      assertTrue(body:find("SIL Open Font License, Version 1.1", 1, true) ~= nil,
        entry.license .. " is not the OFL 1.1 text")
    end
  end
  -- Three families ship as static instances cut from upstream's variable fonts; their licenses say so.
  for _, license in ipairs(INSTANCED) do
    local fh = io.open(FONT_DIR .. "/" .. license, "rb")
    local body = fh and fh:read("*a") or ""
    if fh then fh:close() end
    assertTrue(body:find("static instances", 1, true) ~= nil, license .. " does not record the instancing")
  end
end)

test("media: a face off the OFL ships its author's terms verbatim, and the face says the same", function()
  -- Prototype's name table ties its distribution to Prototype.txt; both halves are checked, so a
  -- replaced text or a different cut of the face goes red rather than shipping on a stale ruling.
  -- Expressway's EULA (a PDF, read for its metadata's title and version) and its guide likewise.
  for license, want in pairs(NON_OFL) do
    local terms = { [license] = want.phrases }
    for name, phrases in pairs(want.also or {}) do terms[name] = phrases end
    for name, phrases in pairs(terms) do
      local body = readFile(FONT_DIR .. "/" .. name)
      assertTrue(body ~= nil, name .. " is missing")
      body = body or ""
      for _, phrase in ipairs(phrases) do
        assertTrue(body:find(phrase, 1, true) ~= nil, name .. " lacks \"" .. phrase .. "\"")
      end
      assertTrue(body:find("SIL Open Font License", 1, true) == nil, name .. " is not the OFL")
    end
    local face = readFile(FONT_DIR .. "/" .. want.file) or ""
    assertTrue(face:find(want.notice, 1, true) ~= nil, want.file .. "'s name table lacks its notice")
  end
end)

test("media: Open Sans ships the Apache 2.0 text, and each new face's bytes carry the notice recorded for it", function()
  -- red under: a different cut of a face swapped in under the same name, whose ruling would be stale
  local body = readFile(FONT_DIR .. "/" .. APACHE) or ""
  assertTrue(body:find("Apache License", 1, true) ~= nil, APACHE .. " is not the Apache text")
  assertTrue(body:find("Version 2.0, January 2004", 1, true) ~= nil, APACHE .. " is not version 2.0")
  for name, want in pairs(RULED) do
    local face = readFile(FONT_DIR .. "/" .. want.file) or ""
    assertTrue(face ~= "", want.file .. " is missing")
    assertTrue(nameTableHas(face, want.notice), name .. "'s name table lacks \"" .. want.notice .. "\"")
  end
end)

-- The Callout's faces (minor 13), by file: the copyright notice upstream's name table carries. Russo One
-- reserves its name under the OFL, so a modified (instanced or renamed) copy may not ship under it:
-- each must be upstream's static file, with no variation table.
local CALLOUT_FACES = {
  ["BebasNeue-Regular.ttf"] = { license = "BebasNeue-OFL.txt", notice = "The Bebas Neue Project Authors" },
  ["RussoOne-Regular.ttf"]  = { license = "RussoOne-OFL.txt", notice = "Jovanny Lemonad" },
}

--- The table tags of a TrueType file's table directory, as a set.
local function tableTags(body)
  local tags = {}
  local hi, lo = body:byte(5, 6)
  for i = 0, (hi or 0) * 256 + (lo or 0) - 1 do
    tags[body:sub(13 + i * 16, 16 + i * 16)] = true
  end
  return tags
end

test("media: the Callout faces are upstream's static files, unchanged, under their own names", function()
  -- red under: an instanced or renamed Russo One, which the reserved name "Russo" forbids shipping as
  -- Russo One, a variable cut, or a different face swapped in under the same file
  for file, want in pairs(CALLOUT_FACES) do
    local face = readFile(FONT_DIR .. "/" .. file) or ""
    assertTrue(face ~= "", file .. " is missing")
    local tags = tableTags(face)
    assertTrue(tags.glyf == true, file .. " is not a TrueType face")
    assertTrue(tags.fvar == nil, file .. " is a variable font")
    assertTrue(nameTableHas(face, want.notice), file .. "'s name table lacks \"" .. want.notice .. "\"")
    local license = readFile(FONT_DIR .. "/" .. want.license) or ""
    assertTrue(license:find("SIL Open Font License, Version 1.1", 1, true) ~= nil, want.license .. " is not the OFL")
    assertTrue(license:find("static instances", 1, true) == nil, want.license .. " records an instancing")
  end
end)

test("media: Ka0s Friz Quadrata TT is gone: no key, no file, no record", function()
  -- R3-L7. red under: the face, its file or its record left behind, so a pick still lists it, or a
  -- shipped file no key names.
  assertTrue(media.FONTS["Ka0s Friz Quadrata TT"] == nil, "FONTS names it")
  local files = listing(FONT_DIR) or {}
  assertTrue(files["FrizQuadrataTT-Regular.ttf"] == nil, "its file ships")
  local record = readFile(FONT_DIR .. "/" .. RECORD) or ""
  assertTrue(record:find("FrizQuadrataTT", 1, true) == nil, RECORD .. " still records its file")
  assertTrue(record:find("Ka0s Friz Quadrata TT", 1, true) == nil, RECORD .. " still names its key")
end)

test("media: FONTS.md records every shipped face by file, and the notice of each new one", function()
  -- red under: a face added without its record; D-12 moved this record out of the README
  local record = readFile(FONT_DIR .. "/" .. RECORD) or ""
  assertTrue(record ~= "", RECORD .. " is missing")
  for name, entry in pairs(media.FONTS) do
    assertTrue(record:find(entry.file, 1, true) ~= nil, RECORD .. " does not record " .. name)
    if entry.license ~= RECORD then
      assertTrue(record:find(entry.license, 1, true) ~= nil, RECORD .. " does not name " .. entry.license)
    end
  end
  for _, want in pairs(RULED) do
    assertTrue(record:find(want.notice, 1, true) ~= nil, RECORD .. " lacks \"" .. want.notice .. "\"")
  end
end)

test("media: the README points at FONTS.md and carries no font license or credit of its own", function()
  -- red under: font terms growing back into the README beside the record D-12 made their one home
  local readme = readFile("README.md") or ""
  assertTrue(readme ~= "", "README.md is missing")
  assertTrue(readme:find("media/fonts/FONTS.md", 1, true) ~= nil, "the README does not name the record")
  for _, phrase in ipairs{ "-OFL.txt", "SIL OFL", "Prototype.txt", "Expressway-EULA", "Apache", "Typodermic" } do
    assertTrue(readme:find(phrase, 1, true) == nil, "the README still says " .. phrase)
  end
end)

test("media: RegisterLSM('X') registers 'Ka0s Nunito' under X's own libs folder, each face with its mask", function()
  -- The path is built from the host's name: a vendored copy cannot know its own folder.
  local store, masks = {}, {}
  T.mocks.__libs["LibSharedMedia-3.0"] = localeLSM(128, store, masks)
  local fonts = media.RegisterLSM("X")
  T.mocks.__libs["LibSharedMedia-3.0"] = nil
  assertEqual(store.font and store.font["Ka0s Nunito"],
    "Interface\\AddOns\\X\\libs\\LibKa0s\\media\\fonts\\Nunito-Regular.ttf")
  for name, want in pairs(SKIN_FACES) do
    assertEqual(masks[name], want.ru and 128 + 2 or 128, name .. "'s mask")
    assertEqual(store.font[name], "Interface\\AddOns\\X\\libs\\LibKa0s\\media\\fonts\\" .. want.file)
  end
  assertEqual(masks["JetBrains Mono"], 128 + 2, "JetBrains Mono keeps western + ruRU")
  for _, want in pairs(NON_OFL) do
    assertEqual(masks[want.face], want.ru and 128 + 2 or 128, want.face .. "'s mask")
    assertEqual(store.font[want.face], "Interface\\AddOns\\X\\libs\\LibKa0s\\media\\fonts\\" .. want.file)
  end
  for name, want in pairs(RULED) do
    assertEqual(masks[name], want.ru and 128 + 2 or 128, name .. "'s mask")
    assertEqual(store.font[name], "Interface\\AddOns\\X\\libs\\LibKa0s\\media\\fonts\\" .. want.file)
  end
  assertEqual(fonts, FONT_COUNT)
end)

test("media: a ruRU client keeps every Cyrillic face and is refused the western-only ones", function()
  local store, masks = {}, {}
  T.mocks.__libs["LibSharedMedia-3.0"] = localeLSM(2, store, masks)
  local fonts = media.RegisterLSM("X")
  T.mocks.__libs["LibSharedMedia-3.0"] = nil
  assertEqual(fonts, RU_COUNT, "JetBrains Mono and the Cyrillic faces land on ruRU")
  assertTrue(store.font["Ka0s Atkinson"] == nil, "a western-only face landed on ruRU")
  assertTrue(store.font["Ka0s Prototype"] == nil, "Prototype, western only, landed on ruRU")
  assertTrue(store.font["Ka0s Nunito"] ~= nil, "a Cyrillic face was refused on ruRU")
  assertTrue(store.font["Ka0s Expressway"] ~= nil, "Expressway, whose cmap has Cyrillic, was refused on ruRU")
  assertTrue(store.font["Ka0s Segoe UI Semibold"] ~= nil, "Segoe UI, whose cmap has Cyrillic, was refused on ruRU")
  assertTrue(store.font["Ka0s Ubuntu"] ~= nil, "Ubuntu, whose cmap has Cyrillic, was refused on ruRU")
end)
