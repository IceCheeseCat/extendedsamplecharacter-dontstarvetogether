local assets =
{
	Asset("ANIM", "anim/spider_gland_salve.zip"),
}

local function MakeBucket(name, common_postinit, master_postinit, data, heal_amount, _assets, _prefabs)
    local bank = data ~= nil and data.bank or "bucket"
    local build = data ~= nil and data.build or "bucket"
    local anim = data ~= nil and data.anim or "idle"
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("rocks")
        inst.AnimState:SetBuild("rocks")
        inst.AnimState:PlayAnimation("f1")

        MakeInventoryFloatable(inst, "small", 0.05, 0.95)

        if common_postinit ~= nil then
            common_postinit(inst)
        end

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
		inst.components.inventoryitem.imagename = data
		inst.components.inventoryitem.atlasname = "images/"..data..".xml"

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("healer")
        inst.components.healer:SetHealthAmount(heal_amount)

        MakeHauntableLaunch(inst)

        if master_postinit ~= nil then
            master_postinit(inst)
        end

        return inst
    end

    return Prefab(name, fn, _assets, _prefabs)
end

return MakeBucket("bucket", nil, nil, "bucket", 10, assets),
	MakeBucket("bucket_x2", nil, nil, "bucket_x2", 20, assets),
	MakeBucket("bucket_x4", nil, nil, "bucket_x4", 40, assets)