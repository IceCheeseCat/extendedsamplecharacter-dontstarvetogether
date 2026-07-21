local WalkTransitionWatcher = Class(function(self, inst)
    self.inst = inst
    self.period = 0.1
    self.splash_prefab = "splash_green"
    self.splash_on_ocean_jump_landing = true
    self.enable_hop_on_ocean_entry = false
    self.enable_hop_back_to_land = false
    self.hop_heading_override = nil
    self.hop_distance_override = nil
    self.hop_back_to_land_probe_distance = 1.2
    self.hop_back_to_land_cooldown = 0.5
    self._land_hop_cooldown_timer = 0
    self._pending_ocean_landing_splash = false
    self.task = nil
    self.was_over_ocean = nil
end)

local function IsOverOcean(inst)
    if TheWorld == nil or TheWorld:HasTag("cave") then
        return false
    end
    if inst:GetCurrentPlatform() ~= nil then
        return false
    end
    local x, y, z = inst.Transform:GetWorldPosition()
    return TheWorld.Map:IsOceanTileAtPoint(x, y, z)
end

local function IsLandAhead(inst, distance)
    if TheWorld == nil or TheWorld.Map == nil then
        return false
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local heading = inst.Transform:GetRotation() * DEGREES
    local px = x + distance * math.cos(heading)
    local pz = z - distance * math.sin(heading)
    return not TheWorld.Map:IsOceanTileAtPoint(px, y, pz)
end

local function IsInJumpState(inst)
    local locomotor = inst.components.locomotor
    if locomotor ~= nil and locomotor.hopping then
        return true
    end
    return inst.sg ~= nil and inst.sg:HasStateTag("jumping")
end

function WalkTransitionWatcher:DoSplash()
	local x, y, z = self.inst.Transform:GetWorldPosition()
	local splash = SpawnPrefab(self.splash_prefab)
	if splash ~= nil then
		splash.Transform:SetPosition(x, y, z)
	end
end

function WalkTransitionWatcher:TryOceanEntryHop()
    if not self.enable_hop_on_ocean_entry then
        return false, "disabled"
    end

    local wrapper = self.inst.components.oceanhopwrapper
    if wrapper == nil then
        return false, "missing_wrapper"
    end

    return wrapper:TryStartForwardHop(self.hop_heading_override, self.hop_distance_override)
end

function WalkTransitionWatcher:TryHopBackToLand()
    -- print("[WalkTransitionWatcher] TryHopBackToLand: enter")

    local function log(...)
        -- print("[WalkTransitionWatcher] TryHopBackToLand:", ...)
    end

    log("checking enable_hop_back_to_land", self.enable_hop_back_to_land)
    if not self.enable_hop_back_to_land then
        log("return disabled")
        return false, "disabled"
    end

    log("reading oceanhopwrapper component")
    local wrapper = self.inst.components.oceanhopwrapper
    log("wrapper", wrapper)
    if wrapper == nil then
        log("return missing_wrapper")
        return false, "missing_wrapper"
    end

    log("checking wrapper hopping state")
    if wrapper:IsHopping() then
        log("return already_hopping")
        return false, "already_hopping"
    end

    log("probing land ahead", self.hop_back_to_land_probe_distance)
    local has_land_ahead = IsLandAhead(self.inst, self.hop_back_to_land_probe_distance)
    log("land ahead result", has_land_ahead)
    if not has_land_ahead then
        log("return no_land_ahead")
        return false, "no_land_ahead"
    end

    log("calling wrapper TryStartForwardHop", self.hop_heading_override, self.hop_distance_override)
    local ok, reason, hop_x, hop_z, platform = wrapper:TryStartForwardHop(self.hop_heading_override, self.hop_distance_override)
    log("wrapper result", ok, reason, hop_x, hop_z, platform)
    return ok, reason, hop_x, hop_z, platform
end

function WalkTransitionWatcher:OnTick()
    local function log(...)
        -- print("[WalkTransitionWatcher] OnTick:", ...)
    end

    if self._land_hop_cooldown_timer > 0 then
        log("cooldown before", self._land_hop_cooldown_timer)
        self._land_hop_cooldown_timer = math.max(0, self._land_hop_cooldown_timer - self.period)
        log("cooldown after", self._land_hop_cooldown_timer)
    end

    local is_over_ocean = IsOverOcean(self.inst)
    local entered_ocean = self.was_over_ocean ~= nil and is_over_ocean and not self.was_over_ocean
    log("state", "was_over_ocean", self.was_over_ocean, "is_over_ocean", is_over_ocean, "entered_ocean", entered_ocean)

    if self._pending_ocean_landing_splash then
        local in_jump = IsInJumpState(self.inst)
        log("pending ocean landing splash", "in_jump", in_jump, "is_over_ocean", is_over_ocean)
        if not in_jump and is_over_ocean then
            if self.splash_prefab ~= nil then
                log("playing queued splash on jump landing", self.splash_prefab)
                self:DoSplash()
            end
            self._pending_ocean_landing_splash = false
        end
    end

    if entered_ocean then
        log("entered_ocean true, trying ocean entry hop")
        local hopped = self:TryOceanEntryHop()
        log("ocean entry hop result", hopped)

        if self.splash_on_ocean_jump_landing and hopped then
            log("queue splash for ocean jump landing")
            self._pending_ocean_landing_splash = true
        elseif self.splash_prefab ~= nil then
            log("no hop started; splash immediately", self.splash_prefab)
            self:DoSplash()
        end
    end

    if is_over_ocean and self._land_hop_cooldown_timer <= 0 then
        log("checking hop back to land")
        local hopped, reason = self:TryHopBackToLand()
        log("hop back result", hopped, reason)
        if hopped then
            log("setting land hop cooldown", self.hop_back_to_land_cooldown)
            self._land_hop_cooldown_timer = self.hop_back_to_land_cooldown
        end
    end

    log("updating was_over_ocean", is_over_ocean)
    self.was_over_ocean = is_over_ocean
end

function WalkTransitionWatcher:Start()
    if self.task ~= nil then
        return
    end
    self._land_hop_cooldown_timer = 0
    self._pending_ocean_landing_splash = false
    self.was_over_ocean = IsOverOcean(self.inst)
    self.task = self.inst:DoPeriodicTask(self.period, function()
        self:OnTick()
    end)
end

function WalkTransitionWatcher:Stop()
    if self.task ~= nil then
        self.task:Cancel()
        self.task = nil
    end
    self._land_hop_cooldown_timer = 0
    self._pending_ocean_landing_splash = false
    self.was_over_ocean = nil
end

return WalkTransitionWatcher
