-- An energy detector beside it, with energy coming in: writes in /energy.txt what passes at two limits.
local out = fs.open("/energy.txt", "w")
local energy = peripheral.find("energy_detector")
for _, limit in ipairs { 50, 7, 0, 100 } do
  energy.setTransferRateLimit(limit)
  sleep(0.5)
  out.writeLine(limit .. " " .. energy.getTransferRate())
end
out.close()
