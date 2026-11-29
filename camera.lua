local defaults = {
  ['1_POSITION_AND_OPTICS'] = {
    FOV = 45.0,
    HEIGHT = 35.0,
    DISTANCE = 14.0,
    SIDE_OFFSET = 0.0
  },
  ['2_AIMING'] = {
    LOOK_AHEAD = 15.0,
    PITCH_OFFSET_DEG = 0.0
  },
  ['3_MOTION_AND_INERTIA'] = {
    USE_FIXED_YAW = false,
    FIXED_YAW_DEG = 0.0,
    YAW_SMOOTH = 1.5,
    POS_SMOOTH = 3.5,
    LOOK_SMOOTH = 5.0
  }
}

local sections = {}
if ac.INIConfig and ac.INIConfig.scriptSettings then
  local ok, ini = pcall(function() return ac.INIConfig.scriptSettings() end)
  if ok and ini then
    for secName, secDefaults in pairs(defaults) do
      local secOk, mapped = pcall(function()
        return ini:mapSection(secName, secDefaults)
      end)
      if secOk and mapped then
        sections[secName] = mapped
      end
    end
  end
end

local function getNum(secName, key)
  local sec = sections[secName]
  if sec then
    local ok, v = pcall(function() return sec[key] end)
    if ok and tonumber(v) then
      return tonumber(v)
    end
  end
  return defaults[secName][key]
end

local function getBool(secName, key)
  local sec = sections[secName]
  if sec then
    local ok, v = pcall(function() return sec[key] end)
    if ok and v ~= nil then
      return v == true or v == 1 or v == '1'
    end
  end
  return defaults[secName][key]
end

-- Speed threshold (km/h) to switch from car orientation to velocity vector
local MIN_SPEED_KMH = 15.0

local currentPos = nil
local currentLook = nil
local currentHeading = nil

local function cross(a, b)
  return vec3(
    a.y * b.z - a.z * b.y,
    a.z * b.x - a.x * b.z,
    a.x * b.y - a.y * b.x
  )
end

function update(dt, cameraIndex)
  if not dt or dt <= 0 then dt = 0.016 end

  local fov = getNum('1_POSITION_AND_OPTICS', 'FOV')
  local height = getNum('1_POSITION_AND_OPTICS', 'HEIGHT')
  local distance = getNum('1_POSITION_AND_OPTICS', 'DISTANCE')
  local sideOffset = getNum('1_POSITION_AND_OPTICS', 'SIDE_OFFSET')

  local lookAhead = getNum('2_AIMING', 'LOOK_AHEAD')
  local pitchOffsetDeg = getNum('2_AIMING', 'PITCH_OFFSET_DEG')

  local useFixedYaw = getBool('3_MOTION_AND_INERTIA', 'USE_FIXED_YAW')
  local fixedYawDeg = getNum('3_MOTION_AND_INERTIA', 'FIXED_YAW_DEG')
  local yawSmooth = getNum('3_MOTION_AND_INERTIA', 'YAW_SMOOTH')
  local posSmooth = getNum('3_MOTION_AND_INERTIA', 'POS_SMOOTH')
  local lookSmooth = getNum('3_MOTION_AND_INERTIA', 'LOOK_SMOOTH')

  local carPos = ac.getCarPosition()
  local carDir = ac.getCarDirection()
  local carVel = ac.getCarVelocity()

  local flatDir = vec3(carDir.x, 0, carDir.z)
  if flatDir:lengthSquared() > 0.0001 then
    flatDir:normalize()
  else
    flatDir = vec3(0, 0, 1)
  end

  local moveDir = flatDir
  if carVel:length() * 3.6 > MIN_SPEED_KMH then
    local flatVel = vec3(carVel.x, 0, carVel.z)
    if flatVel:lengthSquared() > 0.0001 then
      moveDir = flatVel:normalize()
    end
  end

  local targetHeading = moveDir
  if useFixedYaw then
    local rad = math.rad(fixedYawDeg)
    targetHeading = vec3(math.sin(rad), 0, math.cos(rad))
  end

  if not currentHeading then
    currentHeading = targetHeading:clone()
  else
    local yawAlpha = 1 - math.exp(-yawSmooth * dt)
    currentHeading = currentHeading + (targetHeading - currentHeading) * yawAlpha
    if currentHeading:lengthSquared() > 0.0001 then
      currentHeading:normalize()
    else
      currentHeading = targetHeading:clone()
    end
  end

  local sideVec = vec3(currentHeading.z, 0, -currentHeading.x)
  local targetPos = carPos - currentHeading * distance + sideVec * sideOffset + vec3(0, height, 0)
  local targetLook = carPos + moveDir * lookAhead

  -- Snap immediately on replay scrub or teleport
  if not currentPos or (targetPos - currentPos):length() > 80 then
    currentPos = targetPos:clone()
    currentLook = targetLook:clone()
    currentHeading = targetHeading:clone()
  else
    local posAlpha = 1 - math.exp(-posSmooth * dt)
    local lookAlpha = 1 - math.exp(-lookSmooth * dt)
    currentPos = currentPos + (targetPos - currentPos) * posAlpha
    currentLook = currentLook + (targetLook - currentLook) * lookAlpha
  end

  local dir = currentLook - currentPos
  if dir:lengthSquared() > 0.0001 then
    dir:normalize()
  else
    dir = vec3(0, -1, 0)
  end

  -- Compute Up vector without gimbal lock when looking straight down
  local right = vec3(dir.z, 0, -dir.x)
  if right:lengthSquared() < 0.0001 then
    right = sideVec:clone()
  else
    right:normalize()
  end
  local up = cross(dir, right):normalize()

  if pitchOffsetDeg ~= 0 then
    local rad = math.rad(pitchOffsetDeg)
    local c = math.cos(rad)
    local s = math.sin(rad)
    local newDir = dir * c + up * s
    local newUp = up * c - dir * s
    dir = newDir:normalize()
    up = newUp:normalize()
  end

  ac.Camera.position = currentPos
  ac.Camera.direction = dir
  ac.Camera.up = up
  ac.Camera.fov = fov
end