-- Tries what a turtle can wear, a part at a time, and writes what it answers in /third-<part>.txt.
-- A chest above the turtle has: weak, end, husbandry and overpowered weak cores, chunk controller, an iron pickaxe, shears, fence gates, coal,
-- geo scanner, chat box, and Energized Power's creative battery.
local part = ...
local out = fs.open("/third-" .. part .. ".txt", "w")
local function say(name, ...)
  local ok, text = pcall(textutils.serialise, { ... }, { compact = true })
  out.writeLine(name .. " " .. (ok and text or tostring(text)))
  out.flush()
end
local function try(name, f, ...)
  if not f then return say(name, "no such function") end
  say(name, pcall(f, ...))
end
local function find(item)
  for slot = 1, 16 do
    local there = turtle.getItemDetail(slot)
    if there and there.name:find(item, 1, true) then turtle.select(slot) return true end
  end
  say("missing", item)
end
local function wear(item, kind)
  if find(item) then try("equip " .. item, turtle.equipLeft) end
  sleep(0.3)
  return peripheral.find(kind) or error("no " .. kind)
end

local parts = {}

function parts.weak()
  while turtle.suckUp() do end
  if find("coal") then turtle.refuel() end
  local core = wear("advancedperipherals:weak_automata_core", "weak_automata")
  for _, m in ipairs { "getFuelLevel", "getFuelMaxLevel", "getFuelConsumptionRate", "getConfiguration", "lookAtBlock", "lookAtEntity" } do try(m, core[m]) end
  find("iron_pickaxe")
  try("digBlock", core.digBlock)
  try("cooldown", core.getDigCooldown)
  try("too soon", core.digBlock)
  say("pickaxe", turtle.getItemDetail(turtle.getSelectedSlot(), true))
  sleep(0.5)
  try("scanItems", core.scanItems)
  try("collect another", core.collectSpecificItem, "minecraft:dirt")
  try("collectItems", core.collectItems)
  try("scanItems", core.scanItems)
  find("fence_gate")
  try("place", turtle.place)
  find("shears")
  try("useOnBlock", core.useOnBlock)
  try("lookAtBlock", core.lookAtBlock)
  turtle.dig()
  try("rate 9", core.setFuelConsumptionRate, 9)
  try("rate 2", core.setFuelConsumptionRate, 2)
  try("rate", core.getFuelConsumptionRate)
  try("charge without", core.chargeTurtle)
  if find("creative_battery") then try("charge 100", core.chargeTurtle, 100) end
  try("getFuelLevel", core.getFuelLevel)
end

-- Three cows, three sheep and three chickens in one place before it.
function parts.soul()
  local core = peripheral.find("weak_automata")
  find("advancedperipherals:weak_automata_core")
  for _ = 1, 10 do try("feedSoul", core.feedSoul) end
  say("became", turtle.getItemDetail())
end

-- A sheep before it, and room behind.
function parts.farm()
  local core = wear("advancedperipherals:husbandry_automata_core", "husbandry_automata")
  try("inspectAnimal", core.inspectAnimal)
  try("searchAnimals", core.searchAnimals)
  find("shears")
  try("useOnAnimal", core.useOnAnimal)
  try("captureAnimal", core.captureAnimal)
  try("gone", core.inspectAnimal)
  local ok, animal = pcall(core.getCapturedAnimal)
  say("captured", ok, animal and animal.id, animal and animal.Sheared)
  turtle.turnLeft()
  turtle.turnLeft()
  try("releaseAnimal", core.releaseAnimal)
  sleep(0.3)
  try("inspectAnimal", core.inspectAnimal)
  try("again", core.releaseAnimal)
end

parts["end"] = function()
  local core = wear("advancedperipherals:end_automata_core", "end_automata")
  try("savePoint", core.savePoint, "here")
  turtle.up() turtle.up() turtle.up()
  try("savePoint", core.savePoint, "above")
  try("points", core.points)
  try("distance", core.distanceToPoint, "here")
  try("estimate", core.estimateWarpCost, "here")
  local fuel = turtle.getFuelLevel()
  try("warp", core.warpToPoint, "here")
  say("burnt", fuel - turtle.getFuelLevel())
  try("cooldown", core.getWarpCooldown)
  try("distance", core.distanceToPoint, "here")
  try("nowhere", core.warpToPoint, "nowhere")
  try("deletePoint", core.deletePoint, "above")
  try("points", core.points)
end

-- A stone before it.
function parts.op()
  local core = wear("advancedperipherals:overpowered_weak_automata_core", "overpowered_weak_automata")
  find("iron_pickaxe")
  say("before", turtle.getItemDetail(turtle.getSelectedSlot(), true))
  try("digBlock", core.digBlock)
  say("after", turtle.getItemDetail(turtle.getSelectedSlot(), true))
  find("chunk_controller")
  try("equipRight", turtle.equipRight)
  sleep(0.3)
  say("types", peripheral.getType("left"), peripheral.getType("right"))
end

function parts.blocks()
  local geo = wear("advancedperipherals:geo_scanner", "geo_scanner")
  try("cost 9", geo.cost, 9)
  local fuel = turtle.getFuelLevel()
  local ok, found = pcall(geo.scan, 9)
  say("scan 9", ok, type(found) == "table" and #found, "burnt", fuel - turtle.getFuelLevel())
  sleep(2.1)
  fuel = turtle.getFuelLevel()
  ok, found = pcall(geo.scan, 16)
  say("scan 16", ok, type(found) == "table" and #found, "burnt", fuel - turtle.getFuelLevel(), collectgarbage("count"))
  found = nil
  local chat = wear("advancedperipherals:chat_box", "chat_box")
  try("sendMessage", chat.sendMessage, "I am a turtle")
end

say("done", pcall(parts[part]))
out.close()
