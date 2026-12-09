--[[
  _   _       ___            
 | |_(_)_ __ / __|__ _ _ __  
 |  _| | '  \ (__/ _` | '  \ 
  \__|_|_|_|_\___\__,_|_|_|_|

  timCam_lite: V1.0
]]

---@class timCam
---@field model ModelPart
---@field resyncSpeed number
---@field showForHost boolean
local timCam = {
    model = models.model.Freecam,
    resyncSpeed = 5,

    showForHost = true,
}


--- ====== [ Actual code begins here] ====== ---

assert(timCam.model ~= nil,"[timCam] Given modelpart is nil")

timCam.model:setParentType("WORLD"):setVisible(false)


local enabled = false
local pos = vec(0,0,0)
local rot = vec(0,0,0)

local function timCam_render()
    timCam.model:setPos(math.lerp(timCam.model:getPos(),pos*16,0.05))
    :setRot(math.lerpAngle(timCam.model:getRot(),rot,0.05))
    avatar:store("timCam_Pos",timCam.model:getPos())
end

---@param newPos Vector3
---@param newRot Vector2
function pings.timCam_sync(newPos,newRot)
    avatar:store("timCam_Pos",newPos)
    if events.RENDER:getRegisteredCount("timCam_render") == 0 then
        events.render:register(timCam_render,"timCam_render")
        timCam.model:setPos(newPos*16)
    end
    timCam.model:setVisible(not host:isHost() or timCam.showForHost)
    pos = newPos
    rot = -newRot.xy_:add(0,180,0)
end

---@param bool boolean
---@param newPos Vector3?
function pings.timCam_toggle(bool,newPos)
    avatar:store("timCam_Pos",nil)
    timCam.model:setVisible(bool and not host:isHost())
    events.render:remove("timCam_render")
    if bool and newPos then
        timCam.model:setPos(newPos*16)
        pos = newPos
        events.render:register(timCam_render,"timCam_render")
    end
end

if host:isHost() then
    events.TICK:register(function()
        local isFreecam = client.getCameraEntity() ~= player
        
        if isFreecam ~= enabled then
            pings.timCam_toggle(isFreecam,isFreecam and client.getCameraPos() or nil)
            enabled = isFreecam
        end
        if enabled and world:getTime() % timCam.resyncSpeed == 0 then
            pings.timCam_sync(client.getCameraPos(),client.getCameraRot().xy)
        end
    end)
end
