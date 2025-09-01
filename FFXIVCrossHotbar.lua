-- FFXIVCrossHotbar/FFXIVCrossHotbar.lua
-- Author: Aelinore
-- Version: 3.2.0 - Enhanced with custom borders and side images
-- Description: FFXIV Cross Hotbar with custom button borders and decorative elements

-- -----------------------------------------------------------------------------
-- Debug Information
-- -----------------------------------------------------------------------------
--DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99FFXIVCrossHotbar: Lua file loaded (v3.2.0).|r")

-- -----------------------------------------------------------------------------
-- Key Binding Definitions (Global)
-- -----------------------------------------------------------------------------
BINDING_HEADER_FFXIVCROSSHOTBAR = "FFXIV Cross Hotbar";
MainMenuBar:Hide()

-- Page switching
BINDING_NAME_SWITCHPAGE1 = "Switch to Page 1";
BINDING_NAME_SWITCHPAGE2 = "Switch to Page 2";
BINDING_NAME_SWITCHPAGE3 = "Switch to Page 3";
BINDING_NAME_SWITCHPAGE4 = "Switch to Page 4";
BINDING_NAME_SWITCHPAGE5 = "Switch to Page 5";
BINDING_NAME_SWITCHPAGE6 = "Switch to Page 6";
BINDING_NAME_SWITCHPAGE7 = "Switch to Page 7";
BINDING_NAME_SWITCHPAGE8 = "Switch to Page 8 (LT+RT Bar)";

-- 24 independent skill trigger bindings
local actionKeyNames = { "X", "Y", "B", "A", "Left", "Up", "Right", "Down" };
BINDING_NAME_LT_ACTION1 = "LT - Action 1 ("..actionKeyNames[1]..")";
BINDING_NAME_LT_ACTION2 = "LT - Action 2 ("..actionKeyNames[2]..")";
BINDING_NAME_LT_ACTION3 = "LT - Action 3 ("..actionKeyNames[3]..")";
BINDING_NAME_LT_ACTION4 = "LT - Action 4 ("..actionKeyNames[4]..")";
BINDING_NAME_LT_ACTION5 = "LT - Action 5 ("..actionKeyNames[5]..")";
BINDING_NAME_LT_ACTION6 = "LT - Action 6 ("..actionKeyNames[6]..")";
BINDING_NAME_LT_ACTION7 = "LT - Action 7 ("..actionKeyNames[7]..")";
BINDING_NAME_LT_ACTION8 = "LT - Action 8 ("..actionKeyNames[8]..")";
BINDING_NAME_RT_ACTION1 = "RT - Action 1 ("..actionKeyNames[1]..")";
BINDING_NAME_RT_ACTION2 = "RT - Action 2 ("..actionKeyNames[2]..")";
BINDING_NAME_RT_ACTION3 = "RT - Action 3 ("..actionKeyNames[3]..")";
BINDING_NAME_RT_ACTION4 = "RT - Action 4 ("..actionKeyNames[4]..")";
BINDING_NAME_RT_ACTION5 = "RT - Action 5 ("..actionKeyNames[5]..")";
BINDING_NAME_RT_ACTION6 = "RT - Action 6 ("..actionKeyNames[6]..")";
BINDING_NAME_RT_ACTION7 = "RT - Action 7 ("..actionKeyNames[7]..")";
BINDING_NAME_RT_ACTION8 = "RT - Action 8 ("..actionKeyNames[8]..")";
BINDING_NAME_BOTH_ACTION1 = "LT+RT - Action 1 ("..actionKeyNames[1]..")";
BINDING_NAME_BOTH_ACTION2 = "LT+RT - Action 2 ("..actionKeyNames[2]..")";
BINDING_NAME_BOTH_ACTION3 = "LT+RT - Action 3 ("..actionKeyNames[3]..")";
BINDING_NAME_BOTH_ACTION4 = "LT+RT - Action 4 ("..actionKeyNames[4]..")";
BINDING_NAME_BOTH_ACTION5 = "LT+RT - Action 5 ("..actionKeyNames[5]..")";
BINDING_NAME_BOTH_ACTION6 = "LT+RT - Action 6 ("..actionKeyNames[6]..")";
BINDING_NAME_BOTH_ACTION7 = "LT+RT - Action 7 ("..actionKeyNames[7]..")";
BINDING_NAME_BOTH_ACTION8 = "LT+RT - Action 8 ("..actionKeyNames[8]..")";

-- -----------------------------------------------------------------------------
-- Plugin Main Table
-- -----------------------------------------------------------------------------

FFXIVCrossHotbar = {};
local CH = FFXIVCrossHotbar;

-- Configuration for background textures and static elements
CH.config = {
    zoomBgPath = "Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\bg\\bg",
    zoomBgAlpha = 0.2,
    zoomBgWidth = 287,
    zoomBgHeight = 100,
    
    -- NEW: Custom border and decoration settings
    buttonBorderPath = "Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\borders\\button_border",
    buttonMaskPath = "Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\masks\\button_mask",
    leftDecorationPath = "Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\decorations\\left_decoration",
    rightDecorationPath = "Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\decorations\\right_decoration",
    
    -- Decoration settings
    decorationWidth = 128,
    decorationHeight = 128,
    decorationAlpha = 0.8,
};

-- Plugin state variables (not saved)
CH.state = {
    modifier = { ctrl = false, alt = false, both = false },
    isBothBarActiveByKeybind = false,
    currentPage = 1,
    maxPages = 7,
    cursorHasSwappedItem = false,
    shiftHeld = false,
    pageSwitchOccurred = false,
};

-- -----------------------------------------------------------------------------
-- Database and Configuration
-- -----------------------------------------------------------------------------

