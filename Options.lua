-- Esc > Options > AddOns > Damage Assistant: the addon on or off, the table
-- shown or hidden, and its place back to the top left. The card is as in Quest
-- Assistant's options (user, 2026-12-24): a checkbox, a name, under them what
-- it does; right of them a picture as high as the card (984 x 512 at the left
-- of a 1024 x 512 file).
local _, ns = ...

local CW = 600
local PW, PH = 400, 208
local TW = CW - PW - 16   -- the words' room

local function Make()
	if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
	local f = CreateFrame("Frame")
	f:Hide()   -- then OnShow runs on every opening, the first too
	local head = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	head:SetPoint("TOPLEFT", 16, -16)
	head:SetText("Damage Assistant")

	-- Smaller than the name, tick and words (user, 2026-12-24); the same head
	-- in all of John Dezzer's addons.
	local power = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
	power:SetSize(20, 20)
	power:SetPoint("LEFT", head, "RIGHT", 10, 0)
	local plabel = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	plabel:SetPoint("LEFT", power, "RIGHT", 1, 0)
	local function ShowPower(on)
		power:SetChecked(on)
		plabel:SetText(on and "The addon is |cff66ff66on|r" or "The addon is |cffff6060off|r")
	end
	power:SetScript("OnClick", function(self) ns.SetTurnedOff(not self:GetChecked()) end)
	power:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("Reloads the interface.", 1, 1, 1)
		GameTooltip:Show()
	end)
	power:SetScript("OnLeave", function() GameTooltip:Hide() end)

	local card = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
	card:SetSize(CW, PH + 8)
	card:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -14)
	if card.SetBackdrop then
		card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
		card:SetBackdropColor(0.05, 0.04, 0.03, 0.9)
	end
	local function Border(r, g, b, a)
		if card.SetBackdropBorderColor then card:SetBackdropBorderColor(r, g, b, a) end
	end
	Border(0.6, 0.5, 0.3, 0.8)
	local pic = card:CreateTexture(nil, "ARTWORK")
	pic:SetPoint("TOPRIGHT", -4, -4)
	pic:SetSize(PW, PH)
	pic:SetTexture("Interface\\AddOns\\DamageAssistant\\Media\\damage")
	pic:SetTexCoord(0, 984 / 1024, 0, 1)
	local check = CreateFrame("CheckButton", nil, card, "UICheckButtonTemplate")
	check:SetSize(26, 26)
	check:SetPoint("TOPLEFT", 4, -6)
	local label = card:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	label:SetPoint("TOPLEFT", check, "TOPRIGHT", 2, -7)
	label:SetWidth(TW - 26)
	label:SetJustifyH("LEFT")
	label:SetText("Damage table")
	local text = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	text:SetPoint("TOPLEFT", label, "BOTTOMLEFT", -20, -10)
	text:SetWidth(TW - 10)
	text:SetJustifyH("LEFT")
	text:SetSpacing(2)
	text:SetText("Damage of your last fight and of all time, yours and your pet's, by spell.")

	-- Off: the picture greys out.
	local function Refresh()
		local on, usable = ns.Shown(), not ns.TurnedOff()
		check:SetChecked(on)
		check:SetEnabled(usable)
		local shade = usable and 1 or 0.5
		label:SetTextColor(shade, shade, shade)
		text:SetTextColor(shade, shade, shade)
		pic:SetDesaturated(not (on and usable))
		pic:SetAlpha((on and usable) and 1 or 0.35)
	end
	check:SetScript("OnClick", function(self)
		ns.SetShown(self:GetChecked() and true or false)
		Refresh()
	end)
	-- The whole card is the switch.
	card:EnableMouse(true)
	card:SetScript("OnMouseUp", function() if check:IsEnabled() then check:Click() end end)
	for _, w in ipairs({ card, check }) do
		w:SetScript("OnEnter", function() Border(1, 0.82, 0, 1) end)
		w:SetScript("OnLeave", function() Border(0.6, 0.5, 0.3, 0.8) end)
	end

	local reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	reset:SetSize(120, 22)
	reset:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -14)
	reset:SetText("Reset position")
	reset:SetScript("OnClick", ns.ResetPosition)

	f:SetScript("OnShow", function()
		ShowPower(not ns.TurnedOff())
		reset:SetEnabled(not ns.TurnedOff())
		Refresh()
	end)
	Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(f, "Damage Assistant"))
end

local ok, err = pcall(Make)
if not ok then DamageAssistant_ReportError("Options", err) end
