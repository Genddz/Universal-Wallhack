local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

player.CharacterAdded:Connect(function(c)
	character = c
end)

-- states
local fly=false
local noclip=false
local speed=false
local esp=false
local healthESP=false

-- GUI
local gui=Instance.new("ScreenGui")
gui.Parent=player.PlayerGui
gui.ResetOnSpawn=false

local main=Instance.new("Frame",gui)
main.Size=UDim2.new(0,330,0,250)
main.Position=UDim2.new(0.5,-165,0.5,-125)
main.BackgroundColor3=Color3.fromRGB(30,30,30)
main.Active=true
main.Draggable=true
Instance.new("UICorner",main)

-- gradient
local gradient=Instance.new("UIGradient",main)
gradient.Color=ColorSequence.new{
	ColorSequenceKeypoint.new(0,Color3.fromRGB(0,170,255)),
	ColorSequenceKeypoint.new(1,Color3.fromRGB(170,0,255))
}

-- title
local title=Instance.new("TextLabel",main)
title.Size=UDim2.new(1,0,0,35)
title.Text="Genddz HUB"
title.TextColor3=Color3.new(1,1,1)
title.BackgroundTransparency=1
title.Font=Enum.Font.GothamBold
title.TextSize=24

-- tabs
local tabBar=Instance.new("Frame",main)
tabBar.Size=UDim2.new(1,0,0,30)
tabBar.Position=UDim2.new(0,0,0,35)
tabBar.BackgroundTransparency=1

local playerTab=Instance.new("TextButton",tabBar)
playerTab.Size=UDim2.new(0.5,0,1,0)
playerTab.Text="Player"
playerTab.BackgroundColor3=Color3.fromRGB(0,170,255)
playerTab.TextColor3=Color3.new(1,1,1)

local visualTab=Instance.new("TextButton",tabBar)
visualTab.Size=UDim2.new(0.5,0,1,0)
visualTab.Position=UDim2.new(0.5,0,0,0)
visualTab.Text="Visual"
visualTab.BackgroundColor3=Color3.fromRGB(170,0,255)
visualTab.TextColor3=Color3.new(1,1,1)

-- pages
local playerPage=Instance.new("Frame",main)
playerPage.Size=UDim2.new(1,0,1,-70)
playerPage.Position=UDim2.new(0,0,0,70)
playerPage.BackgroundTransparency=1

local visualPage=Instance.new("Frame",main)
visualPage.Size=playerPage.Size
visualPage.Position=playerPage.Position
visualPage.BackgroundTransparency=1
visualPage.Visible=false

local function layout(frame)
	local l=Instance.new("UIListLayout",frame)
	l.Padding=UDim.new(0,6)
	l.HorizontalAlignment=Enum.HorizontalAlignment.Center
end

layout(playerPage)
layout(visualPage)

-- toggle button creator
local function createToggle(parent,name,callback)

	local btn=Instance.new("TextButton",parent)
	btn.Size=UDim2.new(0.9,0,0,36)
	btn.Text=name.." : OFF"
	btn.BackgroundColor3=Color3.fromRGB(40,40,40)
	btn.TextColor3=Color3.new(1,1,1)
	btn.Font=Enum.Font.Gotham
	btn.TextSize=14
	Instance.new("UICorner",btn)

	local state=false

	btn.MouseButton1Click:Connect(function()

		state=not state

		btn.Text=name.." : "..(state and "ON" or "OFF")

		if state then
			btn.BackgroundColor3=Color3.fromRGB(0,200,120)
		else
			btn.BackgroundColor3=Color3.fromRGB(40,40,40)
		end

		callback(state)

	end)

end

-- PLAYER TAB
createToggle(playerPage,"Fly",function(v)
	fly=v
end)

createToggle(playerPage,"Noclip",function(v)
	noclip=v
end)

createToggle(playerPage,"Speed",function(v)
	speed=v
	if character and character:FindFirstChild("Humanoid") then
		character.Humanoid.WalkSpeed=v and 40 or 16
	end
end)

-- VISUAL TAB
createToggle(visualPage,"ESP",function(v)
	esp=v
end)

createToggle(visualPage,"Health ESP",function(v)
	healthESP=v
end)

-- tab switching
playerTab.MouseButton1Click:Connect(function()
	playerPage.Visible=true
	visualPage.Visible=false
end)

visualTab.MouseButton1Click:Connect(function()
	playerPage.Visible=false
	visualPage.Visible=true
end)

-- UI toggle
UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	if input.KeyCode==Enum.KeyCode.RightShift then
		main.Visible=not main.Visible
	end
end)

-- fly system
local bv

RunService.RenderStepped:Connect(function()

	if fly and character then

		local root=character:FindFirstChild("HumanoidRootPart")

		if root and not bv then
			bv=Instance.new("BodyVelocity")
			bv.MaxForce=Vector3.new(9e9,9e9,9e9)
			bv.Parent=root
		end

		local move=Vector3.zero

		if UIS:IsKeyDown(Enum.KeyCode.W) then
			move+=workspace.CurrentCamera.CFrame.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.S) then
			move-=workspace.CurrentCamera.CFrame.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.A) then
			move-=workspace.CurrentCamera.CFrame.RightVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.D) then
			move+=workspace.CurrentCamera.CFrame.RightVector
		end

		if bv then
			bv.Velocity=move*70
		end

	else
		if bv then
			bv:Destroy()
			bv=nil
		end
	end

end)

-- noclip
RunService.Stepped:Connect(function()

	if noclip and character then
		for _,v in pairs(character:GetDescendants()) do
			if v:IsA("BasePart") then
				v.CanCollide=false
			end
		end
	else
		if character then
			for _,v in pairs(character:GetDescendants()) do
				if v:IsA("BasePart") then
					v.CanCollide=true
				end
			end
		end
	end

end)

-- ESP systems
RunService.RenderStepped:Connect(function()

	for _,p in pairs(Players:GetPlayers()) do
		if p~=player and p.Character then

			local char=p.Character
			local head=char:FindFirstChild("Head")
			local hum=char:FindFirstChild("Humanoid")

			-- Highlight ESP
			local h=char:FindFirstChild("Highlight")

			if esp then
				if not h then
					h=Instance.new("Highlight")
					h.Parent=char
				end
			else
				if h then
					h:Destroy()
				end
			end

			-- Health ESP
			if head and hum then

				local bill=head:FindFirstChild("HP")

				if healthESP then

					if not bill then
						bill=Instance.new("BillboardGui")
						bill.Name="HP"
						bill.Size=UDim2.new(0,100,0,25)
						bill.AlwaysOnTop=true
						bill.Parent=head

						local txt=Instance.new("TextLabel")
						txt.Name="Text"
						txt.Size=UDim2.new(1,0,1,0)
						txt.BackgroundTransparency=1
						txt.TextColor3=Color3.new(1,0,0)
						txt.Parent=bill
					end

					bill.Text.Text="HP : "..math.floor(hum.Health)

				else
					if bill then
						bill:Destroy()
					end
				end

			end

		end
	end

end)
