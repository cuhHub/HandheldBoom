--------------------------------------------------------
-- Services - Boom
--------------------------------------------------------

--[[
    Copyright (C) 2026 Cuh4

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.
]]

-------------------------------
-- // Main
-------------------------------

--[[
    A service for giving explosive functionality to flare guns.
]]
---@class Boom: NoirService
Addon.Boom = Noir.Services:CreateService(
    "Boom",
    false,
    "A service for giving explosive functionality to flare guns.",
    "A service for giving explosive functionality to flare guns.",
    {"Cuh4"}
)

--[[
    Called when the service is initialized.
]]
function Addon.Boom:ServiceInit()
    --[[
        A table of all projectiles, indexed by object ID.
    ]]
    ---@type table<integer, BoomProjectile>
    self.Projectiles = {}

    --[[
        The flare gun projectile object type.
    ]]
    self.FLARE_GUN_PROJECTILE_OBJECT_TYPE = 62
end

--[[
    Called when the service is started.
]]
function Addon.Boom:ServiceStart()
    --[[
        A connection to `ObjectService`'s `OnLoad` event.
    ]]
    ---@param object NoirObject
    self.OnObjectLoadConnection = Noir.Services.ObjectService.OnLoad:Connect(function(object)
        if not self:IsFlareGunProjectile(object) then
            return
        end

        self:RegisterProjectile(object)
    end)

    --[[
        A projectile update task ran every tick.
    ]]
    self.ProjectileUpdateTask = Noir.Services.TaskService:AddTickTask(function()
        self:UpdateAllProjectiles()
    end, 1, nil, true)
end

--[[
    Registers a projectile.
]]
---@param object NoirObject The object to register as a projectile
---@return BoomProjectile
function Addon.Boom:RegisterProjectile(object)
    local projectile = Addon.Classes.BoomProjectile:New(object)
    self.Projectiles[object.ID] = projectile

    Addon.Logger:Info("Boom: Registered projectile %s", object.ID)

    return projectile
end

--[[
    Returns all projectiles.
]]
---@return table<integer, BoomProjectile>
function Addon.Boom:GetProjectiles()
    return self.Projectiles
end

--[[
    Returns a projectile by its object.
]]
---@param object NoirObject The object to check
---@return BoomProjectile|nil
function Addon.Boom:GetProjectile(object)
    return self:GetProjectiles()[object.ID]
end

--[[
    Returns if the passed projectile is registered.
]]
---@param projectile BoomProjectile The projectile to check
---@return boolean
function Addon.Boom:IsProjectileRegistered(projectile)
    return self:GetProjectile(projectile:GetObject()) ~= nil
end

--[[
    Updates all projectiles.
]]
function Addon.Boom:UpdateAllProjectiles()
    for _, projectile in pairs(self:GetProjectiles()) do
        projectile:Update()
    end
end

--[[
    Removes a projectile.
]]
---@param projectile BoomProjectile The projectile to remove
function Addon.Boom:RemoveProjectile(projectile)
    if not self:IsProjectileRegistered(projectile) then
        error(
            "Addon.Boom:RemoveProjectile()",
            "Passed projectile is not registered (obj ID: %s)",
            projectile:GetObject().ID
        )
    end

    local ID = projectile:GetObject().ID
    self.Projectiles[ID] = nil

    Addon.Logger:Info("Boom: Removed projectile %s", ID)
end

--[[
    Returns if the provided object is a flare gun projectile.
]]
---@param object NoirObject The object to check
---@return boolean
function Addon.Boom:IsFlareGunProjectile(object)
    local data = object:GetData()

    if not data then
        return false
    end

    return data.object_type == self.FLARE_GUN_PROJECTILE_OBJECT_TYPE
end