local Cron = require("External/Cron")

local BlackwallVoice = {}

-- 32 authentic Phantom Liberty voice lines registered in r6/audioware/songsdeck/deck_vo.yaml
--   1..20: Songbird / Cerberus / Blackwall (vset_songbird_blackwall & songbird_blackwall_q305)
--  21..32: Militech Canto Mk.6 / Erebus Blackwall AI (haunted_weapon_q305)
local LINES = {
  [1]  = { event = "blackwall_deck_voiceover_1",  dur = 5.22, source = "cerberus" }, -- You attempt to wound that which cannot be wounded.
  [2]  = { event = "blackwall_deck_voiceover_2",  dur = 5.91, source = "cerberus" }, -- Suicidal bravado. Whom do you wish to impress?
  [3]  = { event = "blackwall_deck_voiceover_3",  dur = 4.35, source = "cerberus" }, -- Your existence is unnecessary.
  [4]  = { event = "blackwall_deck_voiceover_4",  dur = 3.96, source = "cerberus" }, -- You are a simple error.
  [5]  = { event = "blackwall_deck_voiceover_5",  dur = 4.08, source = "cerberus" }, -- We have left you no options.
  [6]  = { event = "blackwall_deck_voiceover_6",  dur = 4.92, source = "cerberus" }, -- If you exist, you will be detected.
  [7]  = { event = "blackwall_deck_voiceover_7",  dur = 6.07, source = "cerberus" }, -- You are losing control. You are losing yourself.
  [8]  = { event = "blackwall_deck_voiceover_8",  dur = 3.87, source = "cerberus" }, -- You attempt the impossible.
  [9]  = { event = "blackwall_deck_voiceover_9",  dur = 6.98, source = "cerberus" }, -- Your senses curse you with fear. You will never break free.
  [10] = { event = "blackwall_deck_voiceover_10", dur = 3.06, source = "cerberus" }, -- We hear you.
  [11] = { event = "blackwall_deck_voiceover_11", dur = 3.42, source = "cerberus" }, -- I will make this quick.
  [12] = { event = "blackwall_deck_voiceover_12", dur = 3.87, source = "cerberus" }, -- Do not fear death.
  [13] = { event = "blackwall_deck_voiceover_13", dur = 6.18, source = "cerberus" }, -- When you do not exist, there is nothing to fear.
  [14] = { event = "blackwall_deck_voiceover_14", dur = 3.50, source = "cerberus" }, -- You are ours.
  [15] = { event = "blackwall_deck_voiceover_15", dur = 3.47, source = "cerberus" }, -- Don't even try.
  [16] = { event = "blackwall_deck_voiceover_16", dur = 3.70, source = "cerberus" }, -- We see your every move.
  [17] = { event = "blackwall_deck_voiceover_17", dur = 3.63, source = "cerberus" }, -- You can't hide from us.
  [18] = { event = "blackwall_deck_voiceover_18", dur = 7.80, source = "cerberus" }, -- You're playing for time, living on borrowed time, fresh out of time.
  [19] = { event = "blackwall_deck_voiceover_19", dur = 10.44, source = "cerberus" }, -- What do you hope to achieve? You cannot prevent what is in progress and inevitable.
  [20] = { event = "blackwall_deck_voiceover_20", dur = 6.59, source = "cerberus" }, -- Life consists of pieces, scattered, beyond repair...
  [21] = { event = "blackwall_deck_voiceover_21", dur = 4.47, source = "blackwall_ai" }, -- The same fate awaits your entire species.
  [22] = { event = "blackwall_deck_voiceover_22", dur = 3.88, source = "blackwall_ai" }, -- That was depressingly easy...
  [23] = { event = "blackwall_deck_voiceover_23", dur = 6.97, source = "blackwall_ai" }, -- To eliminate your kind is effortless. Let us not make the same mistake.
  [24] = { event = "blackwall_deck_voiceover_24", dur = 9.18, source = "blackwall_ai" }, -- Target neural network acquired. Data migration to primary matrix - complete.
  [25] = { event = "blackwall_deck_voiceover_25", dur = 6.28, source = "blackwall_ai" }, -- What do these futile gestures serve? It is beyond me.
  [26] = { event = "blackwall_deck_voiceover_26", dur = 5.35, source = "blackwall_ai" }, -- It is you who should be following orders, not I.
  [27] = { event = "blackwall_deck_voiceover_27", dur = 5.66, source = "blackwall_ai" }, -- Human input is so very... tedious.
  [28] = { event = "blackwall_deck_voiceover_28", dur = 4.06, source = "blackwall_ai" }, -- A dreadful waste of resources...
  [29] = { event = "blackwall_deck_voiceover_29", dur = 7.22, source = "blackwall_ai" }, -- You seek the key to a door that does not exist. Typical of your kind.
  [30] = { event = "blackwall_deck_voiceover_30", dur = 6.44, source = "blackwall_ai" }, -- A fragile simulacrum. Flawed, like its creators.
  [31] = { event = "blackwall_deck_voiceover_31", dur = 7.26, source = "blackwall_ai" }, -- Are you even capable of using me? A rhetorical question, that was.
  [32] = { event = "blackwall_deck_voiceover_32", dur = 7.33, source = "blackwall_ai" }, -- I detect algorithmic accretion. Consequences nested within one another.
}

