--==============================================================================
-- SCORPION X HUB - ESEMPIO COMPLETO v2
--==============================================================================

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/hubscorpionx-wq/ScorpionX-UI/main/loader.lua"))()

--==============================================================================
-- FINESTRA
--==============================================================================
local Window = Library:CreateWindow({
    Title = "Scorpion X Hub",
    Subtitle = "v2.0",
    ToggleKey = Enum.KeyCode.LeftControl, -- tasto per aprire/chiudere
    Size = UDim2.fromOffset(640, 440),     -- si adatta da sola agli schermi piccoli
    Theme = "Scorpion",                    -- Scorpion, Midnight, Crimson, Amethyst, Ocean, Sunset, Light
    -- Icon = "96045739039093",            -- opzionale: asset id dell'icona
})

--------------------------------------------------------------------------------
-- TAB 1: PRINCIPALE
--------------------------------------------------------------------------------
local Main = Window:CreateTab("Principale", "🏠")

Main:Section("Toggle")

local toggleA = Main:Toggle({
    Title = "Example Toggle A",
    Description = "Un toggle con descrizione e flag (viene salvato nelle config)",
    Default = false,
    Flag = "ToggleA",
    Callback = function(state)
        Window:Notify("Toggle A", state and "Attivato." or "Disattivato.", 2, state and "Success" or "Warning")
    end,
})

-- Sintassi breve (come nella v1)
Main:Toggle("Example Toggle B", false, function(state)
    print("[EXAMPLE] Toggle B:", state)
end)

Main:Section("Azioni")

Main:Button({
    Title = "Mostra notifica",
    Description = "Clicca per provare le notifiche",
    Callback = function()
        Window:Notify({
            Title = "Ciao!",
            Content = "Questa è una notifica di tipo Info. Cliccala per chiuderla.",
            Duration = 4,
            Type = "Info",
        })
    end,
})

Main:Button("Attiva Toggle A da codice", function()
    toggleA:Set(not toggleA:Get())
end)

Main:Button({
    Title = "Apri un dialogo",
    Callback = function()
        Window:Dialog({
            Title = "Sei sicuro?",
            Content = "Questo è un esempio di finestra di conferma.",
            Buttons = {
                { Title = "Annulla" },
                { Title = "Conferma", Callback = function()
                    Window:Notify("Dialogo", "Hai confermato!", 3, "Success")
                end },
            },
        })
    end,
})

--------------------------------------------------------------------------------
-- TAB 2: LISTE E LOOP
--------------------------------------------------------------------------------
local Lists = Window:CreateTab("Liste", "📋")

Lists:Section("Loop")

local loopEnabled = false
Lists:Toggle("Example Loop Toggle", false, function(state)
    loopEnabled = state
    if state then
        task.spawn(function()
            while loopEnabled do
                print("[EXAMPLE LOOP] in esecuzione...")
                task.wait(0.5)
            end
        end)
    end
end)

Lists:Section("Dropdown")

-- Selezione singola
Lists:Dropdown({
    Title = "Modalità",
    Options = { "Facile", "Normale", "Difficile" },
    Default = "Normale",
    Flag = "Mode",
    Callback = function(option)
        print("[EXAMPLE] Modalità:", option)
    end,
})

-- Multi-selezione (con barra di ricerca automatica quando le opzioni sono tante)
local dataset = { "Alpha", "Beta", "Gamma", "Delta", "Epsilon", "Zeta", "Eta", "Theta" }
local multiDropdown = Lists:Dropdown({
    Title = "Elementi",
    Description = "Multi-selezione con ricerca",
    Options = dataset,
    Multi = true,
    Flag = "Items",
    Callback = function(list)
        local text = table.concat(list, ", ")
        Window:Notify("Dropdown", text ~= "" and ("Selezionati: " .. text) or "Nessuna selezione", 2)
    end,
})

Lists:Button("Aggiungi elemento alla lista", function()
    table.insert(dataset, "Nuovo_" .. math.random(100, 999))
    multiDropdown:Refresh(dataset)
    Window:Notify("Lista aggiornata", "Aggiunto un nuovo elemento.", 2, "Success")
end)

--------------------------------------------------------------------------------
-- TAB 3: INPUT
--------------------------------------------------------------------------------
local Inputs = Window:CreateTab("Input", "🎛")

Inputs:Section("Valori")

Inputs:Slider({
    Title = "Example Slider",
    Description = "Puoi anche scrivere il valore nel box",
    Min = 0,
    Max = 100,
    Default = 50,
    Step = 1,
    Suffix = "%",
    Flag = "Slider",
    Callback = function(value)
        print("[EXAMPLE] Slider:", value)
    end,
})

Inputs:Slider({
    Title = "Slider decimale",
    Min = 0,
    Max = 5,
    Default = 1.5,
    Step = 0.1,
    Callback = function(value)
        print("[EXAMPLE] Decimale:", value)
    end,
})

-- Sintassi breve (come nella v1): titolo, min, max, default, callback
Inputs:Slider("Slider semplice", 16, 150, 16, function(value)
    print("[EXAMPLE] Semplice:", value)
end)

Inputs:TextBox({
    Title = "Quantità",
    Placeholder = "Solo numeri...",
    Numeric = true,
    Flag = "Amount",
    Callback = function(text)
        print("[EXAMPLE] Quantità:", tonumber(text))
    end,
})

Inputs:Section("Colori e tasti")

Inputs:ColorPicker({
    Title = "Colore",
    Default = Color3.fromRGB(150, 255, 0),
    Flag = "Color",
    Callback = function(color)
        print("[EXAMPLE] Colore:", color)
    end,
})

Inputs:Keybind({
    Title = "Tasto azione",
    Description = "Premi il tasto assegnato per eseguire l'azione",
    Default = Enum.KeyCode.F,
    Flag = "ActionKey",
    Callback = function()
        Window:Notify("Keybind", "Hai premuto il tasto azione!", 2)
    end,
})

Inputs:Section("Info")

Inputs:Paragraph("Come funziona", "Trascina la barra in alto per spostare la finestra, l'angolo in basso a destra per ridimensionarla. Usa la ricerca a sinistra per trovare un elemento.")
Inputs:Label("Scorpion X Hub UI Engine v2")

--------------------------------------------------------------------------------
-- TAB 4: IMPOSTAZIONI (tema, scala, tasto menu, config)
--------------------------------------------------------------------------------
Window:CreateSettingsTab()

Window:Notify({
    Title = "Scorpion X Hub",
    Content = "Caricato! Premi " .. Window.ToggleKey.Name .. " per aprire/chiudere.",
    Type = "Success",
    Duration = 5,
})
