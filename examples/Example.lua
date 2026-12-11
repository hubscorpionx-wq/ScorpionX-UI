--==============================================================================
-- SCORPION X HUB - ESEMPIO COMPLETO (tutte le funzioni della libreria)
--==============================================================================

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/hubscorpionx-wq/ScorpionX-UI/main/loader.lua"))()

--==============================================================================
-- 1. FINESTRA
--==============================================================================
local Window = Library:CreateWindow({
    Title = "Scorpion X Hub",
    Subtitle = "v2.0",
    Icon = "96045739039093",              -- icona in topbar, intro, watermark e pulsante flottante
    IconTint = false,                      -- true = colora il logo con il tema (serve un logo BIANCO)
    ToggleKey = Enum.KeyCode.LeftControl, -- tasto apri/chiudi
    Size = UDim2.fromOffset(580, 370),     -- dimensione base (si adatta da sola allo schermo)
    Theme = "Scorpion",                    -- Scorpion, Darker, Midnight, Crimson, Amethyst, Ocean, Sunset, Light
    Intro = true,                          -- schermata di caricamento
    IntroText = "Caricamento in corso...",
    AutoScale = true,                      -- ridimensionamento automatico
    Resizable = true,                      -- angolo in basso a destra per ridimensionare
    FloatButton = true,                    -- pulsante flottante (comodo su mobile)
    ShowProfile = true,                    -- avatar e nome in basso a sinistra
    Watermark = true,                      -- barra con FPS, ping e ora
    AnimatedBorder = true,                 -- bordo luminoso animato con i colori del tema
    ConfigFolder = "ScorpionXHub",         -- cartella dove salvare le config
})

-- Tema personalizzato (comparirà anche nella scheda Impostazioni)
Library:AddTheme("Scorpion Gold", {
    Accent = Color3.fromRGB(255, 200, 40),
    Accent2 = Color3.fromRGB(255, 120, 0),
    AccentText = Color3.fromRGB(20, 14, 0),
})

--------------------------------------------------------------------------------
-- TAB 1: HOME (Paragraph, Label, Discord, Notifiche, Dialoghi)
--------------------------------------------------------------------------------
local Home = Window:CreateTab("Home", "🏠")

Home:Paragraph(
    "Benvenuto in Scorpion X Hub",
    "Trascina la barra in alto per spostare la finestra e l'angolo in basso a destra per ridimensionarla. Usa la barra di ricerca a sinistra per trovare qualsiasi opzione."
)

Home:Discord({
    Title = "Scorpion X Community",
    Description = "Unisciti al server per aggiornamenti e supporto",
    Invite = "discord.gg/tuoinvito",       -- <-- metti qui il tuo invito
    Icon = "96045739039093",
})

Home:Section("Notifiche")

Home:Button("Notifica Info", function()
    Window:Notify("Info", "Questa è una notifica informativa.", 3, "Info")
end)

Home:Button("Notifica Successo", function()
    Window:Notify({ Title = "Fatto!", Content = "Operazione completata.", Type = "Success", Duration = 3 })
end)

Home:Button("Notifica Avviso", function()
    Window:Notify({ Title = "Attenzione", Content = "Questo è un avviso.", Type = "Warning", Duration = 3 })
end)

Home:Button("Notifica Errore", function()
    Window:Notify({ Title = "Errore", Content = "Qualcosa è andato storto.", Type = "Error", Duration = 3 })
end)

Home:Section("Dialoghi")

Home:Button({
    Title = "Apri dialogo di conferma",
    Description = "Finestra con più pulsanti e callback",
    Callback = function()
        Window:Dialog({
            Title = "Sei sicuro?",
            Content = "Questo è un esempio di dialogo con tre pulsanti.",
            Buttons = {
                { Title = "Annulla" },
                { Title = "Forse", Callback = function()
                    Window:Notify("Dialogo", "Hai scelto: Forse", 2, "Warning")
                end },
                { Title = "Conferma", Primary = true, Callback = function()
                    Window:Notify("Dialogo", "Hai confermato!", 2, "Success")
                end },
            },
        })
    end,
})

Home:Separator()

local statusLabel = Home:Label("Stato: in attesa...")

