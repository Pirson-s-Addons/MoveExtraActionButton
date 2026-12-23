local ADDON_NAME, ns = ...

-- ==========================================
-- ITALIANO (itIT)
-- ==========================================
local locale = GetLocale()
if locale ~= "itIT" then return end
local L = ns.L

L["EXTRA_ACTION_BUTTON"] = "Pulsante azione extra"
L["ALT_POWER_BAR"] = "Barra energia alternativa"
L["HELP_HEADER"] = "Comandi disponibili:"
L["HELP_EAB"] = "Mostra/nascondi il riquadro per spostare il pulsante azione extra"
L["HELP_EAP"] = "Mostra/nascondi il riquadro per spostare la barra energia alternativa"
L["HELP_SCALE"] = "Cambia la sua dimensione (da 0.5 a 3)"
L["HELP_RESET"] = "Posizione e dimensione predefinite"
L["IN_COMBAT"] = "Impossibile cambiare in combattimento."
