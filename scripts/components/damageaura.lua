local DamageAura = Class(function(self, inst)
    self.inst = inst

    self.radius = 5
    self.damage = 10
    self.interval = 1

    self.task = nil
end)


function DamageAura:Start()

    if self.task ~= nil then
        return
    end

    self.task = self.inst:DoPeriodicTask(
        self.interval,
        function()
            self:DoDamage()
        end
    )
end


function DamageAura:Stop()

    if self.task ~= nil then
        self.task:Cancel()
        self.task = nil
    end

end


function DamageAura:DoDamage()

    local x,y,z = self.inst.Transform:GetWorldPosition()

    local ents = TheSim:FindEntities(
        x,
        y,
        z,
        self.radius,
        {"_combat"}
    )


    for _,ent in ipairs(ents) do

        if ent ~= self.inst
        and ent.components.health
        and not ent.components.health:IsDead()
        then

            ent.components.combat:GetAttacked(
                self.inst,
                self.damage
            )

        end
    end
end


return DamageAura