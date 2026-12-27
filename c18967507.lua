--鎧獄竜－サイバー・ダークネス・ドラゴン
-- 效果：
-- 「电子暗黑」效果怪兽×5
-- 这张卡用融合召唤才能从额外卡组特殊召唤。
-- ①：这张卡特殊召唤成功的场合才能发动。从自己墓地选1只龙族怪兽或者机械族怪兽当作装备卡使用给这张卡装备。
-- ②：这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力数值。
-- ③：对方把魔法·陷阱·怪兽的效果发动时，把自己场上1张装备卡送去墓地才能发动。那个发动无效并破坏。
function c18967507.initial_effect(c)
	c:EnableReviveLimit()
	-- 「电子暗黑」效果怪兽×5（定义融合召唤手续：需要5只满足 matfilter 条件的怪兽）。
	aux.AddFusionProcFunRep(c,c18967507.matfilter,5,true)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c18967507.splimit)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合才能发动。从自己墓地选1只龙族怪兽或者机械族怪兽当作装备卡使用给这张卡装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(18967507,0))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(c18967507.eqtg)
	e2:SetOperation(c18967507.eqop)
	c:RegisterEffect(e2)
	-- ③：对方把魔法·陷阱·怪兽的效果发动时，把自己场上1张装备卡送去墓地才能发动。那个发动无效并破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(18967507,1))
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c18967507.negcon)
	e3:SetCost(c18967507.negcost)
	e3:SetTarget(c18967507.negtg)
	e3:SetOperation(c18967507.negop)
	c:RegisterEffect(e3)
end
-- 定义融合素材过滤函数：要求是「电子暗黑」字段的效果怪兽。（注：第39行 IsType 应改用 IsFusionType，详见该行诊断说明）
function c18967507.matfilter(c)
	-- 检查怪兽是否为效果怪兽且融合字段属于「电子暗黑」(0x4093)。（真实缺陷 YGO318：融合召唤手续中使用了通用谓词 c:IsType(TYPE_EFFECT) 而非素材专用接口 c:IsFusionType(TYPE_EFFECT)；经查 ocgcore libcard.cpp，IsFusionType 会读取 get_fusion_type()，在存在变更/追加融合素材类型的效果下 IsType 可能误判，应改用 IsFusionType(TYPE_EFFECT)）
	return c:IsType(TYPE_EFFECT) and c:IsFusionSetCard(0x4093)
end
-- 定义特殊召唤限制函数：位于额外卡组时只能以融合召唤方式特殊召唤。
function c18967507.splimit(e,se,sp,st)
	-- 返回当前不在额外卡组，或本次特殊召唤属于融合召唤。
	return not e:GetHandler():IsLocation(LOCATION_EXTRA) or aux.fuslimit(e,se,sp,st)
end
-- 定义装备对象过滤函数：龙族或机械族怪兽，且满足场上唯一性检查且非禁止卡。
function c18967507.eqfilter(c,tp)
	return c:IsRace(RACE_DRAGON+RACE_MACHINE) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
end
-- 发动时目标处理函数：若受「电子暗黑世界」(64753988)影响则也可检索对方墓地，检查魔陷区是否有空位且墓地存在符合条件的怪兽。
function c18967507.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【电子暗黑世界】(64753988)的效果是否生效中。若在生效中，「电子暗黑」怪兽的召唤·特殊召唤成功时发动的自身的效果让自己从自己墓地把怪兽装备的场合，也能作为代替从对方墓地装备。
	local loc=Duel.IsPlayerAffectedByEffect(tp,64753988) and LOCATION_GRAVE or 0
	-- 检查自己魔法与陷阱区域是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查墓地（受电子暗黑世界影响时含对方墓地）是否存在至少1只符合 eqfilter 条件的怪兽。
		and Duel.IsExistingMatchingCard(c18967507.eqfilter,tp,LOCATION_GRAVE,loc,1,nil,tp) end
	-- 设置当前连锁涉及离开墓地的操作信息。（真实缺陷 YGO384：第6参数误写为 0 而非 LOCATION_GRAVE；经查全库王家长眠之谷 c47355498.lua 的 discheck 严格校验第6参数 v==LOCATION_GRAVE and ct>0，故此处写法对王谷判定属于死代码，发动时无法正确被王谷识别为涉及墓地，仅靠 eqop 内 NecroValleyFilter 兜底；应改为 LOCATION_GRAVE）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- 效果处理函数：在魔陷区有空位且自身仍表侧在场并与效果有联系时，从墓地（受电子暗黑世界影响时含对方墓地）选1只龙族或机械族怪兽装备给自己，并赋予攻击力上升效果。
