-- Tries the block reader, NBT storage, energy detector and inventory manager, and writes what they answer in /second.txt.
-- The block reader looks at a chest; the manager has the player's memory card and a chest on its top.
local out = fs.open("/second.txt", "w")
local function say(name, ...)
  local ok, text = pcall(textutils.serialise, { ... }, { compact = true })
  out.writeLine(name .. " " .. (ok and text or tostring(text)))
  out.flush()
end
local function try(name, f, ...) say(name, pcall(f, ...)) end

say("names", peripheral.getNames())
local reader, nbt = peripheral.find("block_reader"), peripheral.find("nbt_storage")
local energy, inv = peripheral.find("energy_detector"), peripheral.find("inventory_manager")
if reader then
  for _, m in ipairs { "getBlockName", "getBlockStates", "isTileEntity", "getBlockData" } do try(m, reader[m]) end
end
if nbt then
  try("read what was left", nbt.read)
  try("writeTable", nbt.writeTable, { name = "x", list = { 1, 2, 3 }, inner = { half = 0.5, yes = true } })
  try("read", nbt.read)
  try("bad json", nbt.writeJson, "[1]")
  try("writeJson", nbt.writeJson, '{"from":"json","n":[1,2.5]}')
  try("read", nbt.read)
  try("too big", nbt.writeTable, { a = ("x"):rep(1048577) })
end
if energy then
  try("limit", energy.getTransferRateLimit)
  try("set limit", energy.setTransferRateLimit, 50)
  try("limit", energy.getTransferRateLimit)
  try("rate", energy.getTransferRate)
end
if inv then
  for _, m in ipairs { "getOwner", "getItems", "getArmor", "getItemInHand", "getItemInOffHand", "isPlayerEquipped", "getFreeSlot", "isSpaceAvailable", "getEmptySpace" } do
    try(m, inv[m])
  end
  try("isWearing 103", inv.isWearing, 103)
  try("take 5 dirt", inv.removeItemFromPlayer, "top", { name = "minecraft:dirt", count = 5 })
  try("take logs by tag", inv.removeItemFromPlayer, "up", { name = "#minecraft:logs", count = 3 })
  try("give 2 dirt to slot 20", inv.addItemToPlayer, "top", { name = "minecraft:dirt", count = 2, toSlot = 20 })
  try("nothing there", inv.addItemToPlayer, "bottom", {})
  try("bad direction", inv.addItemToPlayer, "inside", {})
end
out.close()
