--------------------------------------------------------
-- Classes - Boom Projectile
--------------------------------------------------------

--[[
    Copyright (C) 2026 cuhHub - All Rights Reserved
    - Unauthorized copying of this file, via any medium is strictly prohibited
    - Proprietary and confidential
]]

-------------------------------
-- // Main
-------------------------------

--[[
    A class to represent projectiles.
]]
---@class BoomProjectile: NoirClass
---@field New fun(self: BoomProjectile, object: NoirObject): BoomProjectile
Addon.Classes.BoomProjectile = Noir.Class("BoomProjectile")

--[[
    Initializes new `BoomProjectile` instances.
]]
---@param object NoirObject The projectile object
function Addon.Classes.BoomProjectile:Init(object)
    --[[
        The projectile object.
    ]]
    self.Object = object

    --[[
        The projectile's last position.
    ]]
    self.LastPosition = object:GetPosition()

    --[[
        The projectile's speed (m/s).
    ]]
    self.Speed = matrix.identity()

    --[[
        The projectile's acceleration (m/s^2).
    ]]
    self.Acceleration = matrix.identity()

    --[[
        If projectile decelerates in any axis over this threshold,
        it booms.
    ]]
    self.DECELERATION_THRESHOLD = 80
end

--[[
    Updates the projectile.
]]
function Addon.Classes.BoomProjectile:Update()
    local TPS = Noir.Services.TPSService:GetTPS()
    local currentX, currentY, currentZ = matrix.position(self:GetPosition())
    local lastX, lastY, lastZ = matrix.position(self:GetLastPosition())

    local deltaX = (currentX - lastX) * TPS
    local deltaY = (currentY - lastY) * TPS
    local deltaZ = (currentZ - lastZ) * TPS

    local speedX, speedY, speedZ = matrix.position(self.Speed)

    local accelerationX = (deltaX - speedX) * TPS
    local accelerationY = (deltaY - speedY) * TPS
    local accelerationZ = (deltaZ - speedZ) * TPS

    local speedMagnitude = math.sqrt(
        (deltaX ^ 2) + (deltaY ^ 2) + (deltaZ ^ 2)
    )

    local previousSpeedMagnitude = math.sqrt(
        (speedX ^ 2) + (speedY ^ 2) + (speedZ ^ 2)
    )

    local accelerationMagnitude = (speedMagnitude - previousSpeedMagnitude) * TPS

    self.Speed = matrix.translation(deltaX, deltaY, deltaZ)

    self.Acceleration = matrix.translation(
        accelerationX,
        accelerationY,
        accelerationZ
    )

    Addon.Logger:Info(
        "speed: %.2f m/s | acceleration: %.2f m/s ^ 2",
        speedMagnitude,
        accelerationMagnitude
    )

    if self:MeetsDecelerationThreshold(accelerationMagnitude) then
        self:Boom()
    end

    self.LastPosition = self:GetPosition()
end

--[[
    Triggers a boom.
]]
function Addon.Classes.BoomProjectile:Boom()
    Noir.Services.ObjectService:SpawnExplosion(self:GetPosition(), 1)
    Addon.Logger:Info("BoomProjectile: Boom from projectile %s", self:GetObject().ID)

    self:Despawn()
    self:Remove()
end

--[[
    Returns if the acceleration meets boom deceleration threshold.
]]
---@param acceleration number The acceleration value to check
---@return boolean
function Addon.Classes.BoomProjectile:MeetsDecelerationThreshold(acceleration)
    return acceleration <= -self.DECELERATION_THRESHOLD
end

--[[
    Returns the object.
]]
---@return NoirObject
function Addon.Classes.BoomProjectile:GetObject()
    return self.Object
end

--[[
    Returns if the object still exists.
]]
---@return boolean
function Addon.Classes.BoomProjectile:IsExisting()
    return self:GetObject():Exists()
end

--[[
    Returns the last position.
]]
---@return SWMatrix
function Addon.Classes.BoomProjectile:GetLastPosition()
    return self.LastPosition
end

--[[
    Returns the current position.
]]
---@return SWMatrix
function Addon.Classes.BoomProjectile:GetPosition()
    return self:GetObject():GetPosition()
end

--[[
    Returns the projectile's acceleration (from last update).
]]
---@return SWMatrix
function Addon.Classes.BoomProjectile:GetSpeed()
    return self.Speed
end

--[[
    Returns the projectile's acceleration (from last update).
]]
---@return SWMatrix
function Addon.Classes.BoomProjectile:GetAcceleration()
    return self.Acceleration
end

--[[
    Despawns the projectile.
]]
function Addon.Classes.BoomProjectile:Despawn()
    self:GetObject():Despawn()
end

--[[
    Removes the projectile.
]]
function Addon.Classes.BoomProjectile:Remove()
    Addon.Boom:RemoveProjectile(self)
end