-- CH.db will point to the global saved variable CrossHotbarDB
CH.db = nil;

--- Initialize database, fill with defaults if user is first time
function CH:InitializeDatabase()
    -- Define default values for all configurable options
    local defaults = {
        global = {
            scale = 1.0,
            position = { point = "BOTTOM", xOffset = 0, yOffset = 90 },
            debugMode = false,
            hasBeenInitialized = false, 
            setHUDKeybinding = true,
        },
        bars = {
            showLT = true,
            showRT = true,
            showBoth = true,
            spacingFromCenter = 150,
            zoomScale = 1.10,
            shrinkScale = 0.8,
        },
        buttons = {
            size = 40,
            spacing = 42,
            crossInnerSpacing = 5,
            groupOffset = 70,
            -- NEW: Button border and mask settings
            showBorders = true,
            showMasks = true,
            borderAlpha = 1.0,
            maskAlpha = 0.7,
        },
        labels = {
            show = true,
            offsetY = 28,
            fontSize = 14,
            font = "Fonts\\FRIZQT__.TTF",
            fontColor = { r = 1, g = 1, b = 1, a = 0.9 },
            text = { prefix = FFXIV_CP_LOCALS["INDICATOR_PREFIX"], suffix = "RB", lt = "LT", rt = "RT", both = "LT + RT" },
        },
        pageIndicator = {
            show = true,
            offsetX = -22,
            offsetY = -63,
            rbBgPath = "Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\bg\\RB.tga",
            rbBgWidth = 30,
            rbBgHeight = 20,
        },
        separator = {
            show = true,
            width = 1.3,
            height = 60,
            texture = "Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\bg\\Flat.tga",
        },
        -- NEW: Decoration settings
        decorations = {
            show = true,
            leftShow = true,
            rightShow = true,
            alpha = 0.8,
            offsetY = 0,
        },
        colors = {
            outOfRange = { r = 1.0, g = 0.2, b = 0.2 },
            outOfMana  = { r = 0.3, g = 0.5, b = 1.0 },
            unusable   = { r = 0.4, g = 0.4, b = 0.4 },
            normal     = { r = 1.0, g = 1.0, b = 1.0 },
        }
    };

    if not CrossHotbarDB then
        CrossHotbarDB = {};
    end
    CH.db = CrossHotbarDB;

    local function checkAndSetDefaults(savedTable, defaultTable)
        for key, value in pairs(defaultTable) do
            if type(value) == "table" then
                if type(savedTable[key]) ~= "table" then
                    savedTable[key] = {};
                end
                checkAndSetDefaults(savedTable[key], value);
            elseif savedTable[key] == nil then
                savedTable[key] = value;
            end
        end
    end

    checkAndSetDefaults(CH.db, defaults);
end

-- -----------------------------------------------------------------------------
-- Core Functionality - Layout Refresh
-- -----------------------------------------------------------------------------

--- Recalculate and apply all UI element positions, sizes, and scaling based on database settings
function CH:RefreshLayout()
    if not CH.LTFrame then return end;

    local db = CH.db;

    -- 1. Apply overall scaling and positioning
    local mainScale = db.global.scale;
    CH.LTFrame:SetScale(mainScale);
    CH.RTFrame:SetScale(mainScale);
    CH.BothFrame:SetScale(mainScale);
    CH.Separator:SetScale(mainScale);
    CH.PageIndicatorFrame:SetScale(mainScale);
    
    -- NEW: Apply scaling to decoration frames
    if CH.LeftDecoration then CH.LeftDecoration:SetScale(mainScale); end
    if CH.RightDecoration then CH.RightDecoration:SetScale(mainScale); end

    CH.LTFrame:ClearAllPoints();
    CH.RTFrame:ClearAllPoints();
    CH.BothFrame:ClearAllPoints();
    CH.Separator:ClearAllPoints();
    CH.PageIndicatorFrame:ClearAllPoints();
    
    CH.LTFrame:SetPoint("CENTER", UIParent, db.global.position.point, db.global.position.xOffset - db.bars.spacingFromCenter, db.global.position.yOffset);
    CH.RTFrame:SetPoint("CENTER", UIParent, db.global.position.point, db.global.position.xOffset + db.bars.spacingFromCenter, db.global.position.yOffset);
    CH.BothFrame:SetPoint("CENTER", UIParent, db.global.position.point, db.global.position.xOffset, db.global.position.yOffset);
    CH.Separator:SetPoint("CENTER", UIParent, db.global.position.point, db.global.position.xOffset, db.global.position.yOffset);
    CH.PageIndicatorFrame:SetPoint("CENTER", CH.Separator, "CENTER", db.pageIndicator.offsetX, db.pageIndicator.offsetY);

    -- NEW: Position decoration frames
    if CH.LeftDecoration then
        CH.LeftDecoration:ClearAllPoints();
        CH.LeftDecoration:SetPoint("RIGHT", CH.LTFrame, "LEFT", -20, db.decorations.offsetY);
    end
    if CH.RightDecoration then
        CH.RightDecoration:ClearAllPoints();
        CH.RightDecoration:SetPoint("LEFT", CH.RTFrame, "RIGHT", 20, db.decorations.offsetY);
    end

    -- 2. Apply button sizes and layouts
    CH:ApplyButtonLayouts();

    -- 3. Apply other component settings
    CH.LTFrame.label:SetFont(db.labels.font, db.labels.fontSize, "OUTLINE");
    CH.RTFrame.label:SetFont(db.labels.font, db.labels.fontSize, "OUTLINE");
    CH.BothFrame.label:SetFont(db.labels.font, db.labels.fontSize, "OUTLINE");
    
    CH.LTFrame.label:SetTextColor(db.labels.fontColor.r, db.labels.fontColor.g, db.labels.fontColor.b, db.labels.fontColor.a);
    CH.RTFrame.label:SetTextColor(db.labels.fontColor.r, db.labels.fontColor.g, db.labels.fontColor.b, db.labels.fontColor.a);
    CH.BothFrame.label:SetTextColor(db.labels.fontColor.r, db.labels.fontColor.g, db.labels.fontColor.b, db.labels.fontColor.a);

    CH.LTFrame.label:SetText(db.labels.text.lt);
    CH.RTFrame.label:SetText(db.labels.text.rt);
    CH.BothFrame.label:SetText(db.labels.text.both);

    CH.LTFrame.label:SetPoint("CENTER", 0, db.labels.offsetY);
    CH.RTFrame.label:SetPoint("CENTER", 0, db.labels.offsetY);
    CH.BothFrame.label:SetPoint("CENTER", 0, db.labels.offsetY);

    CH.Separator:SetWidth(db.separator.width);
    CH.Separator:SetHeight(db.separator.height);

    -- 4. Apply show/hide toggles
    if db.bars.showLT then CH.LTFrame:Show() else CH.LTFrame:Hide() end;
    if db.bars.showRT then CH.RTFrame:Show() else CH.RTFrame:Hide() end;
    if db.labels.show then
        CH.LTFrame.label:Show(); CH.RTFrame.label:Show(); CH.BothFrame.label:Show();
    else
        CH.LTFrame.label:Hide(); CH.RTFrame.label:Hide(); CH.BothFrame.label:Hide();
    end
    if db.pageIndicator.show then CH.PageIndicatorFrame:Show() else CH.PageIndicatorFrame:Hide() end;
    if db.separator.show then CH.Separator:Show() else CH.Separator:Hide() end;
    
    -- NEW: Apply decoration visibility and alpha
    if CH.LeftDecoration then
        if db.decorations.show and db.decorations.leftShow then
            CH.LeftDecoration:Show();
            CH.LeftDecoration:SetAlpha(db.decorations.alpha);
        else
            CH.LeftDecoration:Hide();
        end
    end
    if CH.RightDecoration then
        if db.decorations.show and db.decorations.rightShow then
            CH.RightDecoration:Show();
            CH.RightDecoration:SetAlpha(db.decorations.alpha);
        else
            CH.RightDecoration:Hide();
        end
    end
    
    -- NEW: Update button borders and masks
    CH:UpdateButtonBordersAndMasks();
