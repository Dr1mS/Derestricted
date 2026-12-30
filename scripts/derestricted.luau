-- Derestricted: the Shift-E Fan-E scooter and the Erode and LomBike e-bikes of GTA 6 go faster. Nothing else does.
-- By Dr1mS. Story mode only. Nothing is written to your save.
--   Just get on: +100 % top speed and three times the torque.
--   Get off, or remove this file, and the vehicle is stock again.
-- Bikes stop at about 61 km/h whatever the motor settings say (measured on the Erode), so they also get a push
-- while you pedal, are not braking and have your wheels on the ground.
-- The push lets go as soon as you steer, so the handlebars answer. Tapping A makes it twice as strong.

local call = vise.native.call

local NAMES = { "eboost", "erode", "lombike" }
-- TOP: % added to the top speed (the game stops at 100). POWER: torque added ON TOP of what TOP already brings.
local TOP, POWER = 100, 1
-- Bikes only: the speed the push never goes past (m/s). The LomBike is a rental, so it stays calmer.
local BIKES = { erode = 122 / 3.6, lombike = 85 / 3.6 }
local PUSH, PUSH_FROM = 6, 20 / 3.6 -- how hard it pushes (m/s²), and the speed it starts at
local PEDAL = { vise.joaat("INPUT_VEH_ACCELERATE"), vise.joaat("INPUT_SPRINT") }
local BRAKE, HANDBRAKE, STEER = vise.joaat("INPUT_VEH_BRAKE"), vise.joaat("INPUT_VEH_HANDBRAKE"), vise.joaat("INPUT_VEH_MOVE_LR")
local TURN = 0.3 -- past this, the handlebars are yours: no push
local TAP = 0.5  -- seconds a tap on A still counts for

local models = {}
for _, model in ipairs(NAMES) do models[vise.mm3_64(model)] = model end

local ride, limit = nil, nil -- what you are riding, and the push limit if it is a bike
local wanted, last_push = nil, 0 -- the speed the push is holding, in m/s
local tapped = -10 -- last tap on A
local last_look, errors = 0, 0

local function exists(entity)
    return entity ~= nil and vise.native.handle_valid(entity) and call("ENTITY::DOES_ENTITY_EXIST", "h->b", entity)
end

-- Only when you get on and off, never every frame: that is what VISE's notes ask for.
local function apply(vehicle, top, power)
    call("VEHICLE::MODIFY_VEHICLE_TOP_SPEED", "h,f32->", vehicle, top)
    call("VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", vehicle, power)
end

local function leave()
    local old = ride
    ride, limit, wanted = nil, nil, nil
    if exists(old) then apply(old, 0, 0) end
end

local function current()
    local ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if not vise.native.handle_valid(ped) then return nil end
    -- Seated, not getting on.
    if not call("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false) then return nil end
    local vehicle = call("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if not exists(vehicle) then return nil end
    return vehicle, models[call("ENTITY::GET_ENTITY_MODEL", "h->u64", vehicle)]
end

local function look()
    local vehicle, model = current()
    if not model then vehicle = nil end
    if vehicle == ride then return end
    if ride then leave() end
    if not vehicle then return end
    ride, limit = vehicle, BIKES[model]
    apply(ride, TOP, POWER)
    vise.log("derestricted: " .. model)
end

local function down(control)
    return call("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, control)
end

-- Every frame, on a bike only.
local function push(now)
    local dt = math.min(now - last_push, 0.1)
    last_push = now
    if vise.input.pad_is_down("A") then tapped = now end
    local tapping = now - tapped < TAP
    local pedalling = tapping or vise.input.pad_axis("RT") > 0.15 or down(PEDAL[1]) or down(PEDAL[2])
    -- While you tap A the game may read it as the handbrake, so it is ignored then.
    local braking = vise.input.pad_axis("LT") > 0.15 or down(BRAKE) or (not tapping and down(HANDBRAKE))
    if not exists(ride) or not pedalling or braking
        or not call("VEHICLE::IS_VEHICLE_ON_ALL_WHEELS", "h->b", ride) then
        wanted = nil
        return
    end
    local steer = math.max(math.abs(vise.input.pad_axis("LX")), math.abs(call("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, STEER)))
    local x, y, z = call("ENTITY::GET_ENTITY_SPEED_VECTOR", "h,b->v3", ride, false)
    local speed = math.sqrt(x * x + y * y + z * z)
    -- Steering, too slow, already at the limit (downhill) or stopped short (a crash): let go.
    if steer >= TURN or speed < PUSH_FROM or speed >= limit or (wanted and speed < wanted - 3) then
        wanted = nil
        return
    end
    local accel = PUSH * (tapping and 2 or 1) * (1 - steer / TURN)
    wanted = math.min(math.max(wanted or speed, speed) + accel * dt, limit)
    -- Stretch the velocity without turning it: setting it straight ahead made steering impossible.
    local k = wanted / speed
    call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", ride, x * k, y * k, z * k)
end

local function guard(what, ...)
    local ok, why = pcall(what, ...)
    if ok then return end
    errors = errors + 1
    if errors <= 3 then vise.log("derestricted: " .. tostring(why)) end
end

vise.on_tick(function()
    local now = vise.time.clock()
    if now - last_look >= 0.1 then
        last_look = now
        guard(look)
    end
    if limit then guard(push, now) end
end)

if vise.on_unload then
    vise.on_unload(function()
        if ride then pcall(leave) end
    end)
end