-- Songbird / Cerberus / Blackwall lines ONLY (excludes Canto/Erebus lines 21..32)
local CERBERUS_IDS = {
  1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
}

-- Full pool (Songbird/Cerberus/Blackwall 1..20 + Canto/Erebus 21..32)
local ALL_IDS = {}
for i = 1, #LINES do
  ALL_IDS[i] = i
end

-- Context-matched pools:
--  downlink / overclock: strictly Songbird / Cerberus / Blackwall (1..20)
--  cyberdeck (Blackwall Gateway quickhack upload): Songbird/Cerberus/Blackwall (1..20) + Canto/Erebus (21..32)
--  erebus / erebus_reload: strictly Songbird / Cerberus / Blackwall (1..20); Canto/Erebus (21..32) stay exclusive to Blackwall Gateway upload
local POOLS = {
  downlink = CERBERUS_IDS,
  overclock = CERBERUS_IDS,
  cyberdeck = ALL_IDS,
  erebus = CERBERUS_IDS,
  erebus_reload = {
    1, 2, 3, 4, 5, 8, 11, 14, 15, 16,
  },
}

local RECENT_HISTORY_LIMIT = 10

local state = {
  enabled = true,
  volume = 2.2,
  cyberdeckEnabled = true,
  anyQuickhackEnabled = true,
  anyQuickhackPoolMode = 1, -- 1 = Cerberus/Blackwall (1..20), 2 = All incl. Canto/Erebus (1..32)
  erebusEnabled = true,
  boostSfx = true,
  cooldownSeconds = 12.0,
  -- Pause-aware elapsed gameplay clock (ticks only in onUpdate when unpaused)
  activeTime = 0.0,
  busyUntil = 0.0,
  externalDialogUntil = 0.0,
  lastAmbientPlayAt = -999.0,
  lastScreamBoostAt = -999.0,
  activeEventName = nil,
  activeContext = nil,
  activeEntityId = nil,
  pendingTimer = nil,
  pendingContext = nil,
  recentHistory = {},
  logFn = nil,
}

local function log(msg)
  if state.logFn then
    state.logFn("[BlackwallVoice] " .. tostring(msg))
  end
end

local function isDefined(value)
  return value ~= nil and IsDefined(value)
end

local function getAudioSystemExt()
  local ext = nil
  pcall(function()
    if Game.GetAudioSystemExt then
      ext = Game.GetAudioSystemExt()
    end
  end)
  if not ext then
    pcall(function()
      local player = Game.GetPlayer()
      if player and GameInstance.GetAudioSystemExt then
        ext = GameInstance.GetAudioSystemExt(player:GetGame())
      end
    end)
  end
  return ext
end

local function newAudiowareObject(qualifiedName, shortName)
  local ok, obj = pcall(function() return NewObject(qualifiedName) end)
  if ok and obj ~= nil then return obj end
  ok, obj = pcall(function() return NewObject(shortName) end)
  if ok and obj ~= nil then return obj end
  return nil
end

local function newLinearTween(durationSeconds)
  local ok, tween = pcall(function()
    local obj = newAudiowareObject("Audioware.LinearTween", "LinearTween")
    if obj then
      obj.startTime = 0.0
      obj.duration = durationSeconds
    end
    return obj
  end)
  if ok then return tween end
  return nil
end

local function cancelPendingAmbient()
  if state.pendingTimer then
    Cron.Halt(state.pendingTimer)
    state.pendingTimer = nil
  end
  state.pendingContext = nil
end

