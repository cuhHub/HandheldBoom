--------------------------------------------------------
-- Main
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
    The logger for this addon.
]]
Addon.Logger = Noir.Libraries.Logging:CreateLogger("Handheld Boom v"..Config.Version)
Addon.Logger:AttachMiddleware(Noir.Classes.DebugLogLoggerMiddleware:New())

---@param source string
---@param message string
Noir.Debugging.OnError:Connect(function(source, message)
    Addon.Logger:Error("%s: %s", source, message)
end)

if SSSW_DBG then
    if SSSW_DBG.level == "full" then
        SSSW_DBG.expected_stack_onTick = {"_ENV[name]", "`existing(...)`"}
    else
        SSSW_DBG.expected_stack_onTick = {"_ENV[name]"}
    end

    SSSW_DBG.expected_stack_httpReply = SSSW_DBG.expected_stack_onTick
    SSSW_DBG.expected_stack_onCustomCommand  = SSSW_DBG.expected_stack_onTick

    Noir.Callbacks:_InstantiateCallback("onTick", true)
    Noir.Callbacks:_InstantiateCallback("httpReply", true)
    Noir.Callbacks:_InstantiateCallback("onCustomCommand", true)

    SSSW_DBG.error_handler = function(info)
        Addon.Logger:Error("Error detected by ssswtool: %s @ line %d (column %d)\n%s", info.name, info.line, info.column, table.concat(SSSW_DBG.stacktrace(), "\n"))
    end
end

Noir.Started:Once(function()
    Addon.Logger:Info("Version: %s", Config.Version)
end)

Noir.Services:RemoveBuiltInServices({
    "TaskService",
    "ObjectService",
    "PlayerService",
    "NotificationService",
    "MessageService",
    "TPSService"
})

-- Start Noir
Noir:Start()