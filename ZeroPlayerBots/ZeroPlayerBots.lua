local title = "Zero PlayerBots"
local icon = "Interface\\Icons\\Ability_Warrior_BattleShout"
local locale = GetLocale()
local labels = {
  enUS = {
    add = "Summon a bot",
    addRole = "Summon by role",
    initialize = "Initialize",
    selected = "Selected bot",
    all = "All my bots",
    role = "Change selected bot's role",
    roles = { "DPS", "Tank", "Healer" },
    target = "Target: %s",
    noTarget = "Target: none",
    clearTarget = "Clear your target to initialize all your bots.",
    selectTarget = "Select one of your bots to initialize it.",
    sent = "Waiting for the server response...",
    classes = {
      "Warrior", "Paladin", "Hunter", "Rogue", "Priest",
      "Death Knight", "Shaman", "Mage", "Warlock", "Druid",
    },
  },
  zhCN = {
    add = "召唤 BOT",
    addRole = "按角色召唤",
    initialize = "初始化",
    selected = "初始化选中 BOT",
    all = "初始化我的所有 BOT",
    role = "切换选中 BOT 的角色",
    roles = { "输出", "坦克", "治疗" },
    target = "当前目标：%s",
    noTarget = "当前目标：无",
    clearTarget = "按 Esc 取消目标后，可初始化所有 BOT。",
    selectTarget = "选中自己召唤的 BOT，即可单独初始化。",
    sent = "等待服务器回应……",
    classes = {
      "战士", "圣骑士", "猎人", "潜行者", "牧师",
      "死亡骑士", "萨满祭司", "法师", "术士", "德鲁伊",
    },
  },
  zhTW = {
    add = "召喚 BOT",
    addRole = "按角色召喚",
    initialize = "初始化",
    selected = "初始化選取的 BOT",
    all = "初始化我的所有 BOT",
    role = "切換選取 BOT 的角色",
    roles = { "輸出", "坦克", "治療" },
    target = "目前目標：%s",
    noTarget = "目前目標：無",
    clearTarget = "按 Esc 取消目標後，即可初始化所有 BOT。",
    selectTarget = "選取自己召喚的 BOT，即可單獨初始化。",
    sent = "等待伺服器回應……",
    classes = {
      "戰士", "聖騎士", "獵人", "盜賊", "牧師",
      "死亡騎士", "薩滿祭司", "法師", "術士", "德魯伊",
    },
  },
}
local L = labels[locale] or labels.enUS
local classes = {
  { "WARRIOR", "Warrior" },
  { "PALADIN", "Paladin" },
  { "HUNTER", "Hunter" },
  { "ROGUE", "Rogue" },
  { "PRIEST", "Priest" },
  { "DEATHKNIGHT", "Death Knight" },
  { "SHAMAN", "Shaman" },
  { "MAGE", "Mage" },
  { "WARLOCK", "Warlock" },
  { "DRUID", "Druid" },
}

local panel = CreateFrame("Frame", "ZeroPlayerBotsPanel", UIParent)
panel:SetWidth(368)
panel:SetHeight(484)
panel:SetPoint("CENTER")
panel:SetFrameStrata("DIALOG")
panel:SetClampedToScreen(true)
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart", panel.StartMoving)
panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
panel:SetBackdrop({
  bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = true,
  tileSize = 16,
  edgeSize = 16,
  insets = { left = 4, right = 4, top = 4, bottom = 4 },
})
panel:SetBackdropColor(0.06, 0.07, 0.09, 0.96)
panel:SetBackdropBorderColor(0.67, 0.53, 0.30)
panel:Hide()

local function AddText(template, x, y, width)
  local text = panel:CreateFontString(nil, "OVERLAY", template)
  text:SetPoint("TOPLEFT", panel, "TOPLEFT", x, y)
  text:SetWidth(width)
  text:SetJustifyH("LEFT")
  return text
end

local function AddButton(label, x, y, width)
  local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  button:SetPoint("TOPLEFT", panel, "TOPLEFT", x, y)
  button:SetWidth(width)
  button:SetHeight(26)
  button:SetText(label)
  return button
end

local header = AddText("GameFontNormalLarge", 18, -16, 305)
header:SetText(title)
local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -5, -5)
close:SetScript("OnClick", function()
  panel:Hide()
end)

