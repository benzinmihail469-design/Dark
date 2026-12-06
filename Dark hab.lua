if not game:IsLoaded() then
game.Loaded:Wait();
end;
​local Players = game:GetService("Players");
local UserInputService = game:GetService("UserInputService");
local CoreGui = game:GetService("CoreGui");
​local GUI_NAME = "BlackUI_Foundation";
local BASE_WIDTH = 520;
local BASE_HEIGHT = 340;
local FADE_SIZE = 20;
local EDGE_THICKNESS = 18;
local BG_COLOR = Color3.fromRGB(10, 10, 10);
​local function getContainer()
local env = getfenv and getfenv(0) or _G;
local gethuiFn = env and env.gethui;
if type(gethuiFn) == "function" then
local ok, hui = pcall(gethuiFn);
if ok and hui then
return hui;
end;
end;
​local ok = pcall(function()
return CoreGui.Name;
end);
if ok then
return CoreGui;
end;
​local player = Players.LocalPlayer or Players.PlayerAdded:Wait();
return player:WaitForChild("PlayerGui");
end;
​local container = getContainer();
local existing = container:FindFirstChild(GUI_NAME);
if existing then
existing:Destroy();
end;
​local screenGui = Instance.new("ScreenGui");
screenGui.Name = GUI_NAME;
screenGui.ResetOnSpawn = false;
screenGui.IgnoreGuiInset = true;
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
screenGui.Parent = container;
​local root = Instance.new("Frame");
root.Name = "WindowRoot";
root.AnchorPoint = Vector2.new(0.5, 0.5);
root.Position = UDim2.new(0.5, 0, 0.5, 0);
root.Size = UDim2.new(0, BASE_WIDTH, 0, BASE_HEIGHT);
root.BackgroundTransparency = 1;
root.BorderSizePixel = 0;
root.Parent = screenGui;
​local uiScale = Instance.new("UIScale");
uiScale.Parent = root;
​local function updateScale()
local camera = workspace.CurrentCamera;
if not camera then
return;
end;
local vp = camera.ViewportSize;
local scaleX = (vp.X * 0.88) / (BASE_WIDTH + FADE_SIZE * 2);
local scaleY = (vp.Y * 0.82) / (BASE_HEIGHT + FADE_SIZE * 2);
uiScale.Scale = math.clamp(math.min(scaleX, scaleY, 1), 0.45, 1);
end;
​updateScale();
if workspace.CurrentCamera then
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale);
end;
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
if workspace.CurrentCamera then
updateScale();
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale);
end;
end);
​local body = Instance.new("Frame");
body.Name = "Body";
body.Size = UDim2.new(1, 0, 1, 0);
body.BackgroundColor3 = BG_COLOR;
body.BackgroundTransparency = 0.04;
body.BorderSizePixel = 0;
body.ZIndex = 2;
body.Parent = root;
​local bodyCorner = Instance.new("UICorner");
bodyCorner.CornerRadius = UDim.new(0, 10);
bodyCorner.Parent = body;
​local fadeHolder = Instance.new("Frame");
fadeHolder.Name = "EdgeFade";
fadeHolder.Size = UDim2.new(1, 0, 1, 0);
fadeHolder.BackgroundTransparency = 1;
fadeHolder.ZIndex = 1;
fadeHolder.Parent = root;
​local function createFadeEdge(name, size, pos, rotation)
local edge = Instance.new("Frame");
edge.Name = name;
edge.Size = size;
edge.Position = pos;
edge.BackgroundColor3 = BG_COLOR;
edge.BorderSizePixel = 0;
edge.ZIndex = 1;
edge.Parent = fadeHolder;
​local grad = Instance.new("UIGradient");
grad.Rotation = rotation;
grad.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.08),
NumberSequenceKeypoint.new(0.45, 0.55),
NumberSequenceKeypoint.new(1, 1)
});
grad.Parent = edge;
end;
​createFadeEdge("Top", UDim2.new(1, 0, 0, FADE_SIZE), UDim2.new(0, 0, 0, -FADE_SIZE), -90);
createFadeEdge("Bottom", UDim2.new(1, 0, 0, FADE_SIZE), UDim2.new(0, 0, 1, 0), 90);
createFadeEdge("Left", UDim2.new(0, FADE_SIZE, 1, 0), UDim2.new(0, -FADE_SIZE, 0, 0), 180);
createFadeEdge("Right", UDim2.new(0, FADE_SIZE, 1, 0), UDim2.new(1, 0, 0, 0), 0);
​for i = 1, 3 do
local ring = Instance.new("Frame");
ring.Name = "GlowRing_" .. tostring(i);
ring.AnchorPoint = Vector2.new(0.5, 0.5);
ring.Position = UDim2.new(0.5, 0, 0.5, 0);
ring.Size = UDim2.new(1, i * 10, 1, i * 10);
ring.BackgroundColor3 = BG_COLOR;
ring.BackgroundTransparency = 0.65 + (i * 0.1);
ring.BorderSizePixel = 0;
ring.ZIndex = 0;
ring.Parent = fadeHolder;
​local corner = Instance.new("UICorner");
corner.CornerRadius = UDim.new(0, 10 + i * 4);
corner.Parent = ring;
end;
​local content = Instance.new("Frame");
content.Name = "Content";
content.Position = UDim2.new(0, EDGE_THICKNESS, 0, EDGE_THICKNESS);
content.Size = UDim2.new(1, -EDGE_THICKNESS * 2, 1, -EDGE_THICKNESS * 2);
content.BackgroundTransparency = 1;
content.ZIndex = 3;
content.Parent = body;
​local dragging = false;
local dragInput = nil;
local dragStart = Vector2.new(0, 0);
local startPos = UDim2.new();
​local function clampPosition(pos)
local camera = workspace.CurrentCamera;
if not camera then
return pos;
end;
local vp = camera.ViewportSize;
local scale = uiScale.Scale;
local halfW = (BASE_WIDTH * scale) * 0.5;
local halfH = (BASE_HEIGHT * scale) * 0.5;
​local absX = pos.X.Scale * vp.X + pos.X.Offset;
local absY = pos.Y.Scale * vp.Y + pos.Y.Offset;
​local clampedX = math.clamp(absX, halfW, math.max(halfW, vp.X - halfW));
local clampedY = math.clamp(absY, halfH, math.max(halfH, vp.Y - halfH));
​return UDim2.new(0, clampedX, 0, clampedY);
end;
​local function bindDragZone(zone)
zone.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true;
dragInput = input;
dragStart = Vector2.new(input.Position.X, input.Position.Y);
startPos = root.Position;
end;
end);
end;
​UserInputService.InputEnded:Connect(function(input)
if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
dragging = false;
dragInput = nil;
end;
end);
​UserInputService.InputChanged:Connect(function(input)
if not dragging then
return;
end;
if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput then
local delta = Vector2.new(input.Position.X - dragStart.X, input.Position.Y - dragStart.Y);
local target = UDim2.new(
startPos.X.Scale,
startPos.X.Offset + delta.X,
startPos.Y.Scale,
startPos.Y.Offset + delta.Y
);
root.Position = clampPosition(target);
end;
end);
​local function createDragEdge(name, size, pos)
local zone = Instance.new("TextButton");
zone.Name = "Drag_" .. name;
zone.Text = "";
zone.AutoButtonColor = false;
zone.BackgroundTransparency = 1;
zone.Size = size;
zone.Position = pos;
zone.ZIndex = 5;
zone.Parent = body;
bindDragZone(zone);
end;
​createDragEdge("Top", UDim2.new(1, 0, 0, EDGE_THICKNESS), UDim2.new(0, 0, 0, 0));
createDragEdge("Bottom", UDim2.new(1, 0, 0, EDGE_THICKNESS), UDim2.new(0, 0, 1, -EDGE_THICKNESS));
createDragEdge("Left", UDim2.new(0, EDGE_THICKNESS, 1, -EDGE_THICKNESS * 2), UDim2.new(0, 0, 0, EDGE_THICKNESS));
createDragEdge("Right", UDim2.new(0, EDGE_THICKNESS, 1, -EDGE_THICKNESS * 2), UDim2.new(1, -EDGE_THICKNESS, 0, EDGE_THICKNESS));
