-- Tries the first four peripherals in the game, and writes what they answer in /first.txt.
local out = fs.open("/first.txt", "w")
local function say(name, ...)
  local ok, text = pcall(textutils.serialise, { ... }, { compact = true })
  out.writeLine(name .. " " .. (ok and text or tostring(text)))
  out.flush()
end
local function try(name, f, ...) say(name, pcall(f, ...)) end

say("names", peripheral.getNames())
local env, geo, who, chat = peripheral.find("environment_detector"), peripheral.find("geo_scanner"), peripheral.find("player_detector"), peripheral.find("chat_box")
if env then
  for _, m in ipairs { "getBiome", "getBlockLightLevel", "getDayLightLevel", "getSkyLightLevel", "getDimension", "getDimensionPaN", "getDimensionProvider",
    "getMoonId", "getMoonName", "getTime", "isRaining", "isSunny", "isThunder", "isSlimeChunk", "listDimensions" } do try(m, env[m]) end
  try("isDimension", env.isDimension, "overworld")
  try("scanEntities", env.scanEntities, 8)
  try("scanEntities again", env.scanEntities, 8)
end
if geo then
  try("cost", geo.cost, 16)
  local ok, found, why = pcall(geo.scan, 2)
  say("scan", ok, type(found) == "table" and #found, type(found) == "table" and found[1] or found, why)
  sleep(2.1)
  try("scan 9", geo.scan, 9)
  try("chunkAnalyze", geo.chunkAnalyze)
end
if who then
  try("getOnlinePlayers", who.getOnlinePlayers)
  local me = who.getOnlinePlayers()[1]
  try("getPlayer", who.getPlayer, me)
  try("getPlayersInRange", who.getPlayersInRange, 10)
  try("isPlayerInCubic", who.isPlayerInCubic, 20, 20, 20, me)
  try("isPlayersInRange 0", who.isPlayersInRange, 0)
  if chat then
    try("sendMessage", chat.sendMessage, "&aHello world!", "Box", "<>", "&b")
    try("too soon", chat.sendMessage, "again")
    sleep(1.1)
    try("formatted", chat.sendFormattedMessageToPlayer, '[{"text":"Click "},{"text":"here","underlined":true,"color":"aqua","clickEvent":{"action":"open_url","value":"https://example.com/"}}]', me)
    sleep(1.1)
    try("toast", chat.sendToastToPlayer, "I will chat box you", "Hello", me, "&4&lBoxi", "()", "&c&l")
    sleep(1.1)
    try("brackets", chat.sendMessage, "x", "y", "(")
  end
end
say("waiting")
local stop = os.startTimer(120)
while true do
  local e = { os.pullEvent() }
  if e[1] == "timer" and e[2] == stop then break end
  if e[1] == "chat" or e[1]:match("^player") then say("event", table.unpack(e)) end
end
out.close()
