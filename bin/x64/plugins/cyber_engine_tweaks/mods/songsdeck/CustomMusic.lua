local Cron = require("External/Cron")

local CustomMusic = {}

CustomMusic.EVENT_NAME = "songsdeck_custom_music"
CustomMusic.OVERCLOCK_STATUS_EFFECT_ID = "BaseStatusEffect.Intelligence_Central_Milestone_3_Overclock_Buff"

local state = {
  enabled = true,
  volume = 0.30,
  downlinkActive = false,
  overclockActive = false,
  isPlaying = false,
  dynamicHandle = nil,
  savedVanillaMusicVolume = nil,
  overclockWatchdogTimer = nil,
  overclockBuffTDBID = nil,
  logFn = nil,
  persistBackupFn = nil,
}

local function log(msg)
  if state.logFn then
    state.logFn("[CustomMusic] " .. tostring(msg))
  end
end

local function isDefined(value)
  return value ~= nil and IsDefined(value)
end

local function emptyEntityID()
  if EntityID and EntityID.new then
    return EntityID.new()
  end
  if entEntityID and entEntityID.new then
    return entEntityID.new()
  end
  return nil
end

local function getMusicVolumeConfigVar()
  local ok, var = pcall(function()
    local ss = Game.GetSettingsSystem()
    if not ss then return nil end
    if ss:HasVar("/audio/volume", "MusicVolume") then
      return ss:GetVar("/audio/volume", "MusicVolume")
    end
    local group = ss:GetGroup("/audio/volume")
    if group and group:HasVar(CName.new("MusicVolume")) then
      return group:GetVar(CName.new("MusicVolume"))
    end
    return nil
  end)
  if ok then return var end
  return nil
end

local function muteVanillaMusicVolume()
  if state.savedVanillaMusicVolume ~= nil then return end
  local var = getMusicVolumeConfigVar()
  if not var then
    log("muteVanillaMusicVolume: MusicVolume setting var not found")
    return
  end
  local ok, current = pcall(function()
    return tonumber(var:GetValue())
  end)
  if not ok or current == nil then
    log("muteVanillaMusicVolume: failed to read MusicVolume")
    return
  end
  state.savedVanillaMusicVolume = math.floor(current + 0.5)
  if state.persistBackupFn then
    state.persistBackupFn(state.savedVanillaMusicVolume)
  end
  local setOk, setErr = pcall(function()
    var:SetValue(0)
  end)
  if setOk then
    log("muted vanilla MusicVolume (saved=" .. tostring(state.savedVanillaMusicVolume) .. ")")
  else
    log("muteVanillaMusicVolume SetValue(0) failed: " .. tostring(setErr))
  end
end

local function restoreVanillaMusicVolume(overrideValue)
  local target = overrideValue
  if target == nil then
    target = state.savedVanillaMusicVolume
  end
  if target == nil or target < 0 then
    return false
  end
  local var = getMusicVolumeConfigVar()
  if not var then
    log("restoreVanillaMusicVolume: MusicVolume setting var unavailable (will retry)")
    return false
  end
  local setOk, setErr = pcall(function()
    var:SetValue(math.floor(target + 0.5))
  end)
  if not setOk then
    log("restoreVanillaMusicVolume SetValue failed: " .. tostring(setErr))
    return false
  end
  log("restored vanilla MusicVolume to " .. tostring(target))
  state.savedVanillaMusicVolume = nil
  if state.persistBackupFn then
    state.persistBackupFn(-1)
  end
  return true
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

local function buildTrackSettingsExt()
  local ext = newAudiowareObject("Audioware.AudioSettingsExt", "AudioSettingsExt")
  if not ext then return nil end
  ext.loop = true
  ext.volume = state.volume
  ext.affectedByTimeDilation = false
  local fadeIn = newLinearTween(0.3)
  if fadeIn then
    ext.fadeIn = fadeIn
  end
  return ext
end

local function playViaDynamicEvent()
  local createdHandle = nil
  local ok, err = pcall(function()
    local player = Game.GetPlayer()
    if not isDefined(player) then return end
    local ext = buildTrackSettingsExt()
    if not ext then return end
    local dynClass = Audioware and Audioware.DynamicSoundEvent or DynamicSoundEvent
    if not dynClass or not dynClass.Create then return end
    local handle = dynClass.Create(CName.new(CustomMusic.EVENT_NAME), ext)
    if not isDefined(handle) then return end
    player:QueueEvent(handle)
    createdHandle = handle
  end)
  if createdHandle ~= nil then
    state.dynamicHandle = createdHandle
    log("started custom music via DynamicSoundEvent (volume=" .. tostring(state.volume) .. ")")
    return true
  end
  if not ok then
    log("DynamicSoundEvent fallback reason: " .. tostring(err))
  end
  return false
