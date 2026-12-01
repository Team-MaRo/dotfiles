local HOLD_SECONDS = 0.4
local MAX_MOVE_PX = 5
local SAVE_DIR = os.getenv("HOME") .. "/Pictures/Script"

local types = hs.eventtap.event.types
local holdTimer, downPos

local function windowAt(pos)
  for _, w in ipairs(hs.window.orderedWindows()) do
    local f = w:frame()
    if w:isStandard() and pos.x >= f.x and pos.x < f.x + f.w and pos.y >= f.y and pos.y < f.y + f.h then
      return w
    end
  end
end

local function captureWindowAt(pos)
  local win = windowAt(pos)
  if not win then return end
  local app = (win:application() and win:application():name() or "window"):gsub("[^%w]+", "-")
  local path = string.format("%s/%s-%s.png", SAVE_DIR, app, os.date("%Y%m%d-%H%M%S"))
  hs.task.new("/usr/sbin/screencapture", nil, { "-l", tostring(win:id()), "-o", "-x", "-t", "png", path }):start()
end

local function cancelHold()
  if holdTimer then holdTimer:stop() end
  holdTimer = nil
end

-- Global so it isn't garbage-collected, which would silently stop the watcher.
longClickWatcher = hs.eventtap.new({ types.leftMouseDown, types.leftMouseDragged, types.leftMouseUp }, function(e)
  local t = e:getType()
  if t == types.leftMouseDown then
    cancelHold()
    downPos = hs.mouse.absolutePosition()
    holdTimer = hs.timer.doAfter(HOLD_SECONDS, function()
      holdTimer = nil
      captureWindowAt(downPos)
    end)
  elseif t == types.leftMouseDragged then
    if holdTimer then
      local pos = hs.mouse.absolutePosition()
      if math.abs(pos.x - downPos.x) + math.abs(pos.y - downPos.y) > MAX_MOVE_PX then
        cancelHold()
      end
    end
  else
    cancelHold()
  end
  return false
end)
longClickWatcher:start()
