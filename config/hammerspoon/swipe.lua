-- Trackpad swipe -> AeroSpace workspace switching.
--
-- Default: 4-finger horizontal swipe switches workspaces (next / prev).
-- 4 fingers chosen to avoid conflicting with macOS's reserved 3-finger
-- gestures (Mission Control, lookup, etc.). Flip FINGER_COUNT to 3 if you
-- disable the macOS gestures in System Settings -> Trackpad -> More Gestures.

local M = {}

local FINGER_COUNT = 4
local SWIPE_THRESHOLD = 0.20 -- normalized x-distance (0..1) before triggering
local COOLDOWN_SEC = 0.35    -- ignore further swipes for this long after firing
local AEROSPACE = "/opt/homebrew/bin/aerospace"

local log = hs.logger.new("swipe", "info")

-- Touch tracking state
local startX = {}    -- identity -> starting normalized x
local startY = {}
local lastFireAt = 0

local function resetTouches()
  startX = {}
  startY = {}
end

local function runAerospace(direction)
  local cmd = string.format("%s workspace %s", AEROSPACE, direction)
  hs.task.new("/bin/sh", nil, { "-c", cmd }):start()
  log.i("aerospace workspace " .. direction)
end

local function handleGesture(event)
  local touches = event:getTouches()
  if not touches then return false end

  -- Filter to actively-touching fingers
  local active = {}
  for _, t in ipairs(touches) do
    if t.phase ~= "ended" and t.phase ~= "cancelled" then
      table.insert(active, t)
    end
  end

  if #active ~= FINGER_COUNT then
    -- Wrong number of fingers, reset and ignore
    if #active < FINGER_COUNT then resetTouches() end
    return false
  end

  -- Cooldown after a recent fire
  if hs.timer.secondsSinceEpoch() - lastFireAt < COOLDOWN_SEC then
    return false
  end

  -- Record starting positions on first frame we see all N fingers
  for _, t in ipairs(active) do
    local id = t.identity
    if not startX[id] then
      startX[id] = t.normalizedPosition.x
      startY[id] = t.normalizedPosition.y
    end
  end

  -- Compute average dx / dy
  local sumDx, sumDy = 0, 0
  for _, t in ipairs(active) do
    sumDx = sumDx + (t.normalizedPosition.x - startX[t.identity])
    sumDy = sumDy + (t.normalizedPosition.y - startY[t.identity])
  end
  local avgDx = sumDx / #active
  local avgDy = sumDy / #active

  -- Only fire on dominant horizontal motion
  if math.abs(avgDx) > SWIPE_THRESHOLD and math.abs(avgDx) > math.abs(avgDy) then
    if avgDx > 0 then
      runAerospace("next")
    else
      runAerospace("prev")
    end
    lastFireAt = hs.timer.secondsSinceEpoch()
    resetTouches()
  end

  return false
end

local tap = hs.eventtap.new({ hs.eventtap.event.types.gesture }, handleGesture)
tap:start()
M._tap = tap

log.i(string.format("Swipe handler armed (%d fingers, threshold=%.2f)",
  FINGER_COUNT, SWIPE_THRESHOLD))

return M