end

--- Apply button sizes and positions
function CH:ApplyButtonLayouts()
    local db = CH.db;
    local buttonSize = db.buttons.size;
    local buttonSpacing = db.buttons.spacing;
    local crossInnerSpacing = db.buttons.crossInnerSpacing;
    local groupOffset = db.buttons.groupOffset;

    local verticalOffset = (buttonSize + crossInnerSpacing) / 2;
    local positions = {
        [1] = { -groupOffset - buttonSpacing, 0 }, [2] = { -groupOffset, verticalOffset }, [3] = { -groupOffset + buttonSpacing, 0 }, [4] = { -groupOffset, -verticalOffset },
        [5] = { groupOffset - buttonSpacing, 0 }, [6] = { groupOffset, verticalOffset }, [7] = { groupOffset + buttonSpacing, 0 }, [8] = { groupOffset, -verticalOffset },
    };

    local framesToUpdate = { CH.LTFrame, CH.RTFrame, CH.BothFrame };
    for _, frame in pairs(framesToUpdate) do
        if frame and frame.content and frame.content.buttons then
            for i = 1, 8 do
                local btn = frame.content.buttons[i];
                btn:SetWidth(buttonSize);
                btn:SetHeight(buttonSize);
                btn:ClearAllPoints();
                btn:SetPoint("CENTER", frame.content, "CENTER", positions[i][1], positions[i][2]);
                
                -- NEW: Update border and mask sizes
                if btn.customBorder then
                    btn.customBorder:SetWidth(buttonSize + 4);
                    btn.customBorder:SetHeight(buttonSize + 4);
                end
                if btn.customMask then
                    btn.customMask:SetWidth(buttonSize);
                    btn.customMask:SetHeight(buttonSize);
                end
            end
        end
    end
end

-- NEW: Update button borders and masks visibility and alpha
function CH:UpdateButtonBordersAndMasks()
    local db = CH.db
    local framesToUpdate = { CH.LTFrame, CH.RTFrame, CH.BothFrame }

    for _, frame in pairs(framesToUpdate) do
        if frame and frame.content and frame.content.buttons then
            for i = 1, 8 do
                local btn = frame.content.buttons[i]

                -- Border visibility
                if btn.customBorder then
                    if db.buttons.showBorders then
                        btn.customBorder:Show()
                        btn.customBorder:SetAlpha(db.buttons.borderAlpha or 1.0)
                    else
                        btn.customBorder:Hide()
                    end
                end

                -- Mask visibility
                if btn.customMask then
                    if db.buttons.showMasks then
                        btn.customMask:Show()
                        btn.customMask:SetAlpha(db.buttons.maskAlpha or 0.7)
                        if btn.icon then btn.icon:Show() end
                    else
                        btn.customMask:Hide()
                        if btn.icon then btn.icon:SetParent(btn) end -- restore to button if masks off
                    end
                end
            end
        end
    end
end


-- -----------------------------------------------------------------------------
-- Core Functionality - Button Updates
-- -----------------------------------------------------------------------------

function CH:UpdateButtonDisplay(button)
    local action = button.action;
    if not action then return end;
    local texture = GetActionTexture(action);
    local count = GetActionCount(action);
    if button.icon then
        if texture then button.icon:SetTexture(texture); button.icon:Show(); else button.icon:Hide(); end
    end
    if button.Count then
        if count and count > 1 then button.Count:SetText(tostring(count)); button.Count:Show(); else button.Count:Hide(); end
    end