end

local stopCustomMusicTrack

local function playCustomMusicTrack()
  -- Guarantee no previous instance of our track can still be playing/fading in parallel
  stopCustomMusicTrack(true)
  state.dynamicHandle = nil
  if playViaDynamicEvent() then
    return true
  end
  local usedExt = false
  local ok, err = pcall(function()
    local audioExt = getAudioSystemExt()
    if not audioExt then return end
    local ext = buildTrackSettingsExt()
    if not ext then return end
    local emptyId = emptyEntityID()
    if not emptyId then return end
    audioExt:Play(CName.new(CustomMusic.EVENT_NAME), emptyId, CName.new(""), scnDialogLineType.None, ext)
    usedExt = true
  end)
  if usedExt then
    log("started custom music via AudioSystemExt (volume=" .. tostring(state.volume) .. ")")
    return true
  end
  if not ok then
    log("AudioSystemExt:Play fallback reason: " .. tostring(err))
  end
  local fallbackOk, fallbackErr = pcall(function()
    local audioSystem = Game.GetAudioSystem()
    if not audioSystem then error("AudioSystem unavailable") end
    audioSystem:Play(CName.new(CustomMusic.EVENT_NAME))
  end)
  if fallbackOk then
    log("started custom music via AudioSystem:Play fallback")
    return true
  end
  log("playCustomMusicTrack failed: " .. tostring(fallbackErr))
  return false
end

local function applyLiveVolume()
  if not state.isPlaying then return end
  if state.dynamicHandle ~= nil and isDefined(state.dynamicHandle) then
    local ok, err = pcall(function()
      local tween = newLinearTween(0.15)
      if tween then
        state.dynamicHandle:SetVolume(state.volume, tween)
      else
        state.dynamicHandle:SetVolume(state.volume)
      end
    end)
    if ok then
      log("updated live custom music volume to " .. tostring(state.volume))
    else
      log("live SetVolume failed: " .. tostring(err))
    end
  end
end

stopCustomMusicTrack = function(immediate)
  local fadeDuration = immediate and 0.05 or 1.2
  if state.dynamicHandle ~= nil then
    local handle = state.dynamicHandle
    state.dynamicHandle = nil
    local stoppedDynamic = false
    local ok, err = pcall(function()
      if isDefined(handle) then
        local fadeOut = newLinearTween(fadeDuration)
        if fadeOut then
          handle:Stop(fadeOut)
        else
          handle:Stop()
        end
        stoppedDynamic = true
      end
    end)
    if stoppedDynamic then
      log("stopped custom music via DynamicSoundEvent (immediate=" .. tostring(immediate == true) .. ")")
      return
    end
    if not ok then
      log("DynamicSoundEvent:Stop fallback reason: " .. tostring(err))
    end
  end

  local usedExt = false
  local ok, err = pcall(function()
    local audioExt = getAudioSystemExt()
    if not audioExt then return end
    local emptyId = emptyEntityID()
    if not emptyId then return end
    local fadeOut = newLinearTween(fadeDuration)
    if not fadeOut then return end
    audioExt:Stop(CName.new(CustomMusic.EVENT_NAME), emptyId, CName.new(""), fadeOut)
    usedExt = true
  end)
  if usedExt then
    log("stopped custom music via AudioSystemExt (immediate=" .. tostring(immediate == true) .. ")")
    return
  end
  if not ok then
    log("AudioSystemExt:Stop fallback reason: " .. tostring(err))
  end
  pcall(function()
    local audioSystem = Game.GetAudioSystem()
    if audioSystem then
      audioSystem:Stop(CName.new(CustomMusic.EVENT_NAME))
    end
  end)
  log("stopped custom music via AudioSystem:Stop fallback")
end

local function stopOverclockWatchdog()
  if state.overclockWatchdogTimer then
    Cron.Halt(state.overclockWatchdogTimer)
    state.overclockWatchdogTimer = nil
  end
end

