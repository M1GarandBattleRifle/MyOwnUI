-- atomsui Lib v1.1 - Modern dark theme with Color Picker
-- Made for Hado (Bacolod City, March 2026)

local atomsui = {}
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

-- Helper: create instance with props
local function create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    return inst
end

-- Draggable utility
local function makeDraggable(frame)
    local dragging, dragInput, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Notification system
local notifs = {}
function atomsui:Notify(title, text, duration)
    duration = duration or 5

    local frame = create("Frame", {
        Size = UDim2.new(0, 280, 0, 70),
        Position = UDim2.new(1, -300, 1, -90 - (#notifs * 80)),
        BackgroundColor3 = Color3.fromRGB(30, 30, 35),
        BorderSizePixel = 0,
        Parent = CoreGui:FindFirstChild("atomsuiScreen") or create("ScreenGui", {Name = "atomsuiScreen", Parent = CoreGui})
    })
    create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = frame})
    create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(45,45,50), Color3.fromRGB(30,30,35)),
        Parent = frame
    })

    create("TextLabel", {
        Size = UDim2.new(1,0,0,20), BackgroundTransparency = 1,
        Text = title, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 15,
        Parent = frame
    })

    create("TextLabel", {
        Size = UDim2.new(1,0,1,-20), Position = UDim2.new(0,0,0,20),
        BackgroundTransparency = 1, Text = text, TextColor3 = Color3.fromRGB(210,210,210),
        Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true,
        Parent = frame
    })

    table.insert(notifs, frame)

    local slideIn = TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {
        Position = frame.Position + UDim2.new(0,0,0,-80)
    })
    slideIn:Play()

    task.delay(duration, function()
        local slideOut = TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {
            Position = frame.Position + UDim2.new(1,0,0,0)
        })
        slideOut:Play()
        slideOut.Completed:Connect(function()
            frame:Destroy()
            table.remove(notifs, table.find(notifs, frame))
        end)
    end)
end