end

function CH:UpdateButtonState(button)
    if not button or not button:IsShown() then return end
    local action = button.action;
    if not action or not HasAction(action) then 
        button.icon:SetVertexColor(CH.db.colors.normal.r, CH.db.colors.normal.g, CH.db.colors.normal.b);
        button:SetChecked(0);
        return
    end
    local isUsable, notEnoughMana = IsUsableAction(action);
    local outOfRange = (IsActionInRange(action) == 0);
    local col = CH.db.colors;
    if outOfRange then button.icon:SetVertexColor(col.outOfRange.r, col.outOfRange.g, col.outOfRange.b);
    elseif notEnoughMana then button.icon:SetVertexColor(col.outOfMana.r, col.outOfMana.g, col.outOfMana.b);
    elseif not isUsable then button.icon:SetVertexColor(col.unusable.r, col.unusable.g, col.unusable.b);
    else button.icon:SetVertexColor(col.normal.r, col.normal.g, col.normal.b); end
end

function CH:UpdateAllButtonDisplays()
    for i = 1, 8 do
        CH:UpdateButtonDisplay(CH.LTFrame.content.buttons[i]);
        CH:UpdateButtonDisplay(CH.RTFrame.content.buttons[i]);
    end
    if CH.BothFrame and CH.BothFrame.content.buttons then
        for i = 1, 8 do CH:UpdateButtonDisplay(CH.BothFrame.content.buttons[i]); end
    end
end

function CH:UpdateAllButtonStates()
    local visibleFrames = {};
    if CH.LTFrame:IsShown() then table.insert(visibleFrames, CH.LTFrame.content); end
    if CH.RTFrame:IsShown() then table.insert(visibleFrames, CH.RTFrame.content); end
    if CH.BothFrame:IsShown() then table.insert(visibleFrames, CH.BothFrame.content); end
    for _, frame in pairs(visibleFrames) do
        if frame.buttons then
            for i = 1, 8 do CH:UpdateButtonState(frame.buttons[i]); end
        end
    end
end

-- -----------------------------------------------------------------------------
-- Core Functionality - UI Creation
-- -----------------------------------------------------------------------------

function CH:CreateButtonBorderAndMask(button, buttonName)
    -- Create a frame to hold the mask
    button.customMaskFrame = CreateFrame("Frame", buttonName.."MaskFrame", button)
    button.customMaskFrame:SetAllPoints(button)

    -- Mask texture (rounded image with transparent corners)
    button.customMask = button.customMaskFrame:CreateTexture(buttonName.."MaskTex", "ARTWORK")
    button.customMask:SetTexture(CH.config.buttonMaskPath)
    button.customMask:SetAllPoints(button.customMaskFrame)
    button.customMask:SetAlpha(CH.db.buttons.maskAlpha or 0.7)

    -- Re-parent the icon into the mask frame
    if button.icon then
        button.icon:ClearAllPoints()
        button.icon:SetAllPoints(button.customMaskFrame)
        button.icon:SetParent(button.customMaskFrame)
    end

    -- Optional: custom border always on top
    button.customBorder = button:CreateTexture(buttonName.."CustomBorder", "OVERLAY")
    button.customBorder:SetTexture(CH.config.buttonBorderPath)
    button.customBorder:SetAllPoints(button)
    button.customBorder:SetAlpha(CH.db.buttons.borderAlpha or 1.0)
end



