local Hydra = require(game:GetService("ReplicatedStorage"):WaitForChild("Hydra"))
local canvas =
    Hydra.Canvas.new(game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"), 640, 400)
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "HydraLuau"
label.TextColor3 = Color3.new(1, 1, 1)
label.TextSize = 32
label.Parent = canvas.root