local function syncState(reason, immediate)
  local shouldPlay = state.enabled and (state.downlinkActive or state.overclockActive)
  if shouldPlay and not state.isPlaying then
    muteVanillaMusicVolume()
    if playCustomMusicTrack() then
      state.isPlaying = true
      log("ON (" .. tostring(reason)
        .. " | downlink=" .. tostring(state.downlinkActive)
        .. " overclock=" .. tostring(state.overclockActive) .. ")")
    else
      restoreVanillaMusicVolume()
    end
  elseif not shouldPlay and state.isPlaying then
    stopCustomMusicTrack(immediate)
    restoreVanillaMusicVolume()
    state.isPlaying = false
    log("OFF (" .. tostring(reason) .. ")")
  elseif not shouldPlay and state.savedVanillaMusicVolume ~= nil then
    restoreVanillaMusicVolume()
  end
end

local function startOverclockWatchdog()
  stopOverclockWatchdog()
  state.overclockWatchdogTimer = Cron.Every(0.5, function()
    if not state.overclockActive then
      stopOverclockWatchdog()
      return
    end
    local player = Game.GetPlayer()
    if not isDefined(player) then
      CustomMusic.SetOverclockActive(false, "overclock_watchdog_no_player", true)
      return
    end
    local ok, stillActive = pcall(function()
      return StatusEffectSystem.ObjectHasStatusEffect(player, CustomMusic.OVERCLOCK_STATUS_EFFECT_ID)
    end)
    if ok and not stillActive then
      CustomMusic.SetOverclockActive(false, "overclock_watchdog_expired")
    end
  end, true)
end

local function isOverclockStatusEffectEvent(evt)
  if not evt or not evt.staticData then return false end
  local ok, matched = pcall(function()
    local id = evt.staticData:GetID()
    if not id then return false end
    if not state.overclockBuffTDBID then
      state.overclockBuffTDBID = TweakDBID.new(CustomMusic.OVERCLOCK_STATUS_EFFECT_ID)
    end
    return id == state.overclockBuffTDBID
      or (id.hash == state.overclockBuffTDBID.hash and id.length == state.overclockBuffTDBID.length)
  end)
  return ok and matched or false
end

function CustomMusic.Configure(opts)
  if not opts then return end
  local volumeChanged = false
  if opts.enabled ~= nil then state.enabled = opts.enabled == true end
  if opts.volume ~= nil then
    local newVol = tonumber(opts.volume) or 0.30
    if math.abs(newVol - state.volume) > 0.001 then
      volumeChanged = true
    end
    state.volume = newVol
  end
  if opts.logFn ~= nil then state.logFn = opts.logFn end
  if opts.persistBackupFn ~= nil then state.persistBackupFn = opts.persistBackupFn end
  syncState("settings_applied")
  if volumeChanged then
    applyLiveVolume()
  end
end

function CustomMusic.SetDownlinkActive(active, reason, immediate)
  state.downlinkActive = active == true
  syncState(reason or (active and "downlink_start" or "downlink_end"), immediate)
end

function CustomMusic.SetOverclockActive(active, reason, immediate)
  state.overclockActive = active == true
  if state.overclockActive then
    startOverclockWatchdog()
  else
    stopOverclockWatchdog()
  end
  syncState(reason or (active and "overclock_start" or "overclock_end"), immediate)
end

function CustomMusic.OnOverclockStatusApplied(player, evt, hasDeckFn)
  if not isDefined(player) or not player:IsPlayer() then return false end
  if not isOverclockStatusEffectEvent(evt) then return false end
  if hasDeckFn and not hasDeckFn() then return false end
  CustomMusic.SetOverclockActive(true, "overclock_applied")
  return true
end

function CustomMusic.OnOverclockStatusRemoved(player, evt)
  if not isDefined(player) or not player:IsPlayer() then return false end
  if not isOverclockStatusEffectEvent(evt) then return false end
  CustomMusic.SetOverclockActive(false, "overclock_removed")
  return true
end

function CustomMusic.SyncInitialOverclockState(hasDeckFn)
  local player = Game.GetPlayer()
  if not isDefined(player) then return end
  if hasDeckFn and not hasDeckFn() then return end
  local ok, active = pcall(function()
    return StatusEffectSystem.ObjectHasStatusEffect(player, CustomMusic.OVERCLOCK_STATUS_EFFECT_ID)
  end)
  if ok and active then
    CustomMusic.SetOverclockActive(true, "session_start_overclock_active")
  end
end

function CustomMusic.RecoverVanillaMusicVolume(backupValue)
  if backupValue ~= nil and backupValue >= 0 then
    return restoreVanillaMusicVolume(backupValue)
  end
  return false
end

function CustomMusic.Reset(reason)
  state.downlinkActive = false
  state.overclockActive = false
  stopOverclockWatchdog()
  syncState(reason or "reset", true)
end

function CustomMusic.IsPlaying()
  return state.isPlaying
end

return CustomMusic