function CH:CreateButtonsForBar(parentFrame, namePrefix, actionSlotOffset)
    parentFrame.buttons = {};
    for i = 1, 8 do
        local btnName = namePrefix .. i;
        local btn = CreateFrame("CheckButton", btnName, parentFrame, "ActionButtonTemplate");
        btn:SetID(i);
        btn.icon = _G[btnName .. "Icon"]; btn.Count = _G[btnName .. "Count"]; btn.HotKey = _G[btnName .. "HotKey"]; btn.cooldown = _G[btnName .. "Cooldown"];
        if not btn.icon then btn.icon = btn:CreateTexture(nil, "BACKGROUND"); btn.icon:SetAllPoints(btn); end
        if btn.Count then btn.Count:Hide() end
        btn.action = actionSlotOffset + i;
		    -- HIDE DEFAULT WOW BORDERS
        local normalTexture = _G[btnName .. "NormalTexture"];
        if normalTexture then
            normalTexture:Hide();
        end
        btn:SetNormalTexture(nil);
        btn:SetPushedTexture(nil);
        btn:SetHighlightTexture(nil);
        
        -- NEW: Create custom border and mask for each button
        CH:CreateButtonBorderAndMask(btn, btnName);
        
        -- Create cooldown time text
        btn.cooldownText = btn.cooldown:CreateFontString(nil, "OVERLAY");
        btn.cooldownText:SetFont(CH.db.labels.font, CH.db.labels.fontSize + 2, "OUTLINE");
        btn.cooldownText:SetPoint("BOTTOMLEFT", 2, 2);
        btn.cooldownText:Hide();

        btn:RegisterForClicks("LeftButtonUp", "RightButtonUp");
        btn:RegisterForDrag("LeftButton");
        btn:SetScript("OnClick", function()
            if ( CursorHasItem() or CursorHasSpell() or CH.state.cursorHasSwappedItem ) then
                PlaceAction(btn.action); ClearCursor(); CH.state.cursorHasSwappedItem = false; btn:SetChecked(0); btn.clicked = nil;
            else UseAction(btn.action); btn:SetChecked(1); btn.clicked = 0.15; end
        end);
        btn:SetScript("OnDragStart", function() PickupAction(btn.action); end);
        btn:SetScript("OnReceiveDrag", function()
            PlaceAction(btn.action); if not (CursorHasItem() or CursorHasSpell()) then CH.state.cursorHasSwappedItem = true; end
            CH:UpdateButtonDisplay(btn); CH:UpdateButtonState(btn);
        end);
        btn.lastUpdateTime = GetTime();
        btn:SetScript("OnUpdate", function()
            local now = GetTime();
            local elapsed = now - btn.lastUpdateTime;
            btn.lastUpdateTime = now;

            if ( btn.clicked ) then
                btn.clicked = btn.clicked - elapsed;
                if ( btn.clicked <= 0 ) then
                    btn.clicked = nil;
                    btn:SetChecked(0);
                end
            end
            
            btn.lastRangeCheck = (btn.lastRangeCheck or 0) + elapsed;
            if (btn.lastRangeCheck > 0.2) then
                CH:UpdateButtonState(btn);
                btn.lastRangeCheck = 0;
            end

            -- Manual cooldown handling
            local action = btn.action;
            local start, duration, enable = GetActionCooldown(action);
            
            local macroText = GetActionText(action);
            if (macroText) then
                local castCommandPos = string.find(macroText, "/cast ");
                local useCommandPos = string.find(macroText, "/use ");
                
                local spellName;
                local commandPos;

                if castCommandPos and (not useCommandPos or castCommandPos < useCommandPos) then
                    commandPos = castCommandPos + 6;
                elseif useCommandPos then
                    commandPos = useCommandPos + 5;
                end

                if commandPos then
                    local endPos = string.find(macroText, "\n", commandPos);
                    if endPos then
                        spellName = string.sub(macroText, commandPos, endPos - 1);
                    else
                        spellName = string.sub(macroText, commandPos);
                    end
                    local optionEnd = string.find(spellName, "]");
                    if optionEnd then
                        spellName = string.sub(spellName, optionEnd + 1);
                    end
                    spellName = string.gsub(spellName, "^%s*(.-)%s*$", "%1");
                    
                    if spellName and spellName ~= "" then
                        local s_start, s_duration, s_enable = GetSpellCooldown(spellName, BOOKTYPE_SPELL);
                        if s_duration > duration then
                            start, duration, enable = s_start, s_duration, s_enable;
                        end
                    end
                end
            end
            
            if (btn.cooldown) then
                CooldownFrame_SetTimer(btn.cooldown, start, duration, enable);
            end

            if ( enable == 1 and duration > 1.5 ) then
                local remaining = (start + duration) - now;
                if ( remaining > 0 ) then 
                    btn.cooldownText:SetText(math.floor(remaining + 0.5));
                    btn.cooldownText:Show();
                else
                    btn.cooldownText:Hide();
                end
            else
                btn.cooldownText:Hide();
            end
        end);
        
        btn:SetScript("OnEnter", function()
            if (this.action) then
                GameTooltip:SetOwner(this, "ANCHOR_RIGHT");
                GameTooltip:SetAction(this.action);
                GameTooltip:Show();
            end
        end);
        btn:SetScript("OnLeave", function()
            GameTooltip:Hide();
        end);

        parentFrame.buttons[i] = btn;
    end
end

-- NEW: Create decorative side elements
function CH:CreateDecorations()
    -- Left decoration
    CH.LeftDecoration = CreateFrame("Frame", "CrossHotbar_LeftDecoration", UIParent);
    CH.LeftDecoration:SetWidth(CH.config.decorationWidth);
    CH.LeftDecoration:SetHeight(CH.config.decorationHeight);
    local leftTexture = CH.LeftDecoration:CreateTexture(nil, "BACKGROUND");
    leftTexture:SetTexture(CH.config.leftDecorationPath);
    leftTexture:SetAllPoints(CH.LeftDecoration);
    leftTexture:SetAlpha(CH.config.decorationAlpha);
    
    -- Right decoration  
    CH.RightDecoration = CreateFrame("Frame", "CrossHotbar_RightDecoration", UIParent);
    CH.RightDecoration:SetWidth(CH.config.decorationWidth);
    CH.RightDecoration:SetHeight(CH.config.decorationHeight);
    local rightTexture = CH.RightDecoration:CreateTexture(nil, "BACKGROUND");
    rightTexture:SetTexture(CH.config.rightDecorationPath);
    rightTexture:SetAllPoints(CH.RightDecoration);
    rightTexture:SetAlpha(CH.config.decorationAlpha);
end

function CH:CreateBothBar()
    CH.BothFrame = CreateFrame("Frame", "CrossBar_Both", UIParent);
    CH.BothFrame:SetWidth(400);
    CH.BothFrame:SetHeight(150);
    CH.BothFrame.content = CreateFrame("Frame", nil, CH.BothFrame); CH.BothFrame.content:SetAllPoints(CH.BothFrame);
    CH.BothFrame.bg = CH.BothFrame.content:CreateTexture(nil, "BACKGROUND");
    CH.BothFrame.bg:SetTexture(CH.config.zoomBgPath);
    CH.BothFrame.bg:SetAlpha(CH.config.zoomBgAlpha);
    CH.BothFrame.bg:SetWidth(CH.config.zoomBgWidth);
    CH.BothFrame.bg:SetHeight(CH.config.zoomBgHeight);
    CH.BothFrame.bg:SetPoint("CENTER", CH.BothFrame.content, "CENTER");
    CH.BothFrame.bg:Hide();
    CH:CreateButtonsForBar(CH.BothFrame.content, "CrossBar_Both_Button", 112);
    CH.BothFrame.label = CH.BothFrame.content:CreateFontString(nil, "OVERLAY");
    CH.BothFrame:Hide();
end