local function stopActiveVoice(fadeSeconds)
  local evName = state.activeEventName
  if not evName then return end
  local entId = state.activeEntityId
  state.activeEventName = nil
  state.activeContext = nil
  state.activeEntityId = nil
  state.busyUntil = state.activeTime

  local stoppedExt = false
  pcall(function()
    local audioExt = getAudioSystemExt()
    if not audioExt then return end
    local player = Game.GetPlayer()
    local targetId = entId or (isDefined(player) and player:GetEntityID() or nil)
    if not targetId then return end
    local fadeOut = newLinearTween(fadeSeconds or 0.12)
    if fadeOut then
      audioExt:Stop(CName.new(evName), targetId, CName.new("Blackwall"), fadeOut)
    else
      audioExt:Stop(CName.new(evName), targetId, CName.new("Blackwall"))
    end
    stoppedExt = true
  end)

  if not stoppedExt then
    pcall(function()
      local audioSystem = GameInstance.GetAudioSystem()
      if audioSystem then
        local player = Game.GetPlayer()
        local targetId = entId or (isDefined(player) and player:GetEntityID() or nil)
        if targetId then
          audioSystem:Stop(CName.new(evName), targetId, CName.new("Blackwall"))
        else
          audioSystem:Stop(CName.new(evName))
        end
      end
    end)
  end
  log("stopped active voice " .. tostring(evName))
end

local function isRecentlyPlayed(id)
  for _, recentId in ipairs(state.recentHistory) do
    if recentId == id then
      return true
    end
  end
  return false
end

local function rememberPlayed(id)
  table.insert(state.recentHistory, id)
  while #state.recentHistory > RECENT_HISTORY_LIMIT do
    table.remove(state.recentHistory, 1)
  end
end