--------------------------------------------------------------------------------
-- TAB 2: PRINCIPALE (Toggle, Button, Keybind, Set/Get da codice)
--------------------------------------------------------------------------------
local Main = Window:CreateTab("Principale", "⚡")

Main:Section("Toggle")

local autoToggle -- dichiarato prima così la callback può usarlo
autoToggle = Main:Toggle({
    Title = "Auto Farm (esempio)",
    Description = "Avvia un loop di esempio che stampa in console",
    Default = false,
    Flag = "AutoFarm",
    Callback = function(state)
        statusLabel:Set(state and "Stato: loop attivo" or "Stato: in attesa...")
        if state then
            task.spawn(function()
                while autoToggle:Get() do
                    print("[EXAMPLE] Loop in esecuzione...")
                    task.wait(1)
                end
            end)
        end
    end,
})

Main:Toggle({
    Title = "Toggle con descrizione",
    Description = "Viene salvato nelle config grazie al Flag",
    Default = true,
    Flag = "ToggleB",
    Callback = function(state)
        print("[EXAMPLE] Toggle B:", state)
    end,
})

-- Sintassi breve (compatibile con la v1)
Main:Toggle("Toggle semplice", false, function(state)
    print("[EXAMPLE] Toggle semplice:", state)
end)

Main:Section("Azioni")

Main:Button({
    Title = "Attiva/disattiva Auto Farm da codice",
    Description = "Usa autoToggle:Set() e autoToggle:Get()",
    Callback = function()
        autoToggle:Set(not autoToggle:Get())
    end,
})

Main:Button("Minimizza la finestra", function()
    Window:Minimize()
end)

Main:Section("Tasti")

Main:Keybind({
    Title = "Tasto azione",
    Description = "Premi il tasto per eseguire l'azione (Backspace = nessuno)",
    Default = Enum.KeyCode.F,
    Flag = "ActionKey",
    Callback = function(key)
        Window:Notify("Keybind", "Hai premuto " .. key.Name .. "!", 2)
    end,
    Changed = function(newKey)
        print("[EXAMPLE] Nuovo tasto:", newKey and newKey.Name or "nessuno")
    end,
})

Main:Keybind("Tasto rapido Auto Farm", Enum.KeyCode.G, function()
    autoToggle:Toggle()
end)

--------------------------------------------------------------------------------
-- TAB 3: VALORI (Slider, TextBox)
--------------------------------------------------------------------------------
local Values = Window:CreateTab("Valori", "🎚")

Values:Section("Slider")

Values:Slider({
    Title = "Velocità",
    Description = "Puoi anche scrivere il valore nel box a destra",
    Min = 16,
    Max = 200,
    Default = 16,
    Step = 1,
    Flag = "Speed",
    Callback = function(value)
        print("[EXAMPLE] Velocità:", value)
    end,
})

Values:Slider({
    Title = "Percentuale",
    Min = 0,
    Max = 100,
    Default = 50,
    Step = 5,
    Suffix = "%",
    Flag = "Percent",
    Callback = function(value)
        print("[EXAMPLE] Percentuale:", value)
    end,
})

Values:Slider({
    Title = "Valore decimale",
    Min = 0,
    Max = 5,
    Default = 1.5,
    Step = 0.1,
    Suffix = "s",
    Flag = "Delay",
    Callback = function(value)
        print("[EXAMPLE] Decimale:", value)
    end,
})

-- Sintassi breve: titolo, min, max, default, callback
Values:Slider("Slider semplice", 0, 10, 5, function(value)
    print("[EXAMPLE] Semplice:", value)
end)

Values:Section("Testo")

Values:TextBox({
    Title = "Nome giocatore",
    Description = "Premi Invio per confermare",
    Placeholder = "Scrivi un nome...",
    Flag = "PlayerName",
    Callback = function(text, enterPressed)
        if enterPressed and text ~= "" then
            Window:Notify("TextBox", "Hai scritto: " .. text, 2)
        end
    end,
})

Values:TextBox({
    Title = "Quantità",
    Placeholder = "Solo numeri",
    Numeric = true,
    Default = "1",
    Flag = "Amount",
    Callback = function(text)
        print("[EXAMPLE] Quantità:", tonumber(text))
    end,
})

--------------------------------------------------------------------------------
-- TAB 4: LISTE (Dropdown singolo, multiplo, Refresh, Set, Clear)
--------------------------------------------------------------------------------
local Lists = Window:CreateTab("Liste", "📋")

