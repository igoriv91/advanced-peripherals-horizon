-- The player detector's areas and events, what a turtle's detectors say, and a clock to see whether a chunk stays loaded.
-- fourth areas | fourth events | fourth turtle | fourth clock; each writes /fourth-<part>.txt.
local part = ...
local out = fs.open("/fourth-" .. part .. ".txt", "w")
local function say(name, ...)
  local ok, text = pcall(textutils.serialise, { ... }, { compact = true })
  out.writeLine(name .. " " .. (ok and text or tostring(text)))
  out.flush()
end
local function try(name, f, ...) say(name, pcall(f, ...)) end

local function areas(who)
  local me = who.getOnlinePlayers()[1]
  local at = who.getPlayer(me)
  local function p(x, y, z) return { x = x, y = y, z = z } end
  local low, high = p(at.x - 2, at.y - 2, at.z - 2), p(at.x + 2, at.y + 2, at.z + 2)
  local far, farther = p(at.x + 50, at.y, at.z), p(at.x + 60, at.y + 9, at.z + 9)
  say("me", me, at.x, at.y, at.z)
  for _, near in ipairs { true, false } do
    local tag = near and " near" or " far"
    local range, size = near and 30 or 0.1, near and 60 or 0.1
    local a, b = near and low or far, near and high or farther
    try("getPlayersInRange" .. tag, who.getPlayersInRange, range)
    try("isPlayersInRange" .. tag, who.isPlayersInRange, range)
    try("isPlayerInRange" .. tag, who.isPlayerInRange, range, me)
    try("getPlayersInCoords" .. tag, who.getPlayersInCoords, a, b)
    try("isPlayersInCoords" .. tag, who.isPlayersInCoords, a, b)
    try("isPlayerInCoords" .. tag, who.isPlayerInCoords, a, b, me)
    try("getPlayersInCubic" .. tag, who.getPlayersInCubic, size, size, size)
    try("isPlayersInCubic" .. tag, who.isPlayersInCubic, size, size, size)
    try("isPlayerInCubic" .. tag, who.isPlayerInCubic, size, size, size, me)
  end
  try("somebody else", who.isPlayerInRange, 30, "nobody")
end

if part == "areas" then
  areas(peripheral.find("player_detector"))
elseif part == "events" then
  say("waiting")
  while true do
    local e = { os.pullEvent() }
    if e[1]:match("^player") then say("event", table.unpack(e)) end
  end
elseif part == "turtle" then -- the detectors are in a chest above it
  while turtle.suckUp() do end
  for _, kind in ipairs { "player_detector", "environment_detector" } do
    for slot = 1, 16 do
      local there = turtle.getItemDetail(slot)
      if there and there.name == "advancedperipherals:" .. kind then turtle.select(slot) try("equip " .. kind, turtle.equipLeft) break end
    end
    sleep(0.3)
    local p = peripheral.find(kind)
    say(kind, p ~= nil)
    if p and kind == "player_detector" then areas(p) end
    if p and kind == "environment_detector" then
      for _, m in ipairs { "getBiome", "getDimension", "getTime", "isRaining", "getSkyLightLevel" } do try(m, p[m]) end
      try("scanEntities", p.scanEntities, 8)
    end
  end
elseif part == "clock" then
  while true do say("tick", os.epoch("utc")) sleep(2) end
end
say("done")
out.close()