function CH:CreateHotbars()
    -- LT Frame
    CH.LTFrame = CreateFrame("Frame", "CrossBar_L", UIParent);
    CH.LTFrame:SetWidth(400);
    CH.LTFrame:SetHeight(150);
    CH.LTFrame.content = CreateFrame("Frame", nil, CH.LTFrame); CH.LTFrame.content:SetAllPoints(CH.LTFrame);
    CH.LTFrame.bg = CH.LTFrame.content:CreateTexture(nil, "BACKGROUND");
    CH.LTFrame.bg:SetTexture(CH.config.zoomBgPath);
    CH.LTFrame.bg:SetAlpha(CH.config.zoomBgAlpha);
    CH.LTFrame.bg:SetWidth(CH.config.zoomBgWidth);
    CH.LTFrame.bg:SetHeight(CH.config.zoomBgHeight);
    CH.LTFrame.bg:SetPoint("CENTER", CH.LTFrame.content, "CENTER");
    CH.LTFrame.bg:Hide();
    CH.LTFrame.label = CH.LTFrame.content:CreateFontString(nil, "OVERLAY");
    -- RT Frame
    CH.RTFrame = CreateFrame("Frame", "CrossBar_R", UIParent);
    CH.RTFrame:SetWidth(400);
    CH.RTFrame:SetHeight(150);
    CH.RTFrame.content = CreateFrame("Frame", nil, CH.RTFrame); CH.RTFrame.content:SetAllPoints(CH.RTFrame);
    CH.RTFrame.bg = CH.RTFrame.content:CreateTexture(nil, "BACKGROUND");
    CH.RTFrame.bg:SetTexture(CH.config.zoomBgPath);
    CH.RTFrame.bg:SetAlpha(CH.config.zoomBgAlpha);
    CH.RTFrame.bg:SetWidth(CH.config.zoomBgWidth);
    CH.RTFrame.bg:SetHeight(CH.config.zoomBgHeight);
    CH.RTFrame.bg:SetPoint("CENTER", CH.RTFrame.content, "CENTER");
    CH.RTFrame.bg:Hide();
    CH.RTFrame.label = CH.RTFrame.content:CreateFontString(nil, "OVERLAY");
    -- Create Buttons
    CH:CreateButtonsForBar(CH.LTFrame.content, "CrossBar_L_Button", 0);
    CH:CreateButtonsForBar(CH.RTFrame.content, "CrossBar_R_Button", 8);
    CH:CreateBothBar();
    
    -- NEW: Create decorative elements
    CH:CreateDecorations();
    
    -- Separator
    local sep = CreateFrame("Frame", nil, UIParent);
    local tex = sep:CreateTexture(nil, "ARTWORK"); tex:SetTexture(CH.db.separator.texture); tex:SetAllPoints(sep);
    CH.Separator = sep;
    -- Page Indicator
    local pi = CreateFrame("Frame", "CrossHotbarPageIndicator", UIParent); pi:SetHeight(20);
    CH.PageIndicatorFrame = pi;
    local p_prefix = pi:CreateFontString(nil, "OVERLAY"); p_prefix:SetFont(CH.db.labels.font, CH.db.labels.fontSize, "OUTLINE"); p_prefix:SetTextColor(1,1,1,0.9);
    p_prefix:SetPoint("LEFT", pi, "LEFT", 0, 0);
    p_prefix:SetText(CH.db.labels.text.prefix);
    CH.PageNumber = pi:CreateFontString(nil, "OVERLAY"); CH.PageNumber:SetFont(CH.db.labels.font, CH.db.labels.fontSize, "OUTLINE"); CH.PageNumber:SetTextColor(1,1,1,0.9); CH.PageNumber:SetPoint("LEFT", p_prefix, "RIGHT", 5, 0); CH.PageNumber:SetText(CH.state.currentPage);
    local p_suffix = pi:CreateFontString(nil, "OVERLAY"); p_suffix:SetFont(CH.db.labels.font, CH.db.labels.fontSize, "OUTLINE"); p_suffix:SetTextColor(1,1,1,0.9); p_suffix:SetPoint("LEFT", p_prefix, "RIGHT", 45, 0); p_suffix:SetText(CH.db.labels.text.suffix);
    local rbBg = pi:CreateTexture(nil, "BACKGROUND"); rbBg:SetTexture(CH.db.pageIndicator.rbBgPath);
    rbBg:SetWidth(CH.db.pageIndicator.rbBgWidth);
    rbBg:SetHeight(CH.db.pageIndicator.rbBgHeight);
    rbBg:SetPoint("CENTER", p_suffix, "CENTER");
    pi:SetWidth(p_prefix:GetStringWidth() + CH.PageNumber:GetStringWidth() + p_suffix:GetStringWidth()+10);
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99FFXIVCrossHotbar: Hotbars created with custom borders and decorations!|r");
end

function CH:UpdateActionSlots()
    local page = CH.state.currentPage or 1;
    local pageOffset = (page - 1) * 16;
    for i = 1, 8 do
        CH.LTFrame.content.buttons[i].action = pageOffset + i;
        CH.RTFrame.content.buttons[i].action = pageOffset + 8 + i;
    end
end

function CH:SwitchPage(page)
    if not page or page < 1 or page > CH.state.maxPages then return end
    CH.state.isBothBarActiveByKeybind = false;
    CH.BothFrame:Hide(); CH.LTFrame:Show(); CH.RTFrame:Show(); CH.Separator:Show();
    CH.PageNumber:SetText(page);
    if CH.state.currentPage == page then return end
    CH.state.currentPage = page;
    CH:UpdateActionSlots(); CH:UpdateAllButtonDisplays(); CH:UpdateAllButtonStates();
    PlaySoundFile("Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\main\\RB.mp3");
    CH.state.pageSwitchOccurred = true;
