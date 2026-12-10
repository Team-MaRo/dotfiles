local HOLD_SECONDS = 0.4
local MAX_MOVE_PX = 5
local SAVE_DIR = os.getenv("HOME") .. "/Projects/debug"
local JPEG_ABOVE_BYTES = 1024 * 1024
local JPEG_QUALITY = "80"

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

local function run(cmd, args, onSuccess)
  hs.task.new(cmd, function(exitCode)
    if exitCode == 0 and onSuccess then onSuccess() end
  end, args):start()
end

local function shrink(path, maxEdge)
  run("/usr/bin/sips", { "-Z", tostring(maxEdge), path }, function()
    local attrs = hs.fs.attributes(path)
    if not attrs or attrs.size <= JPEG_ABOVE_BYTES then return end
    local jpgPath = path:gsub("%.png$", ".jpg")
    run("/usr/bin/sips", { "-s", "format", "jpeg", "-s", "formatOptions", JPEG_QUALITY, path, "--out", jpgPath }, function()
      os.remove(path)
    end)
  end)
end

local function captureWindowAt(pos)
  local win = windowAt(pos)
  if not win then return end
  local app = (win:application() and win:application():name() or "window"):gsub("[^%w]+", "-")
  local path = string.format("%s/%s-%s.png", SAVE_DIR, app, os.date("%Y%m%d-%H%M%S"))
  local winId = tostring(win:id())
  local frame = win:frame()
  local maxEdge = math.floor(math.max(frame.w, frame.h))
  run("/bin/mkdir", { "-p", SAVE_DIR }, function()
    run("/usr/sbin/screencapture", { "-l", winId, "-o", "-x", "-t", "png", path }, function()
      shrink(path, maxEdge)
    end)
  end)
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