Lists:Section("Selezione singola")

local modeDropdown = Lists:Dropdown({
    Title = "Modalità",
    Description = "Una sola scelta",
    Options = { "Facile", "Normale", "Difficile", "Incubo" },
    Default = "Normale",
    Flag = "Mode",
    Callback = function(option)
        print("[EXAMPLE] Modalità:", option)
    end,
})

Lists:Button("Imposta modalità su Difficile", function()
    modeDropdown:Set("Difficile")
end)

Lists:Section("Selezione multipla")

local items = { "Spada", "Arco", "Scudo", "Pozione", "Elmo", "Stivali", "Anello", "Mantello" }

local itemsDropdown = Lists:Dropdown({
    Title = "Oggetti",
    Description = "Multi-selezione con ricerca (appare con 6+ opzioni)",
    Options = items,
    Multi = true,
    Default = { "Spada", "Scudo" },
    Flag = "Items",
    Callback = function(list)
        local text = table.concat(list, ", ")
        statusLabel:Set("Selezionati: " .. (text ~= "" and text or "nessuno"))
    end,
})

Lists:Button("Aggiungi oggetto casuale", function()
    table.insert(items, "Oggetto_" .. math.random(100, 999))
    itemsDropdown:Refresh(items)
    Window:Notify("Lista aggiornata", "Aggiunto un nuovo oggetto.", 2, "Success")
end)

Lists:Button("Svuota selezione", function()
    itemsDropdown:Clear()
end)

-- Sintassi breve: titolo, opzioni, callback, multi
Lists:Dropdown("Dropdown semplice", { "A", "B", "C" }, function(option)
    print("[EXAMPLE] Dropdown semplice:", option)
end)

--------------------------------------------------------------------------------
-- TAB 5: VISUALE (ColorPicker, cambio tema da codice)
--------------------------------------------------------------------------------
local Visual = Window:CreateTab("Visuale", "🎨")

Visual:Section("Colori")

Visual:ColorPicker({
    Title = "Colore ESP (esempio)",
    Description = "Clicca per aprire il selettore",
    Default = Color3.fromRGB(150, 255, 0),
    Flag = "EspColor",
    Callback = function(color)
        print("[EXAMPLE] Colore:", color)
    end,
})

local secondColor = Visual:ColorPicker("Colore secondario", Color3.fromRGB(255, 60, 80), function(color)
    print("[EXAMPLE] Colore secondario:", color)
end)

Visual:Button("Imposta colore secondario su blu", function()
    secondColor:Set(Color3.fromRGB(60, 120, 255))
end)

Visual:Section("Interfaccia")

Visual:Toggle({
    Title = "Mostra barra info",
    Description = "FPS, ping e ora in alto a sinistra",
    Default = true,
    Callback = function(state)
        Window:SetWatermark(state)
    end,
})

Visual:Section("Temi rapidi")

for _, themeName in ipairs({ "Scorpion", "Darker", "Midnight", "Crimson", "Ocean", "Scorpion Gold" }) do
    Visual:Button("Tema: " .. themeName, function()
        Library:SetTheme(themeName)
    end)
end

--------------------------------------------------------------------------------
-- TAB 6: IMPOSTAZIONI (tema, scala, ridimensionamento, tasto menu, config)
--------------------------------------------------------------------------------
local Settings = Window:CreateSettingsTab("Impostazioni")

Settings:Section("Interfaccia")

Settings:Button({
    Title = "Nascondi interfaccia",
    Description = "Riaprila con " .. Window.ToggleKey.Name .. " o con il pulsante flottante",
    Callback = function()
        Window:SetVisible(false)
    end,
})

Settings:Button({
    Title = "Chiudi interfaccia",
    Description = "Rimuove tutto e scollega gli eventi",
    Callback = function()
        Window:PromptClose()
    end,
})

--------------------------------------------------------------------------------
-- AVVIO
--------------------------------------------------------------------------------
Window:SelectTab("Home")

task.delay(2.2, function()
    Window:Notify({
        Title = "Scorpion X Hub",
        Content = "Caricato! Premi " .. Window.ToggleKey.Name .. " per aprire/chiudere.",
        Type = "Success",
        Duration = 5,
    })
end)
