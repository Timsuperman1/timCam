--[[
  _   _       ___            
 | |_(_)_ __ / __|__ _ _ __  
 |  _| | '  \ (__/ _` | '  \ 
  \__|_|_|_|_\___\__,_|_|_|_|

  timCam: V1.0
]]

---@class timCam
---@field model ModelPart
---@field resyncSpeed number
---@field punchEvent fun(plr: Player, side: string)
---@field hitBox Vector3
---@field offset Vector3?
---@field showForHost boolean
local timCam = {
    model = models.model.Freecam,
    resyncSpeed = 5,

    punchEvent = function(plr) particles:newParticle("minecraft:heart",models.model.Freecam:getPos()/16,vec(math.random(),math.random(),math.random())) end,
    hitBox = vec(0.5,0.5,0.5),

    offset = vec(2,0,0),

    showForHost = true,
}

--- ====== [ Actual code begins here] ====== ---


assert(timCam.model ~= nil,"[timCam] Given modelpart is nil")

timCam.model:setParentType("WORLD"):setVisible(timCam.offset)


local enabled = false
local pos = vec(0,0,0)
local rot = vec(0,0,0)


events.TICK:register(function ()
    local min,max = pos - timCam.hitBox,pos + timCam.hitBox
    for name,plr in pairs(world:getPlayers()) do
        local eyePos = plr:getPos():add(0,plr:getEyeHeight(),0)
        local aabb,hitPos,side = raycast:aabb(eyePos,eyePos+plr:getLookDir()*5,{{min,max}})
        if hitPos and plr:getSwingTime() == 2 then
            timCam.punchEvent(plr,side)
        end
    end
    if timCam.offset and not enabled then
        local trueRot = (-player:getRot().y)%360
        pos = player:getPos():add(0,2,0) + vectors.rotateAroundAxis(trueRot,timCam.offset,0,1,0)
        rot = vec(-player:getRot().x,trueRot+180,0)
    end
end,"timCam_GlobalTick")


events.RENDER:register(function (delta, context)
    timCam.model:setPos(math.lerp(timCam.model:getPos(),pos*16,0.05))
    :setRot(math.lerpAngle(timCam.model:getRot(),rot,0.05))
    avatar:store("timCam_Pos",pos)
end)

---@param newPos Vector3
---@param newRot Vector2
function pings.timCam_sync(newPos,newRot)
    enabled = true
    timCam.model:setVisible(not host:isHost() or timCam.showForHost)
    pos = newPos
    rot = -newRot.xy_:add(0,180,0)
end

---@param bool boolean
---@param newPos Vector3?
function pings.timCam_toggle(bool,newPos)
    enabled = bool
    timCam.model:setVisible(bool and not host:isHost() or timCam.offset)
    if bool and newPos then
        timCam.model:setPos(newPos*16)
        pos = newPos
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
