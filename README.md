# ScorpionX-UI v3

Libreria UI per Roblox in stile dark/neon: responsive, animata, con temi, ricerca e salvataggio delle configurazioni. Funziona su PC e mobile.

## Struttura

```
loader.lua                 -> carica tutto (in parallelo)
src/
  init.lua                 -> Library
  Core/
    Theme.lua              -> temi e cambio tema in tempo reale
    Utils.lua              -> funzioni comuni (tween, drag, gradienti...)
  Components/
    Icon.lua               -> icona con bordo animato a tema
    Notifications.lua      -> notifiche
    Watermark.lua          -> barra FPS / ping / ora
  Elements/
    Base.lua               -> base comune degli elementi
    Button.lua  Toggle.lua  Slider.lua  TextBox.lua  Dropdown.lua
    Keybind.lua  ColorPicker.lua  Discord.lua
    Section.lua  Label.lua  Paragraph.lua  Separator.lua
  Window/
    Window.lua             -> finestra principale
    Tab.lua                -> schede
    Intro.lua  Dialog.lua  Config.lua  Settings.lua
examples/Example.lua       -> esempio con tutte le funzioni
```

Per aggiungere un nuovo elemento: crea `src/Elements/NomeElemento.lua` e aggiungi il nome alla lista in `loader.lua`. Sarà subito disponibile come `Tab:NomeElemento(...)`.

## Novità della v3

- Un file separato per ogni elemento e componente
- Tutti i colori cambiano con il tema, compresi slider e icona (prima alcuni restavano verdi)
- Icona, finestra e intro con **bordo luminoso animato** nei colori del tema
- Titolo con sfumatura, bordo degli elementi che si illumina al passaggio del mouse
- **Watermark** con FPS, ping e ora
- Intro nuova: il titolo si scrive da solo e la barra mostra la percentuale
- `IconTint = true` colora il logo con il tema (serve un logo bianco)

## Novità della v2

- **Ridimensionamento automatico**: la finestra si adatta da sola allo schermo, anche su telefono, e puoi ingrandirla o rimpicciolirla dall'angolo in basso a destra
- **Intro animata** con logo e barra di caricamento, sfondo sfumato, layout compatto
- **8 temi** (Scorpion, Darker, Midnight, Crimson, Amethyst, Ocean, Sunset, Light) che si cambiano in tempo reale, più la possibilità di aggiungerne di tuoi
- **Animazioni** su apertura e chiusura, tab, toggle, slider, dropdown e notifiche
- **Ricerca** degli elementi dalla barra laterale
- **Nuovi elementi**: Discord invite, ColorPicker, descrizioni sotto gli elementi, Dropdown con ricerca e multi-selezione, Slider con decimali, suffisso e valore modificabile
- **Dialoghi di conferma** e notifiche colorate (Info, Success, Warning, Error)
- **Config**: salva e carica tutti i valori con i `Flag`, se l'executor lo supporta
- **Scheda impostazioni già pronta**: tema, scala, tasto menu, config
- Pulsanti minimizza e chiudi, profilo del giocatore, pulsante flottante trascinabile
- Tutti gli eventi vengono scollegati quando chiudi l'interfaccia o riesegui lo script
- **Compatibile con la v1**: gli script scritti con la sintassi vecchia continuano a funzionare

## Caricamento

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/hubscorpionx-wq/ScorpionX-UI/main/loader.lua"))()
```

## Finestra

```lua
local Window = Library:CreateWindow({
    Title = "Scorpion X Hub",
    Subtitle = "v2.0",                     -- opzionale
    ToggleKey = Enum.KeyCode.LeftControl,  -- tasto apri/chiudi
    Size = UDim2.fromOffset(640, 440),     -- dimensione base (minimo 480x320)
    Theme = "Scorpion",                    -- tema iniziale
    Icon = "96045739039093",               -- asset id (default: icona Scorpion X, false per toglierla)
    IconTint = false,                      -- true = logo colorato col tema (serve un logo bianco)
    Watermark = true,                      -- barra FPS / ping / ora
    AnimatedBorder = true,                 -- bordo luminoso animato
    Intro = true,                          -- schermata di caricamento
    IntroText = "Caricamento...",
    AutoScale = true,                      -- adatta allo schermo (default true)
    FloatButton = true,                    -- pulsante flottante (default true)
    Resizable = true,                      -- angolo per ridimensionare (default true)
    ShowProfile = true,                    -- avatar e nome in basso a sinistra
    ConfigFolder = "ScorpioX",             -- cartella delle config
})

Window:Notify("Titolo", "Messaggio", 3, "Success")
Window:Dialog({ Title = "Sicuro?", Content = "...", Buttons = { { Title = "No" }, { Title = "Sì", Callback = fn } } })
Window:SetToggleKey(Enum.KeyCode.RightShift)
Window:SetVisible(false) / Window:Toggle() / Window:Minimize()
Window:SetScale(1.2)
Window:CreateSettingsTab()
Window:SaveConfig("nome") / Window:LoadConfig("nome")
Window:Destroy()
```

## Tab ed elementi

Ogni elemento accetta la sintassi breve della v1 **oppure** una tabella con tutte le opzioni.

```lua
local Tab = Window:CreateTab("Main", "🏠")   -- icona: emoji o asset id

Tab:Section("Sezione")
Tab:Label("Testo semplice")
Tab:Paragraph("Titolo", "Testo lungo che va a capo da solo")
Tab:Separator()

Tab:Button({ Title = "Bottone", Description = "...", Callback = function() end })

local toggle = Tab:Toggle({ Title = "Toggle", Default = false, Flag = "MyToggle", Callback = function(state) end })
toggle:Set(true); print(toggle:Get())

Tab:Slider({ Title = "Slider", Min = 0, Max = 100, Default = 50, Step = 1, Suffix = "%", Callback = function(v) end })

Tab:TextBox({ Title = "Testo", Placeholder = "Scrivi...", Numeric = false, Callback = function(text, enter) end })

-- Selezione singola -> stringa | Multi = true -> tabella
local dd = Tab:Dropdown({ Title = "Dropdown", Options = { "A", "B" }, Default = "A", Multi = false, Callback = function(v) end })
dd:Refresh({ "A", "B", "C" }); dd:Set("B"); dd:Get(); dd:Clear()

Tab:Keybind({ Title = "Tasto", Default = Enum.KeyCode.E, Callback = function(key) end, Changed = function(newKey) end })

Tab:ColorPicker({ Title = "Colore", Default = Color3.fromRGB(255, 0, 0), Callback = function(color) end })

Tab:Discord({ Title = "Il mio server", Description = "Unisciti!", Invite = "discord.gg/xxxx", Icon = "96045739039093" })
```

Gli elementi con `Flag` vengono salvati e caricati con il sistema di config.

## Temi

```lua
Library:SetTheme("Midnight")
print(Library:GetThemes())

Library:AddTheme("MioTema", {
    Accent = Color3.fromRGB(255, 0, 120),
    Accent2 = Color3.fromRGB(120, 0, 255),
})
```

Colori disponibili: `Background`, `Secondary`, `Element`, `ElementHover`, `Field`, `Stroke`, `Accent`, `Accent2`, `AccentText`, `Text`, `TextDark`, `Placeholder`, `Success`, `Warning`, `Error`, `Info`.

Un esempio completo si trova in [`examples/Example.lua`](examples/Example.lua).
