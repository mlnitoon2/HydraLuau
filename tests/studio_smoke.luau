-- Run in the Roblox Studio client Command Bar while a play session is active.
-- No network requests or changes to player data are performed.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hydra = require(ReplicatedStorage:WaitForChild("Hydra"))
local canvas = Hydra.Canvas.new(Players.LocalPlayer:WaitForChild("PlayerGui"), 640, 400)
local menu
local sprite
local ok, err = xpcall(function()
    local resources = Hydra.Resources.new({
        atlases = {
            ["xml_resources/test.xml"] = {
                image = "test.png",
                cells = { one = { x = 0, y = 0, w = 12, h = 10, ox = 2, oy = 3, ow = 20, oh = 20 } },
            },
        },
    }, { ["test.png"] = "rbxasset://textures/ui/GuiImagePlaceholder.png" })
    sprite = Hydra.Sprite.new(canvas.root, resources)
    assert(sprite:setCell(resources:cell("test", "one")))
    sprite:pose(20, 30, 2, 2, 0, 1, 5)
    assert(sprite.gui.Size.X.Offset == 24 and sprite.gui.Size.Y.Offset == 20, "Sprite dimensions")
    assert(sprite:containsPoint(Vector2.new(28, 40)), "Sprite picking")
    sprite:pose(20, 30, 2, 2, 0, 0, 5)
    assert(not sprite.gui.Visible, "Zero-opacity visibility")
    menu = Hydra.MenuRedux.mount(canvas.root, resources, {
        children = {
            {
                tag = "element",
                attrs = { name = "Test" },
                children = {
                    { tag = "size", attrs = { width = "160", height = "60" } },
                    {
                        tag = "textComponent",
                        attrs = { name = "Text" },
                        props = { text = "Before", width = 120, height = 30 },
                    },
                    {
                        tag = "event",
                        attrs = { name = "onInit" },
                        text = 'element["Text"]("text"):SetString("After")',
                    },
                },
            },
        },
    }, {}, 640, 400)
    local text = assert(menu:GetComponent("Test", "Text"), "Menu text component")
    assert(text("text"):GetString() == "After", "Native menu initializer")
    text("alpha"):SetFloat(0.25)
    text("yOffset"):SetFloat(9)
    assert(math.abs(text.gui.TextTransparency - 0.75) < 0.001, "Text opacity")
    assert(text.gui.Position.Y.Offset == 9, "Text offset")
    local group = { idle = { name = "idle", width = 20, height = 20, duration = 1, layers = {} } }
    local anim = Hydra.AEAnim.new(canvas.root, resources, group.idle, group)
    anim:seek(0.5)
    anim:destroy()
end, debug.traceback)
if menu then
    menu:destroy()
end
if sprite then
    sprite:destroy()
end
canvas:destroy()
assert(ok, err)
print("Hydra Studio smoke test passed")
