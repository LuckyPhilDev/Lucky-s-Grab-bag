-- Lucky's Grab-bag: what the Omnium Folio and the delve companion both need to
-- know about a trait tree's choices.
LuckyGrabbag = LuckyGrabbag or {}
LuckyGrabbag.TraitUtils = {}

local TraitUtils = LuckyGrabbag.TraitUtils

--- A choice's name for chat: its spell link where it has one, else its own name.
function TraitUtils.EntryName(configID, entryID)
    local entryInfo = C_Traits.GetEntryInfo(configID, entryID)
    local defInfo = entryInfo and entryInfo.definitionID
        and C_Traits.GetDefinitionInfo(entryInfo.definitionID)
    if not defInfo then return nil end
    local spellID = defInfo.spellID or defInfo.overriddenSpellID
    return (spellID and C_Spell.GetSpellLink(spellID)) or defInfo.overrideName
end

--- Whether a node still offers a choice, which a patch can take away.
function TraitUtils.HasEntry(nodeInfo, entryID)
    for _, id in ipairs(nodeInfo.entryIDs) do
        if id == entryID then return true end
    end
    return false
end
