local OceanHopWrapper = Class(function(self, inst)
    self.inst = inst
    self.enabled = true
    self.allow_unscanned_hop_fallback = true
    self.override_hop_distance = nil
    self.last_hop_result = nil

    inst:ListenForEvent("onhop", function()
        self.last_hop_result = "started"
    end)

    inst:ListenForEvent("done_embark_movement", function()
        self.last_hop_result = "movement_done"
    end)
end)

local function GetForwardPoint(inst, heading, distance)
    local x, y, z = inst.Transform:GetWorldPosition()
    return x + distance * math.cos(heading), y, z - distance * math.sin(heading)
end

local function IsInJumpState(inst, locomotor)
    if locomotor ~= nil and locomotor.hopping then
        return true
    end
    return inst.sg ~= nil and inst.sg:HasStateTag("jumping")
end

local function GetNearestPlatformInDirectionCompat(inst, heading, hop_distance)
    local world = TheWorld
    if world == nil or world.Map == nil then
        return nil, nil, nil
    end

    local x, _, z = inst.Transform:GetWorldPosition()
    local dir_x, dir_z = math.cos(heading), -math.sin(heading)
    return world.Map:GetNearestPlatformInDirection(x, z, dir_x, dir_z, hop_distance)
end

function OceanHopWrapper:SetEnabled(enabled)
    self.enabled = enabled == true
end

function OceanHopWrapper:SetOverrideHopDistance(distance)
    if distance ~= nil and distance > 0 then
        self.override_hop_distance = distance
    else
        self.override_hop_distance = nil
    end
end

function OceanHopWrapper:GetResolvedHopDistance()
    local locomotor = self.inst.components.locomotor
    if locomotor == nil then
        return nil
    end

    local hop_distance = self.override_hop_distance or locomotor:GetHopDistance()
    local current_platform = self.inst:GetCurrentPlatform()
    if current_platform ~= nil and current_platform.components.walkableplatform ~= nil then
        local max_hop_distance = current_platform.components.walkableplatform.max_hop_distance
        if max_hop_distance ~= nil and max_hop_distance > 0 then
            hop_distance = math.min(hop_distance, max_hop_distance)
        end
    end

    return hop_distance
end

function OceanHopWrapper:TryStartForwardHop(heading, hop_distance)
    -- print("[OceanHopWrapper] TryStartForwardHop: enter", heading, hop_distance)

    local function log(...)
        -- print("[OceanHopWrapper] TryStartForwardHop:", ...)
    end

    log("checking enabled", self.enabled)
    if not self.enabled then
        log("return disabled")
        return false, "disabled"
    end

    log("reading components")
    local locomotor = self.inst.components.locomotor
    local embarker = self.inst.components.embarker
    log("components", locomotor, embarker)
    if locomotor == nil or embarker == nil then
        log("return missing_components")
        return false, "missing_components"
    end

    log("checking jump state")
    if IsInJumpState(self.inst, locomotor) then
        log("return already_jumping")
        return false, "already_jumping"
    end

    log("resolving heading")
    local resolved_heading = heading
    if resolved_heading == nil then
        log("heading nil, using rotation")
        resolved_heading = self.inst.Transform:GetRotation() * DEGREES
    end
    log("resolved_heading", resolved_heading)

    log("resolving distance")
    local distance = hop_distance
    if distance == nil then
        log("distance nil, calling GetResolvedHopDistance")
        distance = self:GetResolvedHopDistance()
    end
    log("resolved distance", distance)
    if distance == nil then
        log("return no_hop_distance")
        return false, "no_hop_distance"
    end

    log("getting current platform")
    local my_platform = self.inst:GetCurrentPlatform()
    log("my_platform", my_platform)

    log("finding nearest platform in direction")
    local target_platform, target_x, target_z = GetNearestPlatformInDirectionCompat(self.inst, resolved_heading, distance)
	log("nearest result", target_platform, target_x, target_z)

    log("validating destination platform if present")
    if target_platform ~= nil and locomotor.IsValidDestinationPlatform ~= nil and not locomotor:IsValidDestinationPlatform(my_platform, target_platform) then
        log("target platform invalid, clearing target")
        target_platform = nil
    end
    log("target platform after validation", target_platform)

    log("building test point")
    local test_x, test_y, test_z
    if target_platform ~= nil then
        log("using platform target point")
        test_x, test_y, test_z = target_x, 0, target_z
    else
        log("using forward fallback point")
        test_x, test_y, test_z = GetForwardPoint(self.inst, resolved_heading, distance)
    end
    log("test point", test_x, test_y, test_z)

    log("calling ScanForPlatform")
    local can_hop, hop_x, hop_z, found_platform = locomotor:ScanForPlatform(my_platform, test_x, test_z, distance)
    log("scan result", can_hop, hop_x, hop_z, found_platform)
	if not can_hop then
        if self.allow_unscanned_hop_fallback and target_platform == nil then
            log("scan failed with no platform target, using fallback StartHopping", test_x, test_z)
            locomotor:StartHopping(test_x, test_z, nil)
            self.last_hop_result = "fallback_water_target"
            log("return fallback success", self.last_hop_result, test_x, test_z)
            return true, self.last_hop_result, test_x, test_z, nil
        end

        log("setting last_hop_result scan_failed")
        self.last_hop_result = "scan_failed"
        log("return scan_failed")
        return false, "scan_failed"
    end

    log("starting hop")
    locomotor:StartHopping(hop_x, hop_z, found_platform)
    log("updating last_hop_result by platform presence")
    self.last_hop_result = found_platform ~= nil and "platform_target" or "water_target"
    log("return success", self.last_hop_result, hop_x, hop_z, found_platform)

    return true, self.last_hop_result, hop_x, hop_z, found_platform
end

function OceanHopWrapper:TryStartHopToPoint(target_x, target_z)
    if not self.enabled then
        return false, "disabled"
    end

    local locomotor = self.inst.components.locomotor
    local embarker = self.inst.components.embarker
    if locomotor == nil or embarker == nil then
        return false, "missing_components"
    end

    if target_x == nil or target_z == nil then
        return false, "invalid_target"
    end

    if IsInJumpState(self.inst, locomotor) then
        return false, "already_jumping"
    end

    local my_platform = self.inst:GetCurrentPlatform()
    local hop_distance = self:GetResolvedHopDistance()
    if hop_distance == nil then
        return false, "no_hop_distance"
    end

    local can_hop, hop_x, hop_z, found_platform = locomotor:ScanForPlatform(my_platform, target_x, target_z, hop_distance)
    if not can_hop then
        self.last_hop_result = "scan_failed"
        return false, "scan_failed"
    end

    locomotor:StartHopping(hop_x, hop_z, found_platform)
    self.last_hop_result = found_platform ~= nil and "platform_target" or "water_target"

    return true, self.last_hop_result, hop_x, hop_z, found_platform
end

function OceanHopWrapper:IsHopping()
    local locomotor = self.inst.components.locomotor
    return locomotor ~= nil and locomotor.hopping == true
end

return OceanHopWrapper