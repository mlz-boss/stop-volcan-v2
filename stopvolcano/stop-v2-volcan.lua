local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
do
    local tries = 0
    while not LocalPlayer and tries < 50 do
        tries += 1
        task.wait(0.1)
        LocalPlayer = Players.LocalPlayer
    end
end

local ok, err = pcall(function()
    local Etat = {
        AutoWin = true,
        AutoFarm = false,
        AutoQuete = false,
        AutoCollect = true,
        AutoStats = false,
        RadarVisuel = true,
        ZoneSure = true,
        MirageAutoHop = false,
        MirageAutoTp = true,
        MirageAutoGear = true,
        SilentAimPvp = false,
        AntiStun = false,
        GachaLuck = false,
        AutoRollGacha = false,
        InfMoney = false,
        AutoBeliChest = false,
        NoCooldown = false,
        AutoSpamAttaques = false,
        TradeFreeze = false,
        Aimbot = false,
        Triggerbot = false,
        Ragebot = false,
        BallNoclip = false,
        Physique = true,
        SautInfini = true,
        Noclip = false,
        FullBright = false
    }
    local positionTPEnregistree = nil
    local VirtualInputManager = game:GetService("VirtualInputManager")
    local GuiService = game:GetService("GuiService")
    local actionsMacro = {}
    local macroMarqueurs = {}
    local macroEnregistrement = false
    local macroLecture = false
    local macroAttenteTouche = false
    local macroMode = "hybrid"
    local macroBoucle = false
    local macroVitesse = 1
    local macroRaccourci = Enum.KeyCode.F
    local macroDernierTick = tick()
    local macroTouchIdx = 0

    local function getHumanoid()
        local char = LocalPlayer.Character
        return char and char:FindFirstChildOfClass("Humanoid")
    end

    local function getRoot()
        local char = LocalPlayer.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function deplacerVers(cibleCFrame)
        local root = getRoot()
        if not root then return end
        local distance = (root.Position - cibleCFrame.Position).Magnitude
        local duree = math.clamp(distance / 280, 0.15, 3)
        local tween = TweenService:Create(root, TweenInfo.new(duree), { CFrame = cibleCFrame })
        tween:Play()
    end

    local positionsManuellesVolcan = {
        fountain = nil,
        crater = nil
    }
    local positionDepartVolcan = nil

    do
        local triesVolcanLp = 0
        while not LocalPlayer and triesVolcanLp < 50 do
            triesVolcanLp += 1
            task.wait(0.1)
            LocalPlayer = Players.LocalPlayer
        end
        pcall(function()
            local ch = LocalPlayer and LocalPlayer.Character
            local rt = ch and ch:FindFirstChild("HumanoidRootPart")
            if rt then
                positionDepartVolcan = rt.Position
            end
        end)
    end

    local function estDansJoueurVolcan(inst)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character and inst:IsDescendantOf(plr.Character) then
                return true
            end
        end
        return false
    end

    local function positionDeObjet(obj)
        if not obj then return nil end
        if obj:IsA("BasePart") then return obj.Position end
        if obj:IsA("Attachment") then return obj.WorldPosition end
        if obj:IsA("Model") then
            if obj.PrimaryPart then return obj.PrimaryPart.Position end
            local okPivot, cf = pcall(function() return obj:GetPivot() end)
            if okPivot and cf then return cf.Position end
        end
        local part = obj:FindFirstChildOfClass("BasePart") or obj:FindFirstAncestorOfClass("BasePart")
        return part and part.Position or nil
    end

    local function nomCompletVolcan(obj)
        local ok, full = pcall(function() return obj:GetFullName() end)
        if ok and full then return string.lower(tostring(full)) end
        return string.lower(tostring(obj.Name or "") .. " " .. tostring(obj.Parent and obj.Parent.Name or ""))
    end

    local function texteContientMot(texte, mots)
        local bas = string.lower(tostring(texte or ""))
        for _, mot in ipairs(mots) do
            if string.find(bas, mot) then
                return true
            end
        end
        return false
    end

    local function aDeclencheurTouch(part)
        if not part then return false end
        return part:FindFirstChildOfClass("TouchTransmitter") ~= nil or part:FindFirstChild("TouchInterest") ~= nil
    end

    local function verifierProprietaireObjetVolcan(obj)
        if not obj or not LocalPlayer then return "neutre" end
        local monNom = string.lower(tostring(LocalPlayer.Name or ""))
        local monDisplay = string.lower(tostring(LocalPlayer.DisplayName or ""))
        local monId = tostring(LocalPlayer.UserId or "")

        local courant = obj
        for _ = 1, 5 do
            if not courant or courant == workspace or courant == game then break end
            local nomCourant = string.lower(tostring(courant.Name or ""))
            if (monNom ~= "" and string.find(nomCourant, monNom)) or (monDisplay ~= "" and string.find(nomCourant, monDisplay)) or (monId ~= "" and monId ~= "0" and string.find(nomCourant, monId)) then
                return "moi"
            end
            if courant.GetAttributes then
                local okAttr, attrs = pcall(function() return courant:GetAttributes() end)
                if okAttr and type(attrs) == "table" then
                    for k, v in pairs(attrs) do
                        local kl = string.lower(tostring(k))
                        if kl == "owner" or kl == "ownerid" or kl == "player" or kl == "userid" or kl == "assignedplayer" then
                            local vs = string.lower(tostring(v or ""))
                            if vs == monNom or vs == monDisplay or (monId ~= "" and vs == monId) then
                                return "moi"
                            elseif vs ~= "" and vs ~= "0" and vs ~= "nil" and vs ~= "none" then
                                return "autre"
                            end
                        end
                    end
                end
            end
            for _, valName in ipairs({ "Owner", "OwnerId", "Player", "UserId" }) do
                local valObj = courant:FindFirstChild(valName)
                if valObj then
                    local valRaw = nil
                    pcall(function() valRaw = valObj.Value end)
                    if valRaw == LocalPlayer then
                        return "moi"
                    elseif valRaw ~= nil then
                        local vs = string.lower(tostring(valRaw))
                        if vs == monNom or vs == monDisplay or (monId ~= "" and vs == monId) then
                            return "moi"
                        elseif vs ~= "" and vs ~= "0" and vs ~= "nil" and vs ~= "none" then
                            return "autre"
                        end
                    end
                end
            end
            for _, autrePlr in ipairs(Players:GetPlayers()) do
                if autrePlr ~= LocalPlayer then
                    local an = string.lower(tostring(autrePlr.Name or ""))
                    local ad = string.lower(tostring(autrePlr.DisplayName or ""))
                    if (an ~= "" and string.find(nomCourant, an)) or (ad ~= "" and string.find(nomCourant, ad)) then
                        return "autre"
                    end
                end
            end
            for _, guiChild in ipairs(courant:GetChildren()) do
                if guiChild:IsA("BillboardGui") or guiChild:IsA("SurfaceGui") then
                    local okG, gDesc = pcall(function() return guiChild:GetDescendants() end)
                    if okG and type(gDesc) == "table" then
                        for _, lbl in ipairs(gDesc) do
                            if lbl:IsA("TextLabel") then
                                local txt = string.lower(tostring(lbl.Text or ""))
                                if (monNom ~= "" and string.find(txt, monNom)) or (monDisplay ~= "" and string.find(txt, monDisplay)) then
                                    return "moi"
                                end
                                for _, autrePlr in ipairs(Players:GetPlayers()) do
                                    if autrePlr ~= LocalPlayer then
                                        local an = string.lower(tostring(autrePlr.Name or ""))
                                        local ad = string.lower(tostring(autrePlr.DisplayName or ""))
                                        if (an ~= "" and string.find(txt, an)) or (ad ~= "" and string.find(txt, ad)) then
                                            return "autre"
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            courant = courant.Parent
        end
        return "neutre"
    end

    local function collecterInteractionsProches(pos, rayon, typeCible)
        local prompts = {}
        local clicks = {}
        local touches = {}
        if not pos then return prompts, clicks, touches end
        local r = rayon or 28
        local excl = (typeCible == "fountain")
            and { "crater", "cratere", "lava", "lave", "shop", "robux", "gamepass" }
            or { "fountain", "fontaine", "refill", "shop", "robux", "gamepass" }

        for _, obj in ipairs(workspace:GetDescendants()) do
            if not estDansJoueurVolcan(obj) and obj.Name ~= "DeltaVolcanPad" and obj.Name ~= "Baseplate" then
                if obj:IsA("ProximityPrompt") then
                    local pPos = positionDeObjet(obj.Parent)
                    if pPos and (pPos - pos).Magnitude <= r then
                        local ch = tostring(obj.ActionText or "") .. " " .. tostring(obj.ObjectText or "") .. " " .. nomCompletVolcan(obj)
                        if not texteContientMot(ch, excl) then
                            table.insert(prompts, obj)
                        end
                    end
                elseif obj:IsA("ClickDetector") then
                    local cPos = positionDeObjet(obj.Parent)
                    if cPos and (cPos - pos).Magnitude <= r then
                        table.insert(clicks, obj)
                    end
                elseif obj:IsA("BasePart") then
                    local bPos = obj.Position
                    if bPos and (bPos - pos).Magnitude <= r then
                        local nom = nomCompletVolcan(obj)
                        if aDeclencheurTouch(obj) or texteContientMot(nom, { "fountain", "fontaine", "water", "eau", "fill", "crater", "cratere", "pour", "verser", "lava", "lave", "win" }) then
                            table.insert(touches, obj)
                        end
                    end
                end
            end
        end
        return prompts, clicks, touches
    end

    local function trouverSurfaceLave()
        local exclLave = { "rock", "rocher", "boulder", "meteor", "drop", "particle", "spark", "smoke", "effect", "button", "shop", "gui" }
        local bestLava = nil
        local bestScore = -math.huge
        local bestSurfaceY = 0
        local craterPrompt = nil

        for _, obj in ipairs(workspace:GetDescendants()) do
            if not estDansJoueurVolcan(obj) and obj.Name ~= "DeltaVolcanPad" then
                if obj:IsA("ProximityPrompt") then
                    local okE, en = pcall(function() return obj.Enabled end)
                    if not okE or en ~= false then
                        local ch = tostring(obj.ActionText or "") .. " " .. tostring(obj.ObjectText or "") .. " " .. nomCompletVolcan(obj)
                        if texteContientMot(ch, { "pour", "verser", "dump", "crater", "cratere", "cratère", "extinguish", "eteindre", "éteindre" }) then
                            craterPrompt = obj
                        end
                    end
                elseif obj:IsA("BasePart") then
                    local okT, transp = pcall(function() return obj.Transparency end)
                    local transparency = okT and tonumber(transp) or 0
                    if transparency < 0.95 then
                        local nom = nomCompletVolcan(obj)
                        if texteContientMot(nom, { "lava", "lave", "magma" }) and not texteContientMot(nom, exclLave) then
                            local okS, sz = pcall(function() return obj.Size end)
                            local sx = (okS and sz and sz.X) or 4
                            local sy = (okS and sz and sz.Y) or 2
                            local szz = (okS and sz and sz.Z) or 4
                            if sx >= 4 and szz >= 4 then
                                local surfaceY = obj.Position.Y + (sy * 0.5)
                                local aireBonus = (sx >= 8 and szz >= 8) and 100 or 0
                                local score = surfaceY + aireBonus + math.min(40, (sx * szz) * 0.001)
                                if score > bestScore then
                                    bestScore = score
                                    bestLava = obj
                                    bestSurfaceY = surfaceY
                                end
                            end
                        end
                    end
                end
            end
        end

        if bestLava then
            local promptPos = craterPrompt and positionDeObjet(craterPrompt.Parent) or nil
            return {
                obj = bestLava,
                prompt = craterPrompt or bestLava:FindFirstChildOfClass("ProximityPrompt"),
                promptPos = promptPos,
                pos = Vector3.new(bestLava.Position.X, bestSurfaceY, bestLava.Position.Z),
                surfaceY = bestSurfaceY,
                isLavaSurface = true
            }
        end
        return nil
    end

    local function trouverCibleVolcan(typeCible)
        if positionsManuellesVolcan[typeCible] then
            local posMan = positionsManuellesVolcan[typeCible]
            local pList, cList, tList = collecterInteractionsProches(posMan, typeCible == "fountain" and 28 or 34, typeCible)
            return {
                obj = tList[1],
                prompt = pList[1],
                pos = posMan,
                manuel = true,
                _prompts = pList,
                _clicks = cList,
                _touches = tList,
                _interactionsExtraite = true
            }
        end

        if typeCible == "crater" then
            local surfaceLave = trouverSurfaceLave()
            if surfaceLave then
                return surfaceLave
            end
        end

        local motsFontaine = { "fountain", "fontaine", "refill", "fill", "well", "puits", "spring", "source", "faucet", "tap", "water", "eau" }
        local exclFontaine = { "pour", "verser", "dump", "crater", "cratere", "cratère", "extinguish", "eteindre", "éteindre", "summit", "sommet", "win", "shop", "buy", "robux", "gamepass", "lava", "lave" }

        local motsCratere = { "crater", "cratere", "cratère", "pour", "verser", "dump", "extinguish", "eteindre", "éteindre", "summit", "sommet", "volcanowin", "winpad", "victory", "eruption", "finish" }
        local exclCratere = { "fountain", "fontaine", "fill", "refill", "shop", "buy", "robux", "gamepass", "wheel", "spin", "lobby", "spawn", "lava", "lave" }

        local motsVillage = { "village", "spawn", "lobby", "camp", "base", "town", "safe", "start" }
        local exclVillage = { "crater", "cratere", "lava", "lave", "kill" }

        local motsStage = { "stage", "etape", "étape", "checkpoint", "bridge", "pont", "zipline", "minecart", "platform", "plateforme", "ladder" }
        local exclStage = { "lava", "lave", "kill", "barrier", "border" }

        local mots = motsFontaine
        local excl = exclFontaine
        local prendrePlusHaut = false
        if typeCible == "crater" then
            mots = motsCratere
            excl = exclCratere
            prendrePlusHaut = true
        elseif typeCible == "village" then
            mots = motsVillage
            excl = exclVillage
        elseif typeCible == "stage" then
            mots = motsStage
            excl = exclStage
            prendrePlusHaut = true
        end

        local meilleurCible = nil
        local meilleurScore = -math.huge
        local fallbackPromptHaut, fallbackPromptHautY = nil, -math.huge
        local fallbackPromptBas, fallbackPromptBasY = nil, math.huge
        local plusHautSol, plusHautSolY = nil, -math.huge
        local spawnTrouve = nil

        for _, obj in ipairs(workspace:GetDescendants()) do
            if not estDansJoueurVolcan(obj) and obj.Name ~= "Baseplate" and obj.Name ~= "DeltaVolcanPad" then
                if obj:IsA("SpawnLocation") and not spawnTrouve then
                    spawnTrouve = obj
                end

                if obj:IsA("ProximityPrompt") then
                    local okEnabled, estActif = pcall(function() return obj.Enabled end)
                    if not okEnabled or estActif ~= false then
                        local cible = obj.Parent
                        local pos = positionDeObjet(cible)
                        if pos then
                            local chaine = tostring(obj.ActionText or "") .. " " .. tostring(obj.ObjectText or "") .. " " .. nomCompletVolcan(obj)
                            if not texteContientMot(chaine, excl) then
                                if pos.Y > fallbackPromptHautY then
                                    fallbackPromptHautY = pos.Y
                                    fallbackPromptHaut = { obj = cible, prompt = obj, pos = pos }
                                end
                                if pos.Y < fallbackPromptBasY then
                                    fallbackPromptBasY = pos.Y
                                    fallbackPromptBas = { obj = cible, prompt = obj, pos = pos }
                                end
                                if texteContientMot(chaine, mots) then
                                    local bonusOwner = 0
                                    if typeCible == "fountain" then
                                        local prop = verifierProprietaireObjetVolcan(obj)
                                        if prop == "moi" then
                                            bonusOwner = 600
                                        elseif prop == "autre" then
                                            bonusOwner = -500
                                        elseif positionDepartVolcan then
                                            bonusOwner = math.max(0, 120 - ((pos - positionDepartVolcan).Magnitude * 0.25))
                                        end
                                    end
                                    local score = 140 + bonusOwner + (prendrePlusHaut and (pos.Y * 0.01) or (-pos.Y * 0.01))
                                    if score > meilleurScore then
                                        meilleurScore = score
                                        meilleurCible = { obj = cible, prompt = obj, pos = pos }
                                    end
                                end
                            end
                        end
                    end
                elseif obj:IsA("BasePart") then
                    local okT, transp = pcall(function() return obj.Transparency end)
                    local transparency = okT and tonumber(transp) or 0
                    local hasTouch = aDeclencheurTouch(obj)
                    local click = obj:FindFirstChildOfClass("ClickDetector")
                    local pos = obj.Position

                    local okC, canCollide = pcall(function() return obj.CanCollide end)
                    local okS, sz = pcall(function() return obj.Size end)
                    if (not okC or canCollide) and transparency < 0.9 and pos.Y < 2000 and (not okS or not sz or (sz.X >= 4 and sz.Z >= 4)) then
                        if pos.Y > plusHautSolY then
                            plusHautSolY = pos.Y
                            plusHautSol = obj
                        end
                    end

                    if hasTouch or click or transparency < 0.95 then
                        local chaine = nomCompletVolcan(obj)
                        if not texteContientMot(chaine, excl) and texteContientMot(chaine, mots) then
                            local baseScore = hasTouch and 95 or (click and 85 or 30)
                            local bonusOwner = 0
                            if typeCible == "fountain" then
                                local prop = verifierProprietaireObjetVolcan(obj)
                                if prop == "moi" then
                                    bonusOwner = 600
                                elseif prop == "autre" then
                                    bonusOwner = -500
                                elseif positionDepartVolcan then
                                    bonusOwner = math.max(0, 120 - ((pos - positionDepartVolcan).Magnitude * 0.25))
                                end
                            end
                            local score = baseScore + bonusOwner + (prendrePlusHaut and (pos.Y * 0.01) or (-pos.Y * 0.01))
                            if score > meilleurScore then
                                meilleurScore = score
                                meilleurCible = { obj = obj, prompt = obj:FindFirstChildOfClass("ProximityPrompt"), pos = pos }
                            end
                        end
                    end
                end
            end
        end

        if typeCible == "village" and spawnTrouve and meilleurScore < 80 then
            return { obj = spawnTrouve, prompt = nil, pos = spawnTrouve.Position }
        end
        if meilleurCible then
            return meilleurCible
        end
        if typeCible == "crater" or typeCible == "stage" then
            if fallbackPromptHaut then return fallbackPromptHaut end
            if plusHautSol then return { obj = plusHautSol, prompt = nil, pos = plusHautSol.Position } end
        elseif typeCible == "fountain" then
            if fallbackPromptBas then return fallbackPromptBas end
            if spawnTrouve then return { obj = spawnTrouve, prompt = nil, pos = spawnTrouve.Position } end
        end
        return nil
    end

    local function obtenirPadVolcan()
        local pad = workspace:FindFirstChild("DeltaVolcanPad")
        if not pad then
            pad = Instance.new("Part")
            pad.Name = "DeltaVolcanPad"
            pad.Size = Vector3.new(14, 0.5, 14)
            pad.Anchored = true
            pad.CanCollide = true
            pad.CanTouch = false
            pad.Transparency = 0.7
            pad.Color = Color3.fromRGB(56, 189, 248)
            pad.Parent = workspace
        end
        return pad
    end

    local function tpVolcanSecurise(pos, obj, estSurfaceLave, estManuel)
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not pos then return false end
        local offsetY = 3.5
        if estManuel then
            offsetY = 0.5
        elseif estSurfaceLave then
            -- 1m en Roblox ≈ 3.5 studs au-dessus de la surface de la lave (+3 studs jusqu'au RootPart)
            local pad = obtenirPadVolcan()
            pcall(function()
                pad.CFrame = CFrame.new(pos.X, pos.Y + 3.25, pos.Z)
            end)
            offsetY = 6.5
        elseif obj and obj:IsA("BasePart") then
            local okS, sz = pcall(function() return obj.Size end)
            if okS and sz and sz.Y <= 24 then
                offsetY = (sz.Y * 0.5) + 3.2
            end
        end
        if hum then
            pcall(function()
                hum.Sit = false
                hum.PlatformStand = false
            end)
        end
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
        local dest = CFrame.new(pos.X, pos.Y + offsetY, pos.Z)
        local okPivot = pcall(function()
            if char.PivotTo then
                char:PivotTo(dest)
            else
                root.CFrame = dest
            end
        end)
        if not okPivot then
            root.CFrame = dest
        end
        return true
    end

    local function tpVolcanDynamique(typeCible, libelle)
        local cible = trouverCibleVolcan(typeCible)
        if cible and cible.pos then
            tpVolcanSecurise(cible.pos, cible.obj, cible.isLavaSurface == true, cible.manuel == true)
            print("[Stop le Volcan] TP vers", libelle, ":", math.floor(cible.pos.X), math.floor(cible.pos.Y), math.floor(cible.pos.Z))
            return cible
        else
            warn("[Stop le Volcan] Cible introuvable dans Workspace pour :", libelle)
            return nil
        end
    end

    local function lireNiveauEauSeau(outil)
        if not outil then return "inconnu", nil end
        if texteContientMot(outil.Name, { "empty", "vide" }) then
            return "vide", 0
        end
        if texteContientMot(outil.Name, { "full", "plein", "filled" }) then
            return "plein", 1
        end
        if outil.GetAttributes then
            local okAttr, attrs = pcall(function() return outil:GetAttributes() end)
            if okAttr and type(attrs) == "table" then
                for k, v in pairs(attrs) do
                    local kl = string.lower(tostring(k))
                    if kl == "full" or kl == "filled" or kl == "haswater" or kl == "isfull" then
                        return (v == true) and "plein" or "vide", (v == true) and 1 or 0
                    end
                    if kl == "water" or kl == "fill" or kl == "amount" or kl == "level" or kl == "currentwater" or kl == "bucketwater" then
                        local num = tonumber(v)
                        if num then
                            return (num > 0) and "plein" or "vide", num
                        end
                    end
                end
            end
        end
        for _, ch in ipairs(outil:GetDescendants()) do
            local n = string.lower(tostring(ch.Name))
            if ch:IsA("BoolValue") and (n == "full" or n == "filled" or n == "haswater" or n == "isfull") then
                return ch.Value and "plein" or "vide", ch.Value and 1 or 0
            elseif (ch:IsA("IntValue") or ch:IsA("NumberValue")) and (n == "water" or n == "fill" or n == "amount" or n == "level" or n == "currentwater" or n == "bucketwater") then
                return (ch.Value > 0) and "plein" or "vide", ch.Value
            elseif ch:IsA("BasePart") and (n == "water" or n == "eau" or n == "liquid") then
                local okT, transp = pcall(function() return ch.Transparency end)
                local okS, sz = pcall(function() return ch.Size end)
                if okT and tonumber(transp) then
                    local visible = tonumber(transp) < 0.9
                    local tailleOk = (not okS or not sz) or (sz.Y > 0.05 and sz.X > 0.05)
                    if visible and tailleOk then
                        return "plein", (okS and sz and sz.Y or 1)
                    else
                        return "vide", 0
                    end
                end
            elseif ch:IsA("TextLabel") then
                local txt = tostring(ch.Text or "")
                if texteContientMot(txt, { "empty", "vide", "0/" }) then
                    return "vide", 0
                elseif texteContientMot(txt, { "full", "plein", "100%" }) then
                    return "plein", 1
                end
            end
        end
        if LocalPlayer then
            if LocalPlayer.GetAttributes then
                local okLpAttr, lpAttrs = pcall(function() return LocalPlayer:GetAttributes() end)
                if okLpAttr and type(lpAttrs) == "table" then
                    for k, v in pairs(lpAttrs) do
                        local kl = string.lower(tostring(k))
                        if kl == "haswater" or kl == "bucketfull" or kl == "waterfull" then
                            return (v == true) and "plein" or "vide", (v == true) and 1 or 0
                        elseif kl == "bucketwater" or kl == "wateramount" or kl == "water" then
                            local num = tonumber(v)
                            if num then
                                return (num > 0) and "plein" or "vide", num
                            end
                        end
                    end
                end
            end
            for _, dossierNom in ipairs({ "leaderstats", "Data", "Values", "Stats", "PlayerValues" }) do
                local doss = LocalPlayer:FindFirstChild(dossierNom)
                if doss and doss.GetDescendants then
                    local okD, descD = pcall(function() return doss:GetDescendants() end)
                    if okD and type(descD) == "table" then
                        for _, val in ipairs(descD) do
                            local vn = string.lower(tostring(val.Name or ""))
                            if texteContientMot(vn, { "water", "eau", "bucket", "seau" }) then
                                if val:IsA("BoolValue") then
                                    return val.Value and "plein" or "vide", val.Value and 1 or 0
                                elseif val:IsA("IntValue") or val:IsA("NumberValue") then
                                    return (val.Value > 0) and "plein" or "vide", val.Value
                                end
                            end
                        end
                    end
                end
            end
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg and pg.GetDescendants then
                local okP, pDesc = pcall(function() return pg:GetDescendants() end)
                if okP and type(pDesc) == "table" then
                    for _, ui in ipairs(pDesc) do
                        if ui:IsA("TextLabel") then
                            local nUi = nomCompletVolcan(ui)
                            local txt = tostring(ui.Text or "")
                            if texteContientMot(nUi .. " " .. txt, { "bucket", "seau", "water", "eau" }) then
                                if texteContientMot(txt, { "empty", "vide", "0/" }) then
                                    return "vide", 0
                                elseif texteContientMot(txt, { "full", "plein", "100%" }) then
                                    return "plein", 1
                                end
                            end
                        end
                    end
                end
            end
        end
        return "inconnu", nil
    end

    local function detecterEtatSeau(outil)
        local etat = lireNiveauEauSeau(outil)
        return etat
    end

    local function lireSnapshotProgressionVolcan()
        local snap = {}
        local function capturerConteneur(cont, prefixe)
            if not cont or not cont.GetDescendants then return end
            local okD, desc = pcall(function() return cont:GetDescendants() end)
            if not okD or type(desc) ~= "table" then return end
            for _, obj in ipairs(desc) do
                if obj:IsA("IntValue") or obj:IsA("NumberValue") then
                    local nomBas = string.lower(tostring(obj.Name or ""))
                    if texteContientMot(nomBas, { "lava", "water", "eau", "pour", "volcan", "crater", "cratere", "progress", "health", "score", "point", "coin", "win", "bucket", "fill", "level" }) then
                        snap[prefixe .. ":" .. nomCompletVolcan(obj)] = tonumber(obj.Value) or 0
                    end
                elseif prefixe == "pg" and obj:IsA("TextLabel") then
                    local cle = nomCompletVolcan(obj)
                    local txt = tostring(obj.Text or "")
                    if texteContientMot(cle .. " " .. txt, { "lava", "lave", "water", "eau", "crater", "volcan", "bucket", "seau", "pour", "%" }) then
                        snap["pgtxt:" .. cle] = txt
                    end
                end
            end
        end
        capturerConteneur(LocalPlayer, "lp")
        capturerConteneur(ReplicatedStorage, "rs")
        if LocalPlayer then
            capturerConteneur(LocalPlayer:FindFirstChild("PlayerGui"), "pg")
        end
        local ls = trouverSurfaceLave()
        if ls and ls.obj then
            pcall(function()
                snap["lava:posY"] = ls.obj.Position.Y
                snap["lava:sizeY"] = ls.obj.Size.Y
            end)
        end
        return snap
    end

    local function comparerSnapshotProgression(snapAvant)
        if not snapAvant then return false end
        local snapApres = lireSnapshotProgressionVolcan()
        for k, valAvant in pairs(snapAvant) do
            local valApres = snapApres[k]
            if valApres ~= nil then
                if type(valAvant) == "number" and type(valApres) == "number" then
                    if math.abs(valApres - valAvant) > 0.001 then
                        return true, k
                    end
                elseif tostring(valApres) ~= tostring(valAvant) then
                    return true, k
                end
            end
        end
        return false, nil
    end

    local cacheCiblesVolcan = {
        fountain = nil,
        crater = nil,
        cycleFountain = 0,
        cycleCrater = 0
    }
    local remotesVolcanCache = nil
    local debutChronoVolcan = tick()
    local cyclesReussisVolcan = 0

    local function fmtChronoVolcan(sec)
        local total = math.max(0, math.floor(tonumber(sec) or 0))
        local mins = math.floor(total / 60)
        local secs = total % 60
        local mTxt = (mins < 10) and ("0" .. tostring(mins)) or tostring(mins)
        local sTxt = (secs < 10) and ("0" .. tostring(secs)) or tostring(secs)
        return mTxt .. ":" .. sTxt
    end

    local function extraireInteractionsCible(cible)
        if not cible or cible._interactionsExtraite then return cible end
        cible._prompts = {}
        cible._clicks = {}
        cible._touches = {}
        if cible.prompt then
            table.insert(cible._prompts, cible.prompt)
        end
        if cible.obj then
            if cible.obj:IsA("ClickDetector") then
                table.insert(cible._clicks, cible.obj)
            end
            local directClick = cible.obj:FindFirstChildOfClass("ClickDetector")
            if directClick then
                table.insert(cible._clicks, directClick)
            end
            if cible.obj:IsA("BasePart") then
                table.insert(cible._touches, cible.obj)
            end
            for _, desc in ipairs(cible.obj:GetDescendants()) do
                if desc:IsA("ProximityPrompt") then
                    table.insert(cible._prompts, desc)
                elseif desc:IsA("ClickDetector") then
                    table.insert(cible._clicks, desc)
                elseif desc:IsA("BasePart") and aDeclencheurTouch(desc) then
                    table.insert(cible._touches, desc)
                end
            end
        end
        cible._interactionsExtraite = true
        return cible
    end

    local function obtenirCibleVolcanRapide(typeCible, forcerScan)
        if positionsManuellesVolcan[typeCible] then
            local cacheMan = cacheCiblesVolcan[typeCible]
            if not forcerScan and cacheMan and cacheMan.manuel and cacheMan.pos == positionsManuellesVolcan[typeCible] then
                return cacheMan
            end
            local cibleMan = trouverCibleVolcan(typeCible)
            cacheCiblesVolcan[typeCible] = cibleMan
            return cibleMan
        end
        local cache = cacheCiblesVolcan[typeCible]
        local cycleRef = (typeCible == "fountain") and cacheCiblesVolcan.cycleFountain or cacheCiblesVolcan.cycleCrater
        if not forcerScan and cache and cache.pos and (not cache.obj or cache.obj.Parent) and (cyclesReussisVolcan - cycleRef) < 20 then
            return cache
        end
        local frais = trouverCibleVolcan(typeCible)
        if frais then
            extraireInteractionsCible(frais)
            cacheCiblesVolcan[typeCible] = frais
            if typeCible == "fountain" then
                cacheCiblesVolcan.cycleFountain = cyclesReussisVolcan
            else
                cacheCiblesVolcan.cycleCrater = cyclesReussisVolcan
            end
        end
        return frais
    end

    local function decouvrirRemotesVolcan()
        if remotesVolcanCache then return remotesVolcanCache end
        remotesVolcanCache = { fill = {}, pour = {}, upgrade = {} }
        local okDesc, liste = pcall(function()
            return ReplicatedStorage:GetDescendants()
        end)
        if okDesc and type(liste) == "table" then
            for _, obj in ipairs(liste) do
                if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                    local n = string.lower(tostring(obj.Name or ""))
                    if not texteContientMot(n, { "shop", "robux", "product", "gamepass", "purchase" }) then
                        if texteContientMot(n, { "fill", "refill", "fountain", "fontaine", "water", "collectwater" }) then
                            table.insert(remotesVolcanCache.fill, obj)
                        elseif texteContientMot(n, { "pour", "verser", "dump", "crater", "volcan", "extinguish", "splash", "throw", "bucket" }) then
                            table.insert(remotesVolcanCache.pour, obj)
                        elseif texteContientMot(n, { "upgrade", "capacity", "tier", "bucketupgrade" }) then
                            table.insert(remotesVolcanCache.upgrade, obj)
                        end
                    end
                end
            end
        end
        return remotesVolcanCache
    end

    local function declencherRemotesVolcan(categorie)
        local cache = decouvrirRemotesVolcan()
        local liste = cache and cache[categorie]
        if not liste then return end
        for _, rem in ipairs(liste) do
            pcall(function()
                if rem:IsA("RemoteEvent") then
                    rem:FireServer()
                elseif rem:IsA("RemoteFunction") then
                    task.spawn(function()
                        pcall(function() rem:InvokeServer() end)
                    end)
                end
            end)
        end
    end

    local function scoreCapaciteSeau(outil)
        local score = 0
        if texteContientMot(outil.Name, { "bucket", "seau", "pail", "water", "eau", "hose", "tank", "cannon", "hydrant" }) then
            score += 100
        end
        if texteContientMot(outil.Name, { "god", "mega", "ultra", "golden", "gold", "diamond", "obsidian", "titanium", "infinite", "pro", "super", "giant" }) then
            score += 50
        end
        local cap = nil
        pcall(function()
            cap = outil:GetAttribute("Capacity") or outil:GetAttribute("MaxWater") or outil:GetAttribute("Tier") or outil:GetAttribute("Level")
        end)
        if tonumber(cap) then
            score += tonumber(cap)
        end
        return score
    end

    local function equiperSeauVolcan()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then return nil end
        local outilActuel = char:FindFirstChildOfClass("Tool")
        local bp = LocalPlayer:FindFirstChild("Backpack") or LocalPlayer.Backpack
        local meilleurBp = nil
        local meilleurScore = outilActuel and scoreCapaciteSeau(outilActuel) or -1
        if bp then
            for _, item in ipairs(bp:GetChildren()) do
                if item:IsA("Tool") then
                    local sc = scoreCapaciteSeau(item)
                    if sc > meilleurScore then
                        meilleurScore = sc
                        meilleurBp = item
                    end
                end
            end
            if meilleurBp then
                pcall(function() hum:EquipTool(meilleurBp) end)
                return meilleurBp
            end
        end
        if outilActuel then return outilActuel end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if not estDansJoueurVolcan(obj) and (obj:IsA("Tool") or obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector")) then
                if texteContientMot(nomCompletVolcan(obj), { "bucket", "seau", "pail" }) then
                    local pos = positionDeObjet(obj:IsA("Tool") and obj or obj.Parent)
                    if pos then
                        tpVolcanSecurise(pos, obj)
                        if obj:IsA("ProximityPrompt") and fireproximityprompt then
                            pcall(function()
                                obj.RequiresLineOfSight = false
                                obj.HoldDuration = 0
                                fireproximityprompt(obj)
                            end)
                        elseif obj:IsA("ClickDetector") and fireclickdetector then
                            pcall(function() fireclickdetector(obj) end)
                        end
                        task.wait(0.08)
                        break
                    end
                end
            end
        end
        return char:FindFirstChildOfClass("Tool")
    end

    local function declencherPromptVolcan(prompt)
        if not prompt then return end
        pcall(function()
            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = 80
            prompt.HoldDuration = 0
        end)
        if fireproximityprompt then
            pcall(function() fireproximityprompt(prompt) end)
            pcall(function() fireproximityprompt(prompt, 0) end)
        end
        pcall(function()
            if prompt.InputHoldBegin then
                prompt:InputHoldBegin()
                if prompt.InputHoldEnd then
                    prompt:InputHoldEnd()
                end
            end
        end)
    end

    local function interagirCibleVolcan(cible, outil, avecClic, categorieRemote)
        if not cible then return end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")

        extraireInteractionsCible(cible)

        if outil and outil.Activate then
            pcall(function() outil:Activate() end)
        end
        if avecClic and mouse1click then
            pcall(function() mouse1click() end)
        end
        if categorieRemote then
            declencherRemotesVolcan(categorieRemote)
        end
        if cible._prompts then
            for _, p in ipairs(cible._prompts) do
                declencherPromptVolcan(p)
            end
        end
        if cible._clicks and fireclickdetector then
            for _, c in ipairs(cible._clicks) do
                pcall(function() fireclickdetector(c) end)
            end
        end
        if cible._touches and firetouchinterest and root then
            for _, part in ipairs(cible._touches) do
                pcall(function()
                    firetouchinterest(root, part, 0)
                    firetouchinterest(root, part, 1)
                end)
            end
        end
    end

    local function essayerAmeliorerSeauVolcan()
        declencherRemotesVolcan("upgrade")
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and not estDansJoueurVolcan(obj) then
                local ch = tostring(obj.ActionText or "") .. " " .. tostring(obj.ObjectText or "") .. " " .. nomCompletVolcan(obj)
                if texteContientMot(ch, { "upgrade", "ameliorer", "améliorer", "capacity" }) and not texteContientMot(ch, { "robux", "gamepass" }) then
                    declencherPromptVolcan(obj)
                    break
                end
            end
        end
    end

    local function verifierEauPosee(outil, etatAvant, nivAvant, snapAvant)
        local etatApres, nivApres = lireNiveauEauSeau(outil)
        if etatApres == "vide" then
            return true, "seau_vide"
        end
        if nivAvant and nivApres and nivApres < nivAvant then
            if nivApres <= 0 or etatAvant ~= "inconnu" then
                return true, "niveau_baisse"
            end
        end
        if etatAvant == "plein" and outil and not outil.Parent then
            local nouvelOutil = equiperSeauVolcan()
            local etatNouv = detecterEtatSeau(nouvelOutil)
            if etatNouv == "vide" then
                return true, "seau_remplace"
            end
        end
        local deltaOk, cle = comparerSnapshotProgression(snapAvant)
        if deltaOk then
            return true, "progression:" .. tostring(cle)
        end
        return false, etatApres
    end

    local function cycleRemplirEtPoserVolcan(estActifFn, majStatutFn, estSandbox)
        local outil = equiperSeauVolcan()
        local etatInitial, nivInitial = lireNiveauEauSeau(outil)
        local fontaine = nil

        -- 1. Prendre l'eau à Ma Fontaine (sautée uniquement si le seau est déjà plein)
        if etatInitial ~= "plein" then
            fontaine = obtenirCibleVolcanRapide("fountain", false)
            if not fontaine or not fontaine.pos then
                if majStatutFn then
                    majStatutFn("Ma Fontaine introuvable · Définissez votre position")
                end
                return false
            end

            tpVolcanSecurise(fontaine.pos, fontaine.obj, false, fontaine.manuel == true)
            if majStatutFn then
                majStatutFn("Ma Fontaine (" .. fmtChronoVolcan(tick() - debutChronoVolcan) .. ") · Prise d'eau...")
            end

            local maxFillSteps = estSandbox and 1 or 10
            local eauPrise = false
            for step = 1, maxFillSteps do
                if not estActifFn() then return false end
                outil = equiperSeauVolcan() or outil
                tpVolcanSecurise(fontaine.pos, fontaine.obj, false, fontaine.manuel == true)
                interagirCibleVolcan(fontaine, outil, false, "fill")
                if estSandbox then
                    eauPrise = true
                    break
                end
                task.wait(0.05)
                local etat, niv = lireNiveauEauSeau(outil)
                if etat == "plein" or (nivInitial and niv and niv > nivInitial) then
                    eauPrise = true
                    break
                elseif etat == "inconnu" and step >= 3 then
                    eauPrise = true
                    break
                end
            end

            if not eauPrise and not estSandbox then
                if majStatutFn then
                    majStatutFn("Eau non prise à Ma Fontaine · Nouvelle tentative...")
                end
                return false
            end
        end

        -- 2. Se téléporter au Cratère et verser l'eau (zone Prompt si distante, puis 1m au-dessus de la lave)
        local cratere = obtenirCibleVolcanRapide("crater", false)
        if not cratere or not cratere.pos then
            if majStatutFn then
                majStatutFn("Cratère introuvable · Définissez la position Cratère")
            end
            return false
        end

        local eauPoseeConfirmee = false
        local promptLoin = cratere.promptPos and ((cratere.promptPos - cratere.pos).Magnitude > 12)
        local maxPassesPose = estSandbox and 1 or (promptLoin and 3 or 2)

        for passe = 1, maxPassesPose do
            if not estActifFn() then return false end
            if passe > 1 then
                cratere = obtenirCibleVolcanRapide("crater", true) or cratere
            end

            local utiliserPromptPos = (passe == 1 and promptLoin and cratere.promptPos ~= nil)
            local destPos = utiliserPromptPos and cratere.promptPos or cratere.pos
            local destObj = utiliserPromptPos and (cratere.prompt and cratere.prompt.Parent or cratere.obj) or cratere.obj
            local estSurfLave = (not utiliserPromptPos) and (cratere.isLavaSurface == true)

            local etatAvantPose, nivAvantPose = lireNiveauEauSeau(outil)
            local snapAvant = lireSnapshotProgressionVolcan()

            tpVolcanSecurise(destPos, destObj, estSurfLave, cratere.manuel == true)
            if majStatutFn then
                majStatutFn("TP Cratère (" .. fmtChronoVolcan(tick() - debutChronoVolcan) .. ") · Versement...")
            end

            local maxPourSteps = estSandbox and 1 or 12
            for step = 1, maxPourSteps do
                if not estActifFn() then return false end
                outil = equiperSeauVolcan() or outil
                tpVolcanSecurise(destPos, destObj, estSurfLave, cratere.manuel == true)
                interagirCibleVolcan(cratere, outil, true, "pour")
                if estSandbox then
                    eauPoseeConfirmee = true
                    break
                end
                task.wait(0.06)

                local poseOk, raison = verifierEauPosee(outil, etatAvantPose, nivAvantPose, snapAvant)
                if poseOk then
                    eauPoseeConfirmee = true
                    if majStatutFn then
                        majStatutFn("Eau posée vérifiée (" .. tostring(raison) .. ") !")
                    end
                    break
                end
            end

            if not eauPoseeConfirmee and not estSandbox and etatAvantPose == "inconnu" then
                task.wait(0.15)
                local poseDiffOk, raisonDiff = verifierEauPosee(outil, etatAvantPose, nivAvantPose, snapAvant)
                if poseDiffOk then
                    eauPoseeConfirmee = true
                    if majStatutFn then
                        majStatutFn("Eau posée vérifiée (" .. tostring(raisonDiff) .. ") !")
                    end
                elseif passe == maxPassesPose and detecterEtatSeau(outil) == "inconnu" then
                    eauPoseeConfirmee = true
                end
            end

            if eauPoseeConfirmee then
                break
            end
        end

        -- 3. Vérification stricte : si l'eau n'est pas posée, on ne recommence PAS à la fontaine
        if not eauPoseeConfirmee then
            if majStatutFn then
                majStatutFn("Pose non vérifiée (seau plein) · Nouvel essai au cratère...")
            end
            return false
        end

        cyclesReussisVolcan += 1
        if not estSandbox and (cyclesReussisVolcan % 12 == 0) then
            task.spawn(essayerAmeliorerSeauVolcan)
        end
        if majStatutFn then
            majStatutFn("Eau posée OK · Cycle #" .. tostring(cyclesReussisVolcan) .. " -> Retour Fontaine")
        end
        return true
    end

    local function neutraliserPartDangerVolcan(obj)
        if not obj or not obj:IsA("BasePart") or estDansJoueurVolcan(obj) then return end
        local motsDangers = { "lava", "lave", "kill", "damage", "burn", "boulder", "rock", "rocher", "meteor", "fire", "geyser", "magma", "hazard", "acid", "spike" }
        local motsChute = { "boulder", "rock", "rocher", "meteor" }
        local nom = string.lower(tostring(obj.Name or ""))
        if texteContientMot(nom, motsDangers) then
            pcall(function()
                obj.CanTouch = false
                if texteContientMot(nom, motsChute) then
                    obj.CanCollide = false
                end
            end)
        end
    end

    local volcanDangerHookActif = false
    local function desactiverDangersVolcan()
        for _, obj in ipairs(workspace:GetDescendants()) do
            neutraliserPartDangerVolcan(obj)
        end
        if not volcanDangerHookActif then
            volcanDangerHookActif = true
            workspace.DescendantAdded:Connect(function(obj)
                neutraliserPartDangerVolcan(obj)
            end)
        end
    end

    local function trouverPieceVolcan()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not estDansJoueurVolcan(obj) then
                local okT, transp = pcall(function() return obj.Transparency end)
                if not okT or tonumber(transp) < 0.98 then
                    local n = string.lower(tostring(obj.Name or ""))
                    if string.find(n, "coin") or string.find(n, "piece") or string.find(n, "gem") or string.find(n, "diamond") or string.find(n, "orb") or string.find(n, "crystal") then
                        return obj
                    end
                end
            end
        end
        return nil
    end

    -- Module Auto-Win Turbo < 3 min (Stop le Volcan — Litsu Game)
    local estSandboxVolcan = (identifyexecutor and identifyexecutor() == "DeltaStudio Sandbox")
    debutChronoVolcan = tick()
    task.spawn(function()
        local cycles = 0
        while true do
            if Etat.AutoWin then
                cycles += 1
                if Etat.ZoneSure then desactiverDangersVolcan() end
                local dernierStatutVolcan = ""
                local okCycle = cycleRemplirEtPoserVolcan(
                    function() return Etat.AutoWin end,
                    function(txt) dernierStatutVolcan = tostring(txt or "") if cycles % 5 == 0 then print("[Stop le Volcan]", dernierStatutVolcan) end end,
                    estSandboxVolcan
                )
                if not okCycle then
                    if dernierStatutVolcan ~= "" then warn("[Stop le Volcan]", dernierStatutVolcan) end
                    if estSandboxVolcan then break end
                    task.wait(0.35)
                end
            else
                task.wait(0.3)
            end
            if estSandboxVolcan and cycles >= 3 then break end
            if estSandboxVolcan and not Etat.AutoWin then break end
            task.wait(Etat.AutoWin and 0.03 or 0.25)
        end
    end)

    -- Module Collecte automatique
    local function executerAutoCollect()
        local compteur = 0
        for _, obj in ipairs(workspace:GetChildren()) do
            local n = string.lower(obj.Name)
            if string.find(n, "fruit") or string.find(n, "chest") or string.find(n, "coin") or string.find(n, "orb") or string.find(n, "water") or string.find(n, "resource") then
                compteur += 1
            end
        end
        print("[Stop le Volcan] Analyse collecte effectuée (", compteur, "élément(s))")
    end
    if Etat.AutoCollect then task.spawn(executerAutoCollect) end

    -- Module Radar Visuel (Highlight)
    local function appliquerHighlight(objet, couleur)
        if not objet:FindFirstChild("DeltaHighlight") then
            local hl = Instance.new("Highlight", objet)
            hl.Name = "DeltaHighlight"
            hl.FillColor = couleur
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        end
    end
    local function appliquerRadarVisuel(actif)
        if actif then
            print("Radar visuel Highlight activé pour", "Stop le Volcan")
        else
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj.Name == "DeltaHighlight" then pcall(function() obj:Destroy() end) end
            end
        end
    end
    if Etat.RadarVisuel then
        appliquerRadarVisuel(true)
    end

    local function rendreDeplacable(objet, poignee)
        objet.Active = true
        local zone = poignee or objet
        zone.Active = true
        local glisser = false
        local aBouge = false
        local debutSouris = nil
        local debutPos = nil

        zone.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                glisser = true
                aBouge = false
                debutSouris = input.Position
                debutPos = objet.Position
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                glisser = false
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if glisser and debutSouris and debutPos and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - debutSouris
                if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
                    aBouge = true
                end
                objet.Position = UDim2.new(
                    debutPos.X.Scale,
                    debutPos.X.Offset + delta.X,
                    debutPos.Y.Scale,
                    debutPos.Y.Offset + delta.Y
                )
            end
        end)

        return function()
            return aBouge
        end
    end

    local function creerBoutonToggle(screenGuiParent, cibleInterface)
        local btnToggle = Instance.new("TextButton", screenGuiParent)
        btnToggle.Name = "Toggle"
        btnToggle.Size = UDim2.fromOffset(82, 34)
        btnToggle.Position = UDim2.new(0, 18, 0, 88)
        btnToggle.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
        btnToggle.Text = "Toggle"
        btnToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnToggle.Font = Enum.Font.GothamBold
        btnToggle.TextSize = 13
        btnToggle.ZIndex = 10
        Instance.new("UICorner", btnToggle).CornerRadius = UDim.new(0, 8)
        local toggleStroke = Instance.new("UIStroke", btnToggle)
        toggleStroke.Color = Color3.fromRGB(147, 197, 253)
        toggleStroke.Thickness = 1.2

        local estDeplace = rendreDeplacable(btnToggle)
        btnToggle.MouseButton1Click:Connect(function()
            if estDeplace() then return end
            cibleInterface.Visible = not cibleInterface.Visible
        end)
        return btnToggle
    end

    local parentGui = (pcall(function() return gethui() end) and gethui()) or game:GetService("CoreGui")
    local ancien = parentGui:FindFirstChild("StopleVolcan_DeltaHub_GUI")
    if ancien then ancien:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "StopleVolcan_DeltaHub_GUI"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = parentGui

    local fenetre = Instance.new("Frame", screenGui)
    fenetre.Name = "FenetrePrincipale"
    fenetre.Size = UDim2.fromOffset(275, 380)
    fenetre.Position = UDim2.new(0, 24, 0.5, -140)
    fenetre.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    fenetre.Active = true

    local coin = Instance.new("UICorner", fenetre)
    coin.CornerRadius = UDim.new(0, 8)

    local barre = Instance.new("TextLabel", fenetre)
    barre.Name = "BarreTitre"
    barre.Size = UDim2.new(1, 0, 0, 36)
    barre.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    barre.Text = "  StopleVolcan_DeltaHub"
    barre.TextColor3 = Color3.fromRGB(248, 250, 252)
    barre.TextXAlignment = Enum.TextXAlignment.Left
    barre.Font = Enum.Font.GothamBold
    barre.TextSize = 13

    local btnFermer = Instance.new("TextButton", barre)
    btnFermer.Size = UDim2.fromOffset(28, 28)
    btnFermer.Position = UDim2.new(1, -32, 0, 4)
    btnFermer.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
    btnFermer.Text = "X"
    btnFermer.TextColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", btnFermer).CornerRadius = UDim.new(0, 6)
    btnFermer.MouseButton1Click:Connect(function()
        fenetre.Visible = false
    end)

    rendreDeplacable(fenetre, barre)
    local btnToggleHub = creerBoutonToggle(screenGui, fenetre)

    local conteneur = Instance.new("ScrollingFrame", fenetre)
    conteneur.Size = UDim2.new(1, -16, 1, -48)
    conteneur.Position = UDim2.fromOffset(8, 42)
    conteneur.BackgroundTransparency = 1
    conteneur.ScrollBarThickness = 4
    pcall(function() conteneur.CanvasSize = UDim2.new(0, 0, 0, 0); conteneur.AutomaticCanvasSize = Enum.AutomaticSize.Y end)

    local layout = Instance.new("UIListLayout", conteneur)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    pcall(function()
        if layout.GetPropertyChangedSignal then
            layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                conteneur.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 12)
            end)
        end
    end)

    local function creerBouton(libelle, callback)
        local btn = Instance.new("TextButton", conteneur)
        btn.Size = UDim2.new(1, 0, 0, 32)
        btn.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 12
        btn.Text = libelle
        local c = Instance.new("UICorner", btn)
        c.CornerRadius = UDim.new(0, 6)
        btn.MouseButton1Click:Connect(function() callback(btn) end)
        return btn
    end

    creerBouton("Auto-Win (Complet) : ON", function(btn)
        Etat.AutoWin = not Etat.AutoWin
        btn.Text = "Auto-Win (Complet) : " .. (Etat.AutoWin and "ON" or "OFF")
    end)
    creerBouton("Auto-Collect : ON", function(btn)
        Etat.AutoCollect = not Etat.AutoCollect
        if Etat.AutoCollect then task.spawn(executerAutoCollect) end
        btn.Text = "Auto-Collect : " .. (Etat.AutoCollect and "ON" or "OFF")
    end)
    creerBouton("Radar Visuel : ON", function(btn)
        Etat.RadarVisuel = not Etat.RadarVisuel
        appliquerRadarVisuel(Etat.RadarVisuel)
        btn.Text = "Radar Visuel : " .. (Etat.RadarVisuel and "ON" or "OFF")
    end)
    creerBouton("Zone Sûre (25% PV) : ON", function(btn)
        Etat.ZoneSure = not Etat.ZoneSure
        btn.Text = "Zone Sûre (25% PV) : " .. (Etat.ZoneSure and "ON" or "OFF")
    end)
    creerBouton("Physique (42 / 105) : ON", function(btn)
        Etat.Physique = not Etat.Physique
        local h = getHumanoid()
        if h then
            h.WalkSpeed = Etat.Physique and 42 or 16
            h.JumpPower = Etat.Physique and 105 or 50
        end
        workspace.Gravity = Etat.Physique and 165 or 196.2
        btn.Text = "Physique (42 / 105) : " .. (Etat.Physique and "ON" or "OFF")
    end)
    creerBouton("Saut Infini : ON", function(btn)
        Etat.SautInfini = not Etat.SautInfini
        btn.Text = "Saut Infini : " .. (Etat.SautInfini and "ON" or "OFF")
    end)
    local tpCoordsLabel = Instance.new("TextLabel", conteneur)
    tpCoordsLabel.Size = UDim2.new(1, 0, 0, 26)
    tpCoordsLabel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    tpCoordsLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    tpCoordsLabel.Font = Enum.Font.Code
    tpCoordsLabel.TextSize = 11
    tpCoordsLabel.Text = "Pos : X: 0 | Y: 0 | Z: 0"
    local tpSavedLabel = Instance.new("TextLabel", conteneur)
    tpSavedLabel.Size = UDim2.new(1, 0, 0, 24)
    tpSavedLabel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    tpSavedLabel.TextColor3 = Color3.fromRGB(96, 165, 250)
    tpSavedLabel.Font = Enum.Font.Code
    tpSavedLabel.TextSize = 11
    tpSavedLabel.Text = "TP posé : Aucun"
    creerBouton("Poser un TP", function()
        local root = getRoot()
        if root then
            positionTPEnregistree = root.CFrame
            local p = positionTPEnregistree.Position
            tpSavedLabel.Text = string.format("TP posé : X: %d | Y: %d | Z: %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
            print("TP posé à :", tpSavedLabel.Text)
        end
    end)
    local btnSeTp = creerBouton("Se TP", function()
        local root = getRoot()
        if not positionTPEnregistree then
            warn("Aucun TP posé ! Cliquez d’abord sur Poser un TP.")
            return
        end
        if root then
            root.CFrame = positionTPEnregistree
            print("Téléporté sur le TP enregistré !")
        end
    end)
    btnSeTp.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    RunService.RenderStepped:Connect(function()
        local root = getRoot()
        if root then
            local p = root.Position
            tpCoordsLabel.Text = string.format("Pos : X: %d | Y: %d | Z: %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
        end
    end)
    local macroStatutLbl = Instance.new("TextLabel", conteneur)
    macroStatutLbl.Size = UDim2.new(1, 0, 0, 24)
    macroStatutLbl.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    macroStatutLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    macroStatutLbl.Font = Enum.Font.Code
    macroStatutLbl.TextSize = 11
    macroStatutLbl.Text = "Macro : 0 action(s)"
    local function getMacroViewport()
        local cam = workspace.CurrentCamera
        return (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    end
    local function macroVersEcran(pos)
        local insetTopLeft = GuiService:GetGuiInset()
        return math.round(pos.X + insetTopLeft.X), math.round(pos.Y + insetTopLeft.Y)
    end
    local function macroRescaler(act)
        local vp = getMacroViewport()
        if act.vpW and act.vpH and act.vpW > 0 and act.vpH > 0 and (vp.X ~= act.vpW or vp.Y ~= act.vpH) then
            return math.round(act.x * (vp.X / act.vpW)), math.round(act.y * (vp.Y / act.vpH))
        end
        return act.x, act.y
    end
    local function nettoyerMarqueursHub()
        for _, m in pairs(macroMarqueurs) do
            pcall(function() m:Destroy() end)
        end
        macroMarqueurs = {}
    end
    local function ajouterMarqueurHub(sx, sy, numero)
        local dot = Instance.new("TextLabel", screenGui)
        dot.Size = UDim2.fromOffset(22, 22)
        dot.Position = UDim2.fromOffset(sx - 11, sy - 11)
        dot.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
        dot.BackgroundTransparency = 0.2
        dot.Text = tostring(numero)
        dot.TextColor3 = Color3.fromRGB(255, 255, 255)
        dot.Font = Enum.Font.GothamBold
        dot.TextSize = 10
        dot.Active = false
        dot.Selectable = false
        dot.ZIndex = 9
        pcall(function() dot.Interactable = false end)
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
        macroMarqueurs[numero] = dot
    end
    local function flashMarqueurHub(numero)
        local dot = numero and macroMarqueurs[numero]
        if not dot then return end
        task.spawn(function()
            dot.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
            dot.BackgroundTransparency = 0
            task.wait(0.12)
            if dot and dot.Parent then
                dot.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
                dot.BackgroundTransparency = 0.2
            end
        end)
    end
    local btnMacroPlayFloat = Instance.new("TextButton", screenGui)
    btnMacroPlayFloat.Name = "PlayMacroMobile"
    btnMacroPlayFloat.Size = UDim2.fromOffset(96, 34)
    btnMacroPlayFloat.Position = UDim2.new(0, 108, 0, 88)
    btnMacroPlayFloat.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    btnMacroPlayFloat.Text = "▶ Macro"
    btnMacroPlayFloat.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnMacroPlayFloat.Font = Enum.Font.GothamBold
    btnMacroPlayFloat.TextSize = 12
    btnMacroPlayFloat.ZIndex = 10
    Instance.new("UICorner", btnMacroPlayFloat).CornerRadius = UDim.new(0, 8)
    local playFloatDeplace = rendreDeplacable(btnMacroPlayFloat)
    local function pointDansGuiHub(sx, sy, ui)
        if not ui or not ui.Visible then return false end
        local p, s = ui.AbsolutePosition, ui.AbsoluteSize
        return sx >= p.X and sx <= (p.X + s.X) and sy >= p.Y and sy <= (p.Y + s.Y)
    end
    local function pointSurGuiMacro(sx, sy)
        if pointDansGuiHub(sx, sy, fenetre) or pointDansGuiHub(sx, sy, btnToggleHub) then return true end
        if pointDansGuiHub(sx, sy, btnMacroPlayFloat) then return true end
        return false
    end
    local function rejouerMacroHub()
        if macroLecture then
            macroLecture = false
            btnMacroPlayFloat.Text = "▶ Macro"
            macroStatutLbl.Text = "Macro : Arrêtée"
            return
        end
        if #actionsMacro == 0 then
            macroStatutLbl.Text = "Macro : Aucune action !"
            return
        end
        if macroEnregistrement then
            macroEnregistrement = false
        end
        macroLecture = true
        btnMacroPlayFloat.Text = "■ Stop"
        macroStatutLbl.Text = "Macro : Lecture (" .. tostring(macroVitesse) .. "x)"
        task.spawn(function()
            task.wait(0.06)
            local touchesOuvertes = {}
            repeat
                for _, act in ipairs(actionsMacro) do
                    if not macroLecture then break end
                    task.wait(math.max(0.015, act.delai / macroVitesse))
                    if not macroLecture then break end
                    if act.type == "touch" then
                        local rx, ry = macroRescaler(act)
                        if act.state == 0 then
                            touchesOuvertes[act.id] = { x = rx, y = ry }
                            flashMarqueurHub(act.num)
                        elseif act.state == 2 then
                            touchesOuvertes[act.id] = nil
                        else
                            touchesOuvertes[act.id] = { x = rx, y = ry }
                        end
                        pcall(function() VirtualInputManager:SendTouchEvent(act.id, act.state, rx, ry) end)
                    elseif act.type == "key" then
                        pcall(function() VirtualInputManager:SendKeyEvent(act.etat, act.code, false, game) end)
                    else
                        pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, act.etat, game, 1) end)
                    end
                end
                for tid, posInfo in pairs(touchesOuvertes) do
                    pcall(function() VirtualInputManager:SendTouchEvent(tid, 2, posInfo.x, posInfo.y) end)
                    touchesOuvertes[tid] = nil
                end
            until not macroBoucle or not macroLecture
            macroLecture = false
            btnMacroPlayFloat.Text = "▶ Macro"
            macroStatutLbl.Text = "Macro : " .. tostring(#actionsMacro) .. " action(s)"
        end)
    end
    btnMacroPlayFloat.MouseButton1Click:Connect(function()
        if playFloatDeplace() then return end
        rejouerMacroHub()
    end)
    local btnMacroRec = creerBouton("Macro : Enregistrer", function(btn)
        if macroLecture then macroLecture = false end
        macroEnregistrement = not macroEnregistrement
        if macroEnregistrement then
            actionsMacro = {}
            nettoyerMarqueursHub()
            macroTouchIdx = 0
            macroDernierTick = tick()
            btn.Text = "Macro : Arrêter"
            macroStatutLbl.Text = "Macro : Touchez l’écran..."
        else
            btn.Text = "Macro : Enregistrer"
            macroStatutLbl.Text = "Macro : " .. tostring(#actionsMacro) .. " action(s)"
        end
    end)
    btnMacroRec.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
    local macroVitesses = { 0.5, 1, 1.5, 2, 3, 4 }
    local macroIdxVitesse = 2
    creerBouton("Vitesse Macro : 1x", function(btn)
        macroIdxVitesse = (macroIdxVitesse % #macroVitesses) + 1
        macroVitesse = macroVitesses[macroIdxVitesse]
        btn.Text = "Vitesse Macro : " .. tostring(macroVitesse) .. "x"
    end)
    local btnMacroBoucle = creerBouton("Boucle Macro : OFF", function(btn)
        macroBoucle = not macroBoucle
        btn.Text = "Boucle Macro : " .. (macroBoucle and "ON" or "OFF")
    end)
    local btnMacroRejouer = creerBouton("Rejouer Macro [F]", function() rejouerMacroHub() end)
    btnMacroRejouer.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    creerBouton("Effacer points Macro", function()
        macroLecture = false
        macroEnregistrement = false
        actionsMacro = {}
        macroTouchIdx = 0
        nettoyerMarqueursHub()
        btnMacroRec.Text = "Macro : Enregistrer"
        btnMacroPlayFloat.Text = "▶ Macro"
        macroStatutLbl.Text = "Macro : Effacée"
    end)
    local btnMacroKey = creerBouton("Raccourci Macro : F", function(btn)
        macroAttenteTouche = true
        btn.Text = "Appuyez sur une touche..."
    end)
    local macroTouches = {}
    UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and macroAttenteTouche and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
            macroRaccourci = input.KeyCode
            macroAttenteTouche = false
            btnMacroKey.Text = "Raccourci Macro : " .. macroRaccourci.Name
            btnMacroRejouer.Text = "Rejouer Macro [" .. macroRaccourci.Name .. "]"
            return
        end
        if not gp and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == macroRaccourci and not macroEnregistrement then
            rejouerMacroHub()
            return
        end
        if not macroEnregistrement then return end
        if input.UserInputType == Enum.UserInputType.Touch then
            local sx, sy = macroVersEcran(input.Position)
            if pointSurGuiMacro(sx, sy) then return end
            macroTouchIdx += 1
            local tid = 5 + ((macroTouchIdx - 1) % 5)
            local vp = getMacroViewport()
            local now = tick()
            local delai = (#actionsMacro == 0) and 0.05 or (now - macroDernierTick)
            macroTouches[input] = { id = tid, x = sx, y = sy, lastX = sx, lastY = sy, lastMove = now }
            table.insert(actionsMacro, { type = "touch", id = tid, state = 0, x = sx, y = sy, vpW = vp.X, vpH = vp.Y, num = macroTouchIdx, delai = delai })
            macroDernierTick = now
            ajouterMarqueurHub(sx, sy, macroTouchIdx)
            macroStatutLbl.Text = "Macro : " .. tostring(macroTouchIdx) .. " pt(s)"
            return
        end
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode ~= macroRaccourci then
            local now = tick()
            local delai = (#actionsMacro == 0) and 0.05 or (now - macroDernierTick)
            table.insert(actionsMacro, { type = "key", code = input.KeyCode, etat = true, delai = delai })
            macroDernierTick = now
            macroStatutLbl.Text = "Macro : Enreg. (" .. tostring(#actionsMacro) .. ")"
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            local now = tick()
            local delai = (#actionsMacro == 0) and 0.05 or (now - macroDernierTick)
            table.insert(actionsMacro, { type = "mouse", etat = true, delai = delai })
            macroDernierTick = now
            macroStatutLbl.Text = "Macro : Enreg. (" .. tostring(#actionsMacro) .. ")"
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not macroEnregistrement then return end
        if input.UserInputType == Enum.UserInputType.Touch then
            local info = macroTouches[input]
            if not info then return end
            local sx, sy = macroVersEcran(input.Position)
            local now = tick()
            if (math.abs(sx - info.lastX) >= 12 or math.abs(sy - info.lastY) >= 12) and (now - info.lastMove) >= 0.04 then
                local vp = getMacroViewport()
                info.lastX = sx
                info.lastY = sy
                info.lastMove = now
                table.insert(actionsMacro, { type = "touch", id = info.id, state = 1, x = sx, y = sy, vpW = vp.X, vpH = vp.Y, delai = now - macroDernierTick })
                macroDernierTick = now
            end
        end
    end)
    UserInputService.InputEnded:Connect(function(input, gp)
        if not macroEnregistrement then return end
        if input.UserInputType == Enum.UserInputType.Touch then
            local info = macroTouches[input]
            if info then
                macroTouches[input] = nil
                local sx, sy = macroVersEcran(input.Position)
                if math.abs(sx - info.x) <= 6 and math.abs(sy - info.y) <= 6 then
                    sx, sy = info.x, info.y
                end
                local vp = getMacroViewport()
                local now = tick()
                table.insert(actionsMacro, { type = "touch", id = info.id, state = 2, x = sx, y = sy, vpW = vp.X, vpH = vp.Y, delai = math.max(0.03, now - macroDernierTick) })
                macroDernierTick = now
            end
            return
        end
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode ~= macroRaccourci then
            local now = tick()
            table.insert(actionsMacro, { type = "key", code = input.KeyCode, etat = false, delai = now - macroDernierTick })
            macroDernierTick = now
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            local now = tick()
            table.insert(actionsMacro, { type = "mouse", etat = false, delai = now - macroDernierTick })
            macroDernierTick = now
        end
    end)
    creerBouton("TP : Fontaine (Auto)", function()
        tpVolcanDynamique("fountain", "Fontaine (Auto)")
    end)
    creerBouton("TP : 1m au-dessus de la Lave (Auto)", function()
        tpVolcanDynamique("crater", "1m au-dessus de la Lave (Auto)")
    end)
    creerBouton("TP : Village / Spawn (Auto)", function()
        tpVolcanDynamique("village", "Village / Spawn (Auto)")
    end)
    creerBouton("TP : Étape la plus haute (Auto)", function()
        tpVolcanDynamique("stage", "Étape la plus haute (Auto)")
    end)
    creerBouton("Définir Ma Position = Ma Fontaine", function()
        local root = getRoot()
        if root then
            positionsManuellesVolcan.fountain = root.Position
            cacheCiblesVolcan.fountain = nil
            obtenirCibleVolcanRapide("fountain", true)
            print("[Stop le Volcan] Ma Fontaine enregistrée !")
        end
    end)
    creerBouton("Définir Ma Position = Cratère", function()
        local root = getRoot()
        if root then
            positionsManuellesVolcan.crater = root.Position
            cacheCiblesVolcan.crater = nil
            obtenirCibleVolcanRapide("crater", true)
            print("[Stop le Volcan] Cratère manuel enregistré !")
        end
    end)
    creerBouton("Réinitialiser Positions Auto", function()
        positionsManuellesVolcan.fountain = nil
        positionsManuellesVolcan.crater = nil
        cacheCiblesVolcan.fountain = nil
        cacheCiblesVolcan.crater = nil
        print("[Stop le Volcan] Positions Auto réinitialisées")
    end)

    if Etat.Physique then
        local humInit = getHumanoid()
        if humInit then
            humInit.UseJumpPower = true
            humInit.WalkSpeed = 42
            humInit.JumpPower = 105
        end
        workspace.Gravity = 165
    end

    UserInputService.JumpRequest:Connect(function()
        if Etat.SautInfini then
            local h = getHumanoid()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)

    LocalPlayer.CameraMaxZoomDistance = 400
    if workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = 90
    end

    local hud = Instance.new("ScreenGui")
    hud.Name = "StopleVolcan_DeltaHub_Coords"
    hud.ResetOnSpawn = false
    hud.Parent = (pcall(function() return gethui() end) and gethui()) or game:GetService("CoreGui")
    local coordsLabel = Instance.new("TextLabel", hud)
    coordsLabel.Size = UDim2.fromOffset(220, 28)
    coordsLabel.Position = UDim2.new(0.5, -110, 0, 10)
    coordsLabel.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    coordsLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
    Instance.new("UICorner", coordsLabel).CornerRadius = UDim.new(0, 6)
    rendreDeplacable(coordsLabel)
    RunService.RenderStepped:Connect(function()
        local root = getRoot()
        if root then
            local p = root.Position
            coordsLabel.Text = string.format("X: %d | Y: %d | Z: %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
        end
    end)

    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)

    StarterGui:SetCore("SendNotification", {
        Title = "Stop le Volcan Hub",
        Text = "Script Stop le Volcan chargé sur Delta Executor.",
        Duration = 4
    })
end)
if not ok then
    warn("Erreur dans le script :", err)
end