function c18967507.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自己魔法与陷阱区域是否仍有空位，没有则结束处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 检测【电子暗黑世界】(64753988)的效果是否生效中。若在生效中，「电子暗黑」怪兽的召唤·特殊召唤成功时发动的自身的效果让自己从自己墓地把怪兽装备的场合，也能作为代替从对方墓地装备。
	local loc=Duel.IsPlayerAffectedByEffect(tp,64753988) and LOCATION_GRAVE or 0
	-- 向控制者发送选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 经由王谷过滤器从墓地（受电子暗黑世界影响时含对方墓地）选择1只符合条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c18967507.eqfilter),tp,LOCATION_GRAVE,loc,1,1,nil,tp)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的怪兽作为装备卡装备给这张卡，若装备失败则结束处理。
		if not Duel.Equip(tp,tc,c) then return end
		-- 当作装备卡使用给这张卡装备。（为装备卡注册 EFFECT_EQUIP_LIMIT，限定仅能装备给本卡）
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c18967507.eqlimit)
		tc:RegisterEffect(e1)
		local atk=tc:GetBaseAttack()
		if atk>0 then
			-- ②：这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力数值。（注册 EFFECT_UPDATE_ATTACK 装备效果，增加所装备怪兽原本攻击力数值）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetProperty(EFFECT_FLAG_OWNER_RELATE+EFFECT_FLAG_IGNORE_IMMUNE)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			e2:SetValue(atk)
			tc:RegisterEffect(e2)
		end
	end
end
-- 定义装备限制判断函数：只允许装备给该效果的所有者（本卡）。
function c18967507.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ③效果发动条件：本卡未处于被战斗破坏状态、发动者是对方且该连锁的发动可以被无效。
function c18967507.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自身未被战斗破坏、ep不等于tp且连锁ev满足 Duel.IsChainNegatable。
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and ep~=tp and Duel.IsChainNegatable(ev)
end
-- 定义代价过滤函数：表侧表示或已有装备对象的装备卡，且可作为代价送去墓地。
function c18967507.negfilter(c)
	return (c:IsFaceup() or c:GetEquipTarget()) and c:IsType(TYPE_EQUIP) and c:IsAbleToGraveAsCost()
end
-- ③效果发动代价函数：检查并选择自己场上1张装备卡送去墓地。
function c18967507.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1张满足 negfilter 条件的装备卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c18967507.negfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向控制者发送选择提示：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者从自己场上选择1张满足条件的装备卡。
	local g=Duel.SelectMatchingCard(tp,c18967507.negfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 将所选的装备卡作为代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ③效果目标函数：设置无效发动的操作信息；若对方发动的卡可被破坏且与该效果有联系，则追加破坏操作信息。
function c18967507.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：无效对方发动的连锁eg。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置当前连锁的操作信息：破坏对方发动的卡eg。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ③效果处理函数：无效对方连锁ev的发动，若成功且对方卡片仍与该效果有联系，则将其破坏。
function c18967507.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用 Duel.NegateActivation(ev) 使对方发动无效，并检查对方卡片是否仍与效果re有联系。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将对方发动的那张卡因效果破坏。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
