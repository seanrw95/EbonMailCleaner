local frame = CreateFrame("Frame")
local deleteTimer = nil
local deletedCount = 0

local function DeleteNextMail()
    local numItems = GetInboxNumItems()
    
    for i = numItems, 1, -1 do
        local _, _, _, subject = GetInboxHeaderInfo(i)
        
        if subject and string.find(subject, "Sale Pending:") then
            DeleteInboxItem(i)
            deletedCount = deletedCount + 1
            return 
        end
    end
    
    if deleteTimer then
        deleteTimer:Cancel()
        deleteTimer = nil
    end
    
    if deletedCount > 0 then
        print("|cff00ff00EbonMailCleaner:|r Finished cleaning! Total trashed: " .. deletedCount .. " notices.")
    else
        print("|cff00ff00EbonMailCleaner:|r No pending sale notices found.")
    end
end

local function StartMassDelete()
    if deleteTimer then 
        print("|cffff0000EbonMailCleaner Error:|r Already running!")
        return 
    end
    
    deletedCount = 0
    -- Print initialization message so players know it's working
    print("|cffffd100EbonMailCleaner:|r Scanning inbox and cleaning pending sales... Please wait.")
    deleteTimer = C_Timer.NewTicker(0.3, DeleteNextMail)
end

-- ==========================================
-- CREATE THE UI BUTTON (Next to Bottom Tabs)
-- ==========================================
local cleanButton = CreateFrame("Button", "EbonMailCleanerButton", InboxFrame, "UIPanelButtonTemplate")
cleanButton:SetSize(95, 22)

cleanButton:SetPoint("LEFT", MailFrameTab2, "RIGHT", 10, 2) 
cleanButton:SetText("Clean Sales")

cleanButton:SetScript("OnClick", function(self)
    StartMassDelete()
end)

-- ==========================================
-- SLASH COMMAND
-- ==========================================
SLASH_EBONMAILCLEAN1 = "/emc"
SlashCmdList["EBONMAILCLEAN"] = function(msg)
    msg = string.lower(msg or ""):trim()

    if msg == "del" then
        if not InboxFrame:IsShown() then
            print("|cffff0000EbonMailCleaner Error:|r You must have your mailbox open to do this!")
            return
        end
        StartMassDelete()
    else
        print("|cff00ff00EbonMailCleaner Usage:|r Click the |cffffd100[Clean Sales]|r button on your mailbox, or type |cffffd100/emc del|r.")
    end
end