end

function CH:SwitchToBothBar()
    if CH.state.isBothBarActiveByKeybind then return end;
    CH.state.isBothBarActiveByKeybind = true;
    CH.LTFrame:Hide(); CH.RTFrame:Hide(); CH.Separator:Hide(); CH.BothFrame:Show();
    CH.state.pageSwitchOccurred = true;
    CH.PageNumber:SetText("8");
    PlaySoundFile("Interface\\AddOns\\FFXIVCrossHotbar\\src\\assets\\main\\RB.mp3");
end

function CH:TriggerAction(barType, buttonIndex)
    local isCtrl, isAlt = IsControlKeyDown(), IsAltKeyDown();
    if barType == "LT" and (not isCtrl or isAlt) then return end
    if barType == "RT" and (not isAlt or isCtrl) then return end
    if barType == "BOTH" and (not isCtrl or not isAlt) then return end

    local targetFrame;
    if barType == "LT" then targetFrame = CH.LTFrame.content;
    elseif barType == "RT" then targetFrame = CH.RTFrame.content;
    elseif barType == "BOTH" then targetFrame = CH.BothFrame.content;
    end

    if targetFrame and targetFrame:IsShown() then
        local buttonIDMap = {[1]=5, [2]=6, [3]=7, [4]=8, [5]=1, [6]=2, [7]=3, [8]=4};
        local buttonID = buttonIDMap[buttonIndex];
        local button = targetFrame.buttons[buttonID];
        if button then
            if CH.db.global.debugMode then
                DEFAULT_CHAT_FRAME:AddMessage("|cffFFFF00[Debug]|r Triggering action on button: |cff99ccff" .. button:GetName() .. "|r (Action ID: " .. button.action .. ")");
            end
            UseAction(button.action);
            button:SetChecked(1);
            button.clicked = 0.15;
        end
    end
end

local function createPageSwitchHandler(page)
    return function()
        CH:SwitchPage(page);
    end
end

local function createDirectTriggerHandler(barType, buttonIndex)
    return function() CH:TriggerAction(barType, buttonIndex); end
end

function CH:SetDefaultKeybindings()
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99FFXIVCrossHotbar:|r Setting up all default keybindings...");
    
    local triggerBinds = {
        { prefix = "CTRL-", command = "LT_ACTION" },
        { prefix = "ALT-", command = "RT_ACTION" },
        { prefix = "ALT-CTRL-", command = "BOTH_ACTION" },
    };
    for _, bindInfo in pairs(triggerBinds) do
        for i = 1, 8 do
            SetBinding(bindInfo.prefix .. i, bindInfo.command .. i);
        end
    end

    for i = 1, 8 do
        SetBinding("SHIFT-" .. i, "SWITCHPAGE" .. i);
    end

    SetBinding("CTRL-W", "MOVEFORWARD");
    SetBinding("CTRL-S", "MOVEBACKWARD");
    SetBinding("CTRL-A", "STRAFELEFT");
    SetBinding("CTRL-D", "STRAFERIGHT");
    SetBinding("D", "STRAFERIGHT");
    SetBinding("A", "STRAFELEFT");
    SetBinding("4", "JUMP");
    SetBinding("9", "TARGETNEARESTENEMY");
    SetBinding("ALT-9", "TARGETNEARESTENEMY");
    SetBinding("CTRL-9", "TARGETNEARESTENEMY");
    SetBinding("SHIFT-9", "TOGGLEAUTORUN");
    
    if CH.db.global.setHUDKeybinding == true then
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99FFXIVCrossHotbar:|r Applying HUD Keybinding...");
        SetBinding("3", "TOGGLEGAMEMENU");
        SetBinding("2", "TOGGLEWORLDMAP");
        SetBinding("1", "TARGETNEARESTFRIEND");
        SetBinding("5", "TOGGLEQUESTLOG");
        SetBinding("6", "TOGGLECHARACTER0");
        SetBinding("7", "OPENALLBAGS");
        SetBinding("8", "TOGGLESPELLBOOK");
    end
    
    SaveBindings(GetCurrentBindingSet());
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99FFXIVCrossHotbar:|r All keybindings set successfully!");
    DEFAULT_CHAT_FRAME:AddMessage("A /reload might be needed for changes to appear in the menu.");
end

function CH:Initialize()
    CH:InitializeDatabase();

    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99FFXIVCrossHotbar: Initializing with enhanced visuals...|r");
    CH:CreateHotbars();
    
    CH:RefreshLayout();

    CH:UpdateActionSlots();
    CH:UpdateAllButtonDisplays();
    CH:UpdateAllButtonStates();

    for i=1, CH.state.maxPages do
        CreateFrame("Button", "SwitchPage"..i.."Button", UIParent):SetScript("OnClick", createPageSwitchHandler(i));
    end
    CreateFrame("Button", "SwitchPage8Button", UIParent):SetScript("OnClick", function() CH:SwitchToBothBar() end);

    for i=1, 8 do
        CreateFrame("Button", "FFXIVCrossHotbar_LT_Trigger"..i, UIParent):SetScript("OnClick", createDirectTriggerHandler("LT", i));
        CreateFrame("Button", "FFXIVCrossHotbar_RT_Trigger"..i, UIParent):SetScript("OnClick", createDirectTriggerHandler("RT", i));
        CreateFrame("Button", "FFXIVCrossHotbar_BOTH_Trigger"..i, UIParent):SetScript("OnClick", createDirectTriggerHandler("BOTH", i));
    end

    SLASH_FFXIVCROSSHOTBAR1 = "/ffxhb";
    SlashCmdList["FFXIVCROSSHOTBAR"] = function(msg)
        local args = {};
        for word in string.gfind(msg or "", "%S+") do
            table.insert(args, word);
        end
        local cmd = args[1];
        local param = args[2];
        local value = args[3];

        if cmd == "set" and param and value then
            local keys = {};
            for key in string.gfind(param, "[^%.]+") do table.insert(keys, key) end
            
            local targetTable = CH.db;
            for i = 1, table.getn(keys) - 1 do
                targetTable = targetTable[keys[i]];
                if type(targetTable) ~= "table" then
                    DEFAULT_CHAT_FRAME:AddMessage("FFXIVCrossHotbar: Invalid config key '" .. param .. "'");
                    return;
                end
            end

            local finalKey = keys[table.getn(keys)];
            local numValue = tonumber(value);
            if numValue then
                targetTable[finalKey] = numValue;
            else
                targetTable[finalKey] = value;
            end
            DEFAULT_CHAT_FRAME:AddMessage("FFXIVCrossHotbar: Set " .. param .. " to " .. value);
            CH:RefreshLayout();
        elseif cmd == "setupkeys" then
            CH:SetDefaultKeybindings();
        elseif cmd == "refresh" then
            CH:RefreshLayout();
        elseif cmd == "reset" then
            CrossHotbarDB = nil;
            ReloadUI();
        else
            DEFAULT_CHAT_FRAME:AddMessage("FFXIVCrossHotbar: Commands: /ffxhb [setupkeys|refresh|reset|set|config <key> <value>]");
        end
    end