-- Window
function atomsui:CreateWindow(title, size)
    local screen = create("ScreenGui", {Name = "atomsui", Parent = CoreGui})
    local win = create("Frame", {
        Size = size or UDim2.new(0, 680, 0, 480),
        Position = UDim2.new(0.5, -340, 0.5, -240),
        BackgroundColor3 = Color3.fromRGB(22, 22, 28),
        BorderSizePixel = 0,
        Parent = screen
    })
    create("UICorner", {CornerRadius = UDim.new(0, 14), Parent = win})
    create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(35,35,42), Color3.fromRGB(22,22,28)),
        Parent = win
    })

    local titleBar = create("TextLabel", {
        Size = UDim2.new(1,0,0,38), BackgroundTransparency = 1,
        Text = title, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 17,
        Parent = win
    })

    makeDraggable(win)

    local content = create("Frame", {
        Size = UDim2.new(1,0,1,-38), Position = UDim2.new(0,0,0,38),
        BackgroundTransparency = 1, Parent = win
    })

    local windowObj = {tabs = {}, currentTab = nil, frame = win}

    function windowObj:AddTab(name)
        local tabBtn = create("TextButton", {
            Size = UDim2.new(0, 110, 0, 32), BackgroundColor3 = Color3.fromRGB(30,30,38),
            Text = name, TextColor3 = Color3.fromRGB(190,190,210), Font = Enum.Font.GothamSemibold, TextSize = 14,
            Parent = win
        })
        create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = tabBtn})

        local tabPage = create("ScrollingFrame", {
            Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Visible = false,
            ScrollBarThickness = 5, ScrollBarImageColor3 = Color3.fromRGB(90,90,110),
            Parent = content
        })
        create("UIListLayout", {Padding = UDim.new(0,10), Parent = tabPage})

        tabBtn.MouseButton1Click:Connect(function()
            if windowObj.currentTab then windowObj.currentTab.Visible = false end
            tabPage.Visible = true
            windowObj.currentTab = tabPage
        end)

        table.insert(windowObj.tabs, tabPage)
        return tabPage
    end

    function windowObj:AddSection(tab, title)
        local sec = create("Frame", {
            Size = UDim2.new(1,0,0,0), BackgroundColor3 = Color3.fromRGB(28,28,36),
            BorderSizePixel = 0, Parent = tab
        })
        create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = sec})

        create("TextLabel", {
            Size = UDim2.new(1,0,0,34), BackgroundTransparency = 1,
            Text = title, TextColor3 = Color3.fromRGB(140,160,255), Font = Enum.Font.GothamSemibold, TextSize = 15,
            Parent = sec
        })

        local contentFrame = create("Frame", {
            Size = UDim2.new(1,-20,1,-34), Position = UDim2.new(0,10,0,34),
            BackgroundTransparency = 1, Parent = sec
        })
        create("UIListLayout", {Padding = UDim.new(0,8), Parent = contentFrame})

        local sectionObj = {}

        -- Toggle
        function sectionObj:AddToggle(name, default, callback)
            local tog = create("Frame", {Size = UDim2.new(1,0,0,28), BackgroundTransparency = 1, Parent = contentFrame})
            create("TextLabel", {Size = UDim2.new(0.8,0,1,0), BackgroundTransparency = 1, Text = name, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = tog})

            local btn = create("TextButton", {
                Size = UDim2.new(0,44,0,22), Position = UDim2.new(1,-54,0.5,-11),
                BackgroundColor3 = default and Color3.fromRGB(80,200,120) or Color3.fromRGB(90,90,100),
                Text = "", Parent = tog
            })
            create("UICorner", {CornerRadius = UDim.new(0,11), Parent = btn})

            local state = default
            btn.MouseButton1Click:Connect(function()
                state = not state
                btn.BackgroundColor3 = state and Color3.fromRGB(80,200,120) or Color3.fromRGB(90,90,100)
                callback(state)
            end)
        end

        -- Button
        function sectionObj:AddButton(name, callback)
            local btn = create("TextButton", {
                Size = UDim2.new(1,0,0,32), BackgroundColor3 = Color3.fromRGB(45,45,55),
                Text = name, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 14,
                Parent = contentFrame
            })
            create("UICorner", {CornerRadius = UDim.new(0,9), Parent = btn})
            btn.MouseButton1Click:Connect(callback)
        end

        -- Textbox
        function sectionObj:AddTextbox(name, default, callback)
            local boxFrame = create("Frame", {Size = UDim2.new(1,0,0,30), BackgroundTransparency = 1, Parent = contentFrame})
            create("TextLabel", {Size = UDim2.new(0.7,0,1,0), BackgroundTransparency = 1, Text = name, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13, Parent = boxFrame})

            local input = create("TextBox", {
                Size = UDim2.new(0,160,0,24), Position = UDim2.new(1,-170,0.5,-12),
                BackgroundColor3 = Color3.fromRGB(50,50,58), Text = default or "",
                TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13,
                Parent = boxFrame
            })
            create("UICorner", {CornerRadius = UDim.new(0,7), Parent = input})

            input.FocusLost:Connect(function(enter)
                if enter then callback(input.Text) end
            end)
        end

        -- Slider
        function sectionObj:AddSlider(name, min, max, default, callback)
            local sFrame = create("Frame", {Size = UDim2.new(1,0,0,36), BackgroundTransparency = 1, Parent = contentFrame})
            local lbl = create("TextLabel", {Size = UDim2.new(1,0,0,18), BackgroundTransparency = 1, Text = name.." : "..default, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13, Parent = sFrame})

            local bar = create("Frame", {Size = UDim2.new(1,0,0,8), Position = UDim2.new(0,0,0,24), BackgroundColor3 = Color3.fromRGB(60,60,70), Parent = sFrame})
            create("UICorner", {CornerRadius = UDim.new(0,4), Parent = bar})

            local fill = create("Frame", {Size = UDim2.new((default-min)/(max-min),0,1,0), BackgroundColor3 = Color3.fromRGB(110,160,255), Parent = bar})
            create("UICorner", {CornerRadius = UDim.new(0,4), Parent = fill})

            local dragging = false
            bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end end)
            bar.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

            UserInputService.InputChanged:Connect(function(i)
                if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
                    local rel = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                    fill.Size = UDim2.new(rel, 0, 1, 0)
                    local val = math.floor(min + (max-min)*rel)
                    lbl.Text = name.." : "..val
                    callback(val)
                end
            end)
        end

        -- Dropdown
        function sectionObj:AddDropdown(name, options, default, callback)
            local ddFrame = create("Frame", {Size = UDim2.new(1,0,0,30), BackgroundTransparency = 1, Parent = contentFrame})
            local lbl = create("TextLabel", {Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = name..": "..(default or options[1]), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13, Parent = ddFrame})

            local list = create("ScrollingFrame", {
                Size = UDim2.new(1,0,0,120), Position = UDim2.new(0,0,1,5),
                BackgroundColor3 = Color3.fromRGB(35,35,42), Visible = false,
                ScrollBarThickness = 5, Parent = ddFrame
            })
            create("UICorner", {CornerRadius = UDim.new(0,8), Parent = list})
            create("UIListLayout", {Padding = UDim.new(0,4), Parent = list})

            for _, opt in ipairs(options) do
                local btn = create("TextButton", {
                    Size = UDim2.new(1,0,0,26), BackgroundColor3 = Color3.fromRGB(45,45,52),
                    Text = opt, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13,
                    Parent = list
                })
                create("UICorner", {CornerRadius = UDim.new(0,6), Parent = btn})
                btn.MouseButton1Click:Connect(function()
                    lbl.Text = name..": "..opt
                    list.Visible = false
                    callback(opt)
                end)
            end

            ddFrame.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 then
                    list.Visible = not list.Visible
                end
            end)
        end

        -- Keybind
        function sectionObj:AddKeybind(name, defaultKey, callback)
            local kbFrame = create("Frame", {Size = UDim2.new(1,0,0,30), BackgroundTransparency = 1, Parent = contentFrame})
            create("TextLabel", {Size = UDim2.new(0.7,0,1,0), BackgroundTransparency = 1, Text = name, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13, Parent = kbFrame})

            local btn = create("TextButton", {
                Size = UDim2.new(0,110,0,24), Position = UDim2.new(1,-120,0.5,-12),
                BackgroundColor3 = Color3.fromRGB(55,55,65), Text = defaultKey and defaultKey.Name or "[None]",
                TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13,
                Parent = kbFrame
            })
            create("UICorner", {CornerRadius = UDim.new(0,7), Parent = btn})

            local binding = false
            btn.MouseButton1Click:Connect(function()
                binding = true
                btn.Text = "[...]"
            end)

            UserInputService.InputBegan:Connect(function(input)
                if binding and input.KeyCode ~= Enum.KeyCode.Unknown then
                    binding = false
                    btn.Text = "["..input.KeyCode.Name.."]"
                    callback(input.KeyCode)
                end
            end)
        end

        -- Color Picker (new)
        function sectionObj:AddColorpicker(name, defaultColor, defaultAlpha, callback)
            defaultColor = defaultColor or Color3.fromRGB(255, 80, 80)
            defaultAlpha = defaultAlpha or 1

            local cpFrame = create("Frame", {Size = UDim2.new(1,0,0,34), BackgroundTransparency = 1, Parent = contentFrame})
            create("TextLabel", {Size = UDim2.new(0.75,0,1,0), BackgroundTransparency = 1, Text = name, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.Gotham, TextSize = 13, Parent = cpFrame})

            local preview = create("Frame", {
                Size = UDim2.new(0,36,0,36), Position = UDim2.new(1,-46,0,-2),
                BackgroundColor3 = defaultColor, BorderSizePixel = 0, Parent = cpFrame
            })
            create("UICorner", {CornerRadius = UDim.new(0,8), Parent = preview})

            local alphaLayer = create("Frame", {
                Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0),
                BackgroundTransparency = 1-defaultAlpha, Parent = preview
            })

            -- Popup
            local popup = create("Frame", {
                Size = UDim2.new(0,240,0,190), Position = UDim2.new(1,-250,0,40),
                BackgroundColor3 = Color3.fromRGB(32,32,38), Visible = false, BorderSizePixel = 0,
                ZIndex = 10, Parent = cpFrame
            })
            create("UICorner", {CornerRadius = UDim.new(0,12), Parent = popup})

            -- Hue bar
            local hueBar = create("Frame", {Size = UDim2.new(0,18,0,150), Position = UDim2.new(0,200,0,20), Parent = popup})
            create("UIGradient", {
                Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromHSV(0,1,1)),
                    ColorSequenceKeypoint.new(0.167, Color3.fromHSV(0.167,1,1)),
                    ColorSequenceKeypoint.new(0.333, Color3.fromHSV(0.333,1,1)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5,1,1)),
                    ColorSequenceKeypoint.new(0.667, Color3.fromHSV(0.667,1,1)),
                    ColorSequenceKeypoint.new(0.833, Color3.fromHSV(0.833,1,1)),
                    ColorSequenceKeypoint.new(1, Color3.fromHSV(1,1,1))
                },
                Rotation = 90, Parent = hueBar
            })
            create("UICorner", {CornerRadius = UDim.new(0,6), Parent = hueBar})

            local hueDot = create("Frame", {Size = UDim2.new(0,24,0,8), Position = UDim2.new(0,-3,0,0), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 2, BorderColor3 = Color3.new(0,0,0), Parent = hueBar})

            -- Alpha slider
            local alphaBar = create("Frame", {Size = UDim2.new(0,180,0,18), Position = UDim2.new(0,10,0,170), BackgroundColor3 = Color3.new(1,1,1), Parent = popup})
            create("UIGradient", {
                Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(1,0)},
                Parent = alphaBar
            })
            create("UICorner", {CornerRadius = UDim.new(0,8), Parent = alphaBar})

            local alphaDot = create("Frame", {Size = UDim2.new(0,8,0,24), Position = UDim2.new(0,0,0.5,-12), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 2, BorderColor3 = Color3.new(0,0,0), Parent = alphaBar})

            local currentPrev = create("Frame", {
                Size = UDim2.new(0,50,0,50), Position = UDim2.new(0,140,0,20),
                BackgroundColor3 = defaultColor, Parent = popup
            })
            create("UICorner", {CornerRadius = UDim.new(0,10), Parent = currentPrev})

            local hue, sat, val, alp = 0, 1, 1, defaultAlpha
            local pickingHue, pickingAlpha = false, false

            preview.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 then
                    popup.Visible = not popup.Visible
                end
            end)

            hueBar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then pickingHue = true end end)
            hueBar.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then pickingHue = false end end)

            alphaBar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then pickingAlpha = true end end)
            alphaBar.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then pickingAlpha = false end end)

            UserInputService.InputChanged:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseMovement then
                    if pickingHue then
                        local rel = math.clamp((i.Position.Y - hueBar.AbsolutePosition.Y) / hueBar.AbsoluteSize.Y, 0, 1)
                        hue = 1 - rel
                        hueDot.Position = UDim2.new(0, -3, rel, -4)
                        local col = Color3.fromHSV(hue, sat, val)
                        currentPrev.BackgroundColor3 = col
                        preview.BackgroundColor3 = col
                        alphaLayer.BackgroundTransparency = 1 - alp
                        callback(col, alp)
                    end
                    if pickingAlpha then
                        local rel = math.clamp((i.Position.X - alphaBar.AbsolutePosition.X) / alphaBar.AbsoluteSize.X, 0, 1)
                        alp = 1 - rel
                        alphaDot.Position = UDim2.new(rel, -4, 0.5, -12)
                        alphaLayer.BackgroundTransparency = 1 - alp
                        callback(currentPrev.BackgroundColor3, alp)
                    end
                end
            end)

            -- Initial set
            local initCol = Color3.fromHSV(0,1,1) -- example
            preview.BackgroundColor3 = defaultColor
            alphaLayer.BackgroundTransparency = 1 - defaultAlpha
        end

        return sectionObj
    end

    return windowObj
end

return atomsui
