local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local palette = require(shared:WaitForChild("CozyCatalog")).palette
local W = {palette = palette}
local handlers = setmetatable({}, {__mode = "k"})

function W.color(key)
    return Color3.fromHex(palette[key] or key)
end

function W.corner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 10)
    corner.Parent = object
end

function W.frame(parent, tint)
    local frame = Instance.new("Frame")
    frame.BorderSizePixel = 0
    if tint then frame.BackgroundColor3 = W.color(tint) else frame.BackgroundTransparency = 1 end
    frame.Parent = parent
    return frame
end

local function textStyle(object, text, size, tint)
    object.Text = text
    object.Font = Enum.Font.GothamBold
    object.TextSize = size or 14
    object.TextWrapped = true
    object.BorderSizePixel = 0
    object.TextColor3 = W.color(tint or "cocoa")
end

function W.label(parent, text, size, tint)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    textStyle(label, text, size, tint)
    label.Parent = parent
    return label
end

function W.button(parent, text, tint, activate)
    local button = Instance.new("TextButton")
    textStyle(button, text, 14)
    button.BackgroundColor3 = W.color(tint or "cream")
    W.corner(button)
    handlers[button] = activate
    button.Activated:Connect(activate)
    button.Parent = parent
    return button
end

function W.activate(button)
    local handler = handlers[button]
    if handler and button.Interactable then handler(); return true end
    return false
end

function W.textBox(parent, placeholder)
    local input = Instance.new("TextBox")
    textStyle(input, "", 16)
    input.PlaceholderText = placeholder
    input.PlaceholderColor3 = W.color("6B5044")
    input.BackgroundColor3 = W.color("cream")
    input.ClearTextOnFocus = false
    W.corner(input)
    input.Parent = parent
    return input
end

function W.scroll(parent)
    local scroll = Instance.new("ScrollingFrame")
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new()
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.VerticalScrollBarInset = Enum.ScrollBarInset.Always
    scroll.ScrollBarThickness = 5
    scroll.ScrollBarImageColor3 = W.color("sun")
    scroll.Parent = parent
    return scroll
end

function W.rows(scroll)
    local content = W.frame(scroll)
    content.Size = UDim2.new(1, -4, 0, 0)
    content.AutomaticSize = Enum.AutomaticSize.Y
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = content
    local order = 0
    local row = {}
    local function add(object, height)
        order += 1
        object.LayoutOrder = order
        object.Size = UDim2.new(1, 0, 0, height)
        return object
    end
    function row.label(text, size, height)
        return add(W.label(content, text, size, "cream"), height or 32)
    end
    function row.button(text, tint, activate, height)
        return add(W.button(content, text, tint, activate), height or 46)
    end
    function row.columns(height)
        local columns = add(W.frame(content), height)
        local count = 0
        return function(object, width)
            object.Parent = columns
            object.Position = UDim2.new(count, 3, 0, 0)
            object.Size = UDim2.new(width, -6, 1, 0)
            count += width
            return object
        end, columns
    end
    return row
end

function W.image(parent)
    local image = Instance.new("ImageLabel")
    image.BackgroundTransparency = 1
    image.ScaleType = Enum.ScaleType.Fit
    image.Parent = parent
    return image
end

function W.asset(image, asset)
    image.Visible = asset ~= nil
    image.Image = if asset then asset.url else ""
    image.ImageRectOffset = if asset and asset.rectSize then Vector2.new(asset.x, asset.y) else Vector2.zero
    image.ImageRectSize = if asset and asset.rectSize then Vector2.new(asset.rectSize, asset.rectSize) else Vector2.zero
end

return W