end

function CH:OnUpdate(elapsed)
    if type(elapsed) ~= "number" then elapsed = 0 end
    local isCtrl, isAlt = IsControlKeyDown(), IsAltKeyDown();
    if (CH.state.modifier.ctrl ~= isCtrl) or (CH.state.modifier.alt ~= isAlt) then
        CH.state.modifier.ctrl, CH.state.modifier.alt = isCtrl, isAlt;
        local zoomScale = CH.db.bars.zoomScale;
        local shrinkScale = CH.db.bars.shrinkScale;
        if isCtrl and isAlt then
            if not CH.state.modifier.both then
                CH.state.modifier.both = true;
                if not CH.state.isBothBarActiveByKeybind then CH.LTFrame:Hide(); CH.RTFrame:Hide(); CH.Separator:Hide(); CH.BothFrame:Show(); end
                CH.BothFrame.content:SetScale(zoomScale); CH.BothFrame.bg:Show();
            end
        else
            if CH.state.modifier.both then
                CH.state.modifier.both = false;
                if not CH.state.isBothBarActiveByKeybind then CH.BothFrame:Hide(); CH.LTFrame:Show(); CH.RTFrame:Show(); CH.Separator:Show(); end
                CH.BothFrame.content:SetScale(1); CH.BothFrame.bg:Hide();
            end
            if isCtrl then
                CH.LTFrame.content:SetScale(zoomScale);
                CH.LTFrame.bg:Show();
                CH.RTFrame.content:SetScale(shrinkScale);
                CH.RTFrame.bg:Hide();
            elseif isAlt then
                CH.RTFrame.content:SetScale(zoomScale);
                CH.RTFrame.bg:Show();
                CH.LTFrame.content:SetScale(shrinkScale);
                CH.LTFrame.bg:Hide();
            else
                CH.LTFrame.content:SetScale(1);
                CH.LTFrame.bg:Hide();
                CH.RTFrame.content:SetScale(1);
                CH.RTFrame.bg:Hide();
            end
        end
    end
    local isShift = IsShiftKeyDown();
    if isShift then CH.state.shiftHeld = true;
    elseif CH.state.shiftHeld then
        if not CH.state.pageSwitchOccurred then CH:SwitchPage(1); end
        CH.state.shiftHeld, CH.state.pageSwitchOccurred = false, false;
    end
end

-- -----------------------------------------------------------------------------
-- Event Handling
-- -----------------------------------------------------------------------------
local ADDON_NAME = "FFXIVCrossHotbar"
local eventFrame = CreateFrame("Frame", "CrossHotbarEventFrame", UIParent);
eventFrame:RegisterEvent("ADDON_LOADED");
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD");
eventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED");
eventFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN");
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED");
eventFrame:RegisterEvent("UNIT_MANA");
eventFrame:RegisterEvent("SPELL_UPDATE_USABLE");
eventFrame:RegisterEvent("UNIT_AURA");
eventFrame:RegisterEvent("CURSOR_CHANGED");
eventFrame:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        CH:Initialize();
        this:SetScript("OnUpdate", function(_, elapsed) CH:OnUpdate(elapsed); end)
        this:UnregisterEvent("ADDON_LOADED");
    elseif event == "PLAYER_ENTERING_WORLD" then
        if CH.db and CH.db.global and not CH.db.global.hasBeenInitialized then
            if FFXIVConfigPanelFrame then
                FFXIVConfigPanelFrame:Show();
            end
            CH.db.global.hasBeenInitialized = true;
        end
        CH:UpdateActionSlots(); CH:UpdateAllButtonDisplays(); CH:UpdateAllButtonStates();
    elseif event == "ACTIONBAR_SLOT_CHANGED" then
        CH:UpdateAllButtonDisplays(); CH:UpdateAllButtonStates();
    elseif event == "SPELL_UPDATE_COOLDOWN" then
        CH:UpdateAllButtonDisplays();
    elseif event == "CURSOR_CHANGED" then
        if not (CursorHasItem() or CursorHasSpell()) then CH.state.cursorHasSwappedItem = false; end
    elseif event == "PLAYER_TARGET_CHANGED" or event == "UNIT_MANA" or event == "SPELL_UPDATE_USABLE" or event == "UNIT_AURA" then
        CH:UpdateAllButtonStates();
    end
end)