local summon = AddText("GameFontNormal", 18, -51, 332)
summon:SetText(L.add)
local summonRole = AddText("GameFontNormal", 18, -229, 332)
summonRole:SetText(L.addRole)
local initialize = AddText("GameFontNormal", 18, -287, 332)
initialize:SetText(L.initialize)
local targetText = AddText("GameFontHighlight", 18, -308, 332)
local hint = AddText("GameFontHighlightSmall", 18, -361, 332)
local roleTitle = AddText("GameFontNormal", 18, -387, 332)
roleTitle:SetText(L.role)
local status = AddText("GameFontHighlightSmall", 18, -449, 332)

local function SendCommand(command)
  status:SetText(L.sent)
  SendChatMessage(command, "SAY")
end

for index, class in ipairs(classes) do
  local column = (index - 1) % 2
  local row = math.floor((index - 1) / 2)
  local button = AddButton(L.classes[index], 18 + 170 * column, -72 - 30 * row, 162)
  local color = RAID_CLASS_COLORS[class[1]]
  if color then
    button:GetFontString():SetTextColor(color.r, color.g, color.b)
  end
  local command = ".pb add class " .. class[2]
  button:SetScript("OnClick", function()
    SendCommand(command)
  end)
end

local selected = AddButton(L.selected, 18, -327, 162)
local all = AddButton(L.all, 188, -327, 162)

local function HasPlayerTarget()
  return UnitIsPlayer("target") and not UnitIsUnit("player", "target")
end

local targetButtons = { selected }
for index, role in ipairs({ "dps", "tank", "healer" }) do
  local x = 18 + 113 * (index - 1)
  local summonButton = AddButton(L.roles[index], x, -249, 106)
  local summonCommand = ".pb add role " .. role
  summonButton:SetScript("OnClick", function()
    SendCommand(summonCommand)
  end)

  local button = AddButton(L.roles[index], x, -407, 106)
  local command = ".pb role set " .. role
  button:SetScript("OnClick", function()
    if HasPlayerTarget() then
      SendCommand(command)
    end
  end)
  targetButtons[#targetButtons + 1] = button
end

local function UpdateTarget()
  local hasPlayerTarget = HasPlayerTarget()
  for _, button in ipairs(targetButtons) do
    if hasPlayerTarget then
      button:Enable()
    else
      button:Disable()
    end
  end

  if UnitExists("target") then
    targetText:SetText(string.format(L.target, UnitName("target") or "?"))
    hint:SetText(L.clearTarget)
    all:Disable()
  else
    targetText:SetText(L.noTarget)
    hint:SetText(L.selectTarget)
    all:Enable()
  end
end

selected:SetScript("OnClick", function()
  if HasPlayerTarget() then
    SendCommand(".pb init")
  end
end)
all:SetScript("OnClick", function()
  if not UnitExists("target") then
    SendCommand(".pb init")
  end
end)

panel:RegisterEvent("PLAYER_TARGET_CHANGED")
panel:RegisterEvent("UNIT_NAME_UPDATE")
panel:RegisterEvent("CHAT_MSG_SYSTEM")
panel:SetScript("OnShow", UpdateTarget)
panel:SetScript("OnEvent", function(self, event, message)
  if event == "PLAYER_TARGET_CHANGED" or (event == "UNIT_NAME_UPDATE" and message == "target") then
    UpdateTarget()
  elseif event == "CHAT_MSG_SYSTEM" and message and message:find("^PlayerBots: ") then
    status:SetText(message:sub(#"PlayerBots: " + 1))
  end
end)

local function TogglePanel()
  if panel:IsShown() then
    panel:Hide()
  else
    panel:Show()
  end
end

local minimapButton = CreateFrame("Button", "ZeroPlayerBotsMinimapButton", Minimap)
minimapButton:SetWidth(31)
minimapButton:SetHeight(31)
minimapButton:SetPoint("CENTER", Minimap, "CENTER", -62, 46)
minimapButton:SetFrameLevel(Minimap:GetFrameLevel() + 8)
minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local minimapIcon = minimapButton:CreateTexture(nil, "ARTWORK")
minimapIcon:SetTexture(icon)
minimapIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
minimapIcon:SetWidth(18)
minimapIcon:SetHeight(18)
minimapIcon:SetPoint("CENTER")
local minimapBorder = minimapButton:CreateTexture(nil, "OVERLAY")
minimapBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
minimapBorder:SetWidth(52)
minimapBorder:SetHeight(52)
minimapBorder:SetPoint("TOPLEFT")
minimapButton:SetScript("OnClick", TogglePanel)
minimapButton:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:SetText(title)
  GameTooltip:Show()
end)
minimapButton:SetScript("OnLeave", function()
  GameTooltip:Hide()
end)

SLASH_ZEROPLAYERBOTS1 = "/zpb"
SlashCmdList.ZEROPLAYERBOTS = TogglePanel