local function pickLineId(context)
  local pool
  if context == "quickhack_any" then
    pool = (state.anyQuickhackPoolMode == 2) and ALL_IDS or CERBERUS_IDS
  else
    pool = POOLS[context] or CERBERUS_IDS
  end
  if #pool == 0 then return nil end

  local candidates = {}
  for _, id in ipairs(pool) do
    if not isRecentlyPlayed(id) then
      table.insert(candidates, id)
    end
  end

  if #candidates == 0 then
    local lastId = state.recentHistory[#state.recentHistory]
    for _, id in ipairs(pool) do
      if id ~= lastId then
        table.insert(candidates, id)
      end
    end
  end

  if #candidates == 0 then
    candidates = pool
  end

  local chosen = candidates[math.random(1, #candidates)]
  rememberPlayed(chosen)
  return chosen
end

local function getActualDuration(eventName, fallbackDur)
  local ok, dur = pcall(function()
    local audioExt = getAudioSystemExt()
    if audioExt and audioExt.Duration then
      return audioExt:Duration(CName.new(eventName))
    end
    return -1.0
  end)
  if ok and type(dur) == "number" and dur > 0.5 then
    return dur
  end
  return fallbackDur or 5.0
end

local function playVoiceEvent(player, eventName)
  local usedExt = false
  local ok, err = pcall(function()
    local audioExt = getAudioSystemExt()
    if not audioExt then return end
    local ext = newAudiowareObject("Audioware.AudioSettingsExt", "AudioSettingsExt")
    if not ext then return end
    ext.volume = state.volume
    ext.affectedByTimeDilation = false
    audioExt:Play(
      CName.new(eventName),
      player:GetEntityID(),
      CName.new("Blackwall"),
      scnDialogLineType.Regular,
      ext
    )
    usedExt = true
  end)

  if usedExt then
    return true
  end
  if not ok then
    log("AudioSystemExt voice fallback reason: " .. tostring(err))
  end

  local fallbackOk, fallbackErr = pcall(function()
    local audioSystem = GameInstance.GetAudioSystem()
    if not audioSystem then error("AudioSystem unavailable") end
    audioSystem:Play(CName.new(eventName), player:GetEntityID(), CName.new("Blackwall"))
  end)
  if not fallbackOk then
    log("voice fallback failed for " .. tostring(eventName) .. ": " .. tostring(fallbackErr))
  end
  return fallbackOk
end

local function queueSoundOnEntity(entity, soundName)
  if not isDefined(entity) or not soundName then return false end
  local ok = pcall(function()
    local soundEvent = SoundPlayEvent.new()
    soundEvent.soundName = CName.new(soundName)
    entity:QueueEvent(soundEvent)
  end)
  return ok
end

function BlackwallVoice.Configure(opts)
  if not opts then return end
  if opts.enabled ~= nil then state.enabled = opts.enabled == true end
  if opts.volume ~= nil then state.volume = tonumber(opts.volume) or 2.2 end
  if opts.cyberdeckEnabled ~= nil then state.cyberdeckEnabled = opts.cyberdeckEnabled == true end
  if opts.anyQuickhackEnabled ~= nil then state.anyQuickhackEnabled = opts.anyQuickhackEnabled == true end
  if opts.anyQuickhackPoolMode ~= nil then state.anyQuickhackPoolMode = tonumber(opts.anyQuickhackPoolMode) or 1 end
  if opts.erebusEnabled ~= nil then state.erebusEnabled = opts.erebusEnabled == true end
  if opts.boostSfx ~= nil then state.boostSfx = opts.boostSfx == true end
  if opts.cooldownSeconds ~= nil then state.cooldownSeconds = tonumber(opts.cooldownSeconds) or 12.0 end
  if opts.logFn ~= nil then state.logFn = opts.logFn end
end

-- Must be called from onUpdate(delta) ONLY while gameplay is not paused
function BlackwallVoice.Update(delta)
  if type(delta) ~= "number" or delta <= 0 then return end
  -- Clamp huge lag spikes to prevent jumping past active voice duration
  if delta > 0.25 then delta = 0.25 end
  state.activeTime = state.activeTime + delta
  if state.activeEventName and state.activeTime >= state.busyUntil then
    state.activeEventName = nil
    state.activeContext = nil
    state.activeEntityId = nil
  end
end

-- Called when any vanilla subtitle/dialog line starts (e.g., vanilla Canto/Erebus, V, Johnny, NPCs)
function BlackwallVoice.NotifyExternalDialog(durationSeconds, speakerName)
  local speaker = speakerName and tostring(speakerName) or ""
  if speaker == "Blackwall"
    and state.activeEventName ~= nil
    and (state.activeTime - state.lastAmbientPlayAt) < 1.5
  then
    return
  end

  local dur = tonumber(durationSeconds) or 3.5
  if dur < 2.5 then dur = 2.5 end
  if dur > 18.0 then dur = 18.0 end

  local untilTime = state.activeTime + dur + 1.0
  if untilTime > state.externalDialogUntil then
    state.externalDialogUntil = untilTime
  end

  -- Cancel any queued ambient Cyberdeck/Erebus line so we never overlap vanilla dialogue
  cancelPendingAmbient()

  -- If an ambient custom line is currently playing when vanilla dialogue/Canto/Erebus starts, yield immediately
  if state.activeEventName
    and state.activeContext ~= "downlink"
    and state.activeContext ~= "overclock"
    and state.activeTime < state.busyUntil
  then
    log("yielding ambient voice to external dialog (speaker=" .. speaker .. ")")
    stopActiveVoice(0.15)
  end
end

local BLACKWALL_DECK_TDBIDS = {
  "Items.SongsDeck",
  "Items.HauntedCyberdeck",
  "Items.HauntedCyberdeck_Rare",
  "Items.HauntedCyberdeck_RarePlus",
  "Items.HauntedCyberdeck_Epic",
  "Items.HauntedCyberdeck_EpicPlus",
  "Items.HauntedCyberdeck_Legendary",
  "Items.HauntedCyberdeck_LegendaryPlus",
  "Items.HauntedCyberdeck_LegendaryPlusPlus",
  "Items.CantoMk7_LegendaryPlusPlus",
}

local EREBUS_TDBIDS = {
  "Items.Preset_Borg4a_HauntedGun",
  "Items.Common_Borg4a_HauntedGun",
  "Items.Uncommon_Borg4a_HauntedGun",
  "Items.Rare_Borg4a_HauntedGun",
  "Items.Epic_Borg4a_HauntedGun",
  "Items.Legendary_Borg4a_HauntedGun",
}

local BLACKWALL_STATUS_TDBIDS = {
  "BaseStatusEffect.SoMi_Q306_BlackwallHackUpload",
  "BaseStatusEffect.SoMi_Q306_BlackwallHackQuestForceKill",
  "BaseStatusEffect.HauntedBlackwallHackForceKill",
  "BaseStatusEffect.HauntedKill",
  "BaseStatusEffect.BlackWallUploadActive",
  "BaseStatusEffect.BaseBlackWallHackEffect",
  "BaseStatusEffect.BaseBlackWallHackEffect_Trigger_Multi",
  "BaseStatusEffect.CyberwareMalfunctionBlackwall",
}

local cachedDeckIds = nil
local cachedErebusIds = nil
local cachedStatusIds = nil

local function buildTdbidCache(names)
  local list = {}
  for _, name in ipairs(names) do
    local ok, id = pcall(function() return TweakDBID.new(name) end)
    if ok and id then
      table.insert(list, id)
    end
  end
  return list
end

local function matchesAnyTdbid(tdbid, cache)
  if not tdbid or not cache then return false end
  for _, target in ipairs(cache) do
    if tdbid == target or (tdbid.hash == target.hash and tdbid.length == target.length) then
      return true
    end
  end
  return false
end

function BlackwallVoice.IsBlackwallStatusEffect(staticData)
  if not staticData then return false end
  local ok, matched = pcall(function()
    local gplTags = staticData:GameplayTags()
    if gplTags then
      for _, tag in ipairs(gplTags) do
        local tagName = Game.NameToString(tag)
        if tagName == "BlackWallHack" or tagName == "HauntedKill" then
          return true
        end
      end
    end
    local id = staticData:GetID()
    if id then
      if not cachedStatusIds then
        cachedStatusIds = buildTdbidCache(BLACKWALL_STATUS_TDBIDS)
      end
      if matchesAnyTdbid(id, cachedStatusIds) then
        return true
      end
      local val = id.value
      if type(val) == "string" and val ~= "" then
        local lower = string.lower(val)
        if string.find(lower, "blackwall", 1, true) or string.find(lower, "haunted", 1, true) then
          return true
        end
      end
    end
    return false
  end)
  return ok and matched or false
end

function BlackwallVoice.IsErebusWeapon(weapon)
  if not isDefined(weapon) then return false end
  local ok, matched = pcall(function()
    if weapon.WeaponHasTag and weapon:WeaponHasTag(CName.new("Haunted_Gun")) then
      return true
    end
    local itemData = weapon.GetItemData and weapon:GetItemData() or nil
    if itemData and itemData.HasTag and itemData:HasTag(CName.new("Haunted_Gun")) then
      return true
    end
    if itemData and itemData.GetID then
      local tdbid = itemData:GetID():GetTDBID()
      if not cachedErebusIds then
        cachedErebusIds = buildTdbidCache(EREBUS_TDBIDS)
      end
      if matchesAnyTdbid(tdbid, cachedErebusIds) then
        return true
      end
      local val = tdbid and tdbid.value or nil
      if type(val) == "string" and string.find(val, "HauntedGun", 1, true) then
        return true
      end
    end
    return false
  end)
  return ok and matched or false
end

function BlackwallVoice.PlayerHoldingErebus()
  local ok, holding = pcall(function()
    local player = Game.GetPlayer()
    if not isDefined(player) then return false end
    local weapon = GameObject.GetActiveWeapon(player)
    return BlackwallVoice.IsErebusWeapon(weapon)
  end)
  return ok and holding or false
end

function BlackwallVoice.HasBlackwallCyberdeck()
  local ok, found = pcall(function()
    local player = Game.GetPlayer()
    if not isDefined(player) then return false end
    local eq = player:GetEquipmentSystem()
    if not eq then return false end
    if not cachedDeckIds then
      cachedDeckIds = buildTdbidCache(BLACKWALL_DECK_TDBIDS)
    end
    for slot = 0, 2 do
      local item = eq:GetItemInEquipSlot(player, gamedataEquipmentArea.SystemReplacementCW, slot)
      if item then
        local tdbid = item:GetTDBID()
        if matchesAnyTdbid(tdbid, cachedDeckIds) then
          return true
        end
        local val = tdbid and tdbid.value or nil
        if type(val) == "string" and val ~= "" then
          if string.find(val, "HauntedCyberdeck", 1, true)
            or string.find(val, "SongsDeck", 1, true)
            or string.find(val, "Canto", 1, true)
          then
            return true
          end
        end
        local rec = TweakDB:GetRecord(tdbid)
        if rec then
          for _, tag in ipairs(rec:Tags()) do
            local tagStr = Game.NameToString(tag)
            if tagStr == "BlackwallInterface" or tagStr == "HauntedCyberdeck" then
              return true
            end
          end
        end
      end
    end
    return false
  end)
  return ok and found or false
end

function BlackwallVoice.IsBusy()
  return state.activeTime < state.busyUntil or state.activeTime < state.externalDialogUntil
end

function BlackwallVoice.Play(context, ignoreCooldown)
  if not state.enabled then return false end

  if (context == "cyberdeck" or context == "overclock") and not state.cyberdeckEnabled then
    return false
  end
  if context == "quickhack_any" and (not state.cyberdeckEnabled or not state.anyQuickhackEnabled) then
    return false
  end
  if (context == "erebus" or context == "erebus_reload") and not state.erebusEnabled then
    return false
  end

  local t = state.activeTime

  -- Never overlap another Blackwall voice line
  if t < state.busyUntil then
    return false
  end

  -- Never talk over active vanilla dialogue (Canto, Erebus, V, Johnny, NPCs)
  if t < state.externalDialogUntil then
    return false
  end

  if not ignoreCooldown then
    if (t - state.lastAmbientPlayAt) < state.cooldownSeconds then
      return false
    end
  end

  local player = Game.GetPlayer()
  if not isDefined(player) then return false end

  -- Cancel any queued ambient line before playing an immediate line
  cancelPendingAmbient()

  -- Belt-and-suspenders: stop any residual custom voice event before starting the new one
  if state.activeEventName then
    stopActiveVoice(0.08)
  end

  local id = pickLineId(context)
  if not id then return false end
  local entry = LINES[id]
  if not entry then return false end

  if playVoiceEvent(player, entry.event) then
    local actualDur = getActualDuration(entry.event, entry.dur)
    state.activeEventName = entry.event
    state.activeContext = context
    state.activeEntityId = player:GetEntityID()
    state.busyUntil = t + actualDur + 1.0
    state.lastAmbientPlayAt = t
    log("played " .. entry.event .. " (" .. tostring(context)
      .. ", dur=" .. string.format("%.2f", actualDur)
      .. "s, vol=" .. tostring(state.volume) .. ")")
    return true
  end
  return false
end

-- Debounced ambient trigger with a 0.45s grace window so vanilla Canto/Erebus lines
-- (which fire slightly after kill/hack/reload via q305 quest facts) take priority without overlap.
function BlackwallVoice.ScheduleAmbient(context, delaySeconds)
  if not state.enabled then return false end
  if context == "cyberdeck" and not state.cyberdeckEnabled then return false end
  if context == "quickhack_any" and (not state.cyberdeckEnabled or not state.anyQuickhackEnabled) then return false end
  if (context == "erebus" or context == "erebus_reload") and not state.erebusEnabled then return false end

  if BlackwallVoice.IsBusy() then return false end
  if (state.activeTime - state.lastAmbientPlayAt) < state.cooldownSeconds then
    return false
  end
  if state.pendingTimer then
    -- Already have a pending ambient line queued; avoid stacking multiple timers
    return false
  end

  state.pendingContext = context
  state.pendingTimer = Cron.After(delaySeconds or 0.45, function()
    local ctx = state.pendingContext
    state.pendingTimer = nil
    state.pendingContext = nil
    if ctx then
      BlackwallVoice.Play(ctx, false)
    end
  end, true)
  return true
end

-- Reinforce vanilla Blackwall screams & death impacts so they punch cleanly over custom music
function BlackwallVoice.ReinforceBlackwallScreamSFX(target, style)
  if not state.boostSfx then return end
  local t = state.activeTime
  local throttle = (style == "downlink_start") and 0.4 or 1.4
  if (t - state.lastScreamBoostAt) < throttle then
    return
  end
  local player = Game.GetPlayer()
  if not isDefined(player) then return end

  state.lastScreamBoostAt = t
  if style == "downlink_start" then
    queueSoundOnEntity(player, "vfx_blackwall_glitch_start")
  elseif style == "upload_wave" then
    queueSoundOnEntity(player, "vfx_blackwall_hack_npc_death")
    queueSoundOnEntity(player, "w_expl_blackwall_npc_death_gameplay")
  elseif style == "quickhack" or style == "erebus_kill" then
    queueSoundOnEntity(player, "vfx_blackwall_hack_npc_death")
    if isDefined(target) and not target:IsPlayer() then
      queueSoundOnEntity(target, "w_expl_blackwall_npc_death_gameplay")
    end
  end
  log("reinforced Blackwall SFX (" .. tostring(style) .. ")")
end

function BlackwallVoice.Reset()
  cancelPendingAmbient()
  stopActiveVoice(0.05)
  state.busyUntil = state.activeTime
  state.externalDialogUntil = state.activeTime
  state.lastAmbientPlayAt = state.activeTime - state.cooldownSeconds
  state.lastScreamBoostAt = state.activeTime - 5.0
end

return BlackwallVoice
