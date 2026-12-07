local GitHubBase = "https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/"
local Modules = {
    "Render/Renderer.lua",
    "Utils/Helpers.lua",
    "Modules/Aimbot.lua",
    "Modules/ESP.lua",
    "Modules/TriggerBot.lua",
    "Modules/Arrows.lua",
    "Modules/Watermark.lua", -- Добавлен
    "Modules/HotKeys.lua",   -- Добавлен
    "Gui/Menu.lua"
}

local Loaded = {}
for _, path in ipairs(Modules) do
    local url = GitHubBase .. path
    local success, response = pcall(function() return game:HttpGet(url) end)
    if not success then warn("[DexisDLC] Ошибка загрузки: " .. path) continue end
    local func, err = loadstring(response)
    if not func then warn("[DexisDLC] Ошибка компиляции: " .. path .. " | " .. tostring(err)) continue end
    local ok, result = pcall(func)
    if not ok then warn("[DexisDLC] Ошибка выполнения: " .. path .. " | " .. tostring(result)) continue end
    Loaded[path] = result
    print("[DexisDLC] Загружено: " .. path)
end

print("[DexisDLC] Клиент успешно загружен! Меню — Right Shift.")
