--氷結界
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：对方怪兽进行战斗的攻击宣言时才能发动。那只对方怪兽攻击力变成0，不能把表示形式变更，效果无效化。
-- ②：把墓地的这张卡除外才能发动。从卡组把1只5星以上的水属性怪兽送去墓地。那之后，可以从自己墓地选1只水属性怪兽加入手卡。这个效果的发动后，直到下次的自己回合的结束时自己不是水属性怪兽不能特殊召唤。
function c34293667.initial_effect(c)
	-- 对应效果原文：「①：对方怪兽进行战斗的攻击宣言时才能发动。那只对方怪兽攻击力变成0，不能把表示形式变更，效果无效化。」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetTarget(c34293667.target)
	e1:SetOperation(c34293667.activate)
	c:RegisterEffect(e1)
	-- 对应效果原文：「②：把墓地的这张卡除外才能发动。从卡组把1只5星以上的水属性怪兽送去墓地。那之后，可以从自己墓地选1只水属性怪兽加入手卡。这个效果的发动后，直到下次的自己回合的结束时自己不是水属性怪兽不能特殊召唤。」（另含「这个卡名的②的效果1回合只能使用1次。」的次数限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(34293667,0))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,34293667)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	-- 设置②效果的发动代价：把墓地中的这张卡除外（使用通用aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c34293667.tgtg)
	e2:SetOperation(c34293667.tgop)
	c:RegisterEffect(e2)
end
-- ①效果的目标检查函数：取得正处于战斗中的对方怪兽，要求其存在、与战斗关联且为表侧表示
function c34293667.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方玩家当前正处于战斗中的怪兽
	local tc=Duel.GetBattleMonster(1-tp)
	if chk==0 then return tc and tc:IsRelateToBattle() and tc:IsFaceup() end
end
-- ①效果的处理函数：确认对方战斗怪兽仍有效后，无效其相关连锁，并对其施加攻击力变0、不能变更表示形式、效果无效化四个持续至离场/里侧的单卡效果（注意e4存在缺少RESET_TURN_SET的缺陷）
function c34293667.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方玩家当前正处于战斗中的怪兽
	local tc=Duel.GetBattleMonster(1-tp)
	if tc and tc:IsRelateToBattle() and tc:IsFaceup() then
		-- 使与该对方怪兽相关的连锁效果无效化，并在变为里侧表示时重置
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 对应效果原文：「那只对方怪兽攻击力变成0」
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 对应效果原文：「不能把表示形式变更」
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 对应效果原文：「效果无效化。」（使怪兽的永续等场上效果无效化）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
		-- 对应效果原文：「效果无效化。」（使该怪兽发动的效果无效化，但本处e4缺少SetValue(RESET_TURN_SET)）
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		-- 【真缺陷/YGO307】`e4` (`EFFECT_DISABLE_EFFECT`) 缺少 `e4:SetValue(RESET_TURN_SET)`。据 ocgcore (`processor.cpp:2067,4115`)，由它派生的 `EFFECT_DISABLE_CHAIN` 以 `RESET_EVENT | deffect->get_value()` 作为重置标志；缺少 `RESET_TURN_SET` 会导致若该怪兽发动效果后被盖为里侧表示，其已发动效果的无效状态无法正确重置，应在e4上补写 `e4:SetValue(RESET_TURN_SET)`。
		e4:SetCode(EFFECT_DISABLE_EFFECT)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e4)
	end
end
-- 堆墓筛选函数：等级5以上、水属性、怪兽卡且可被送去墓地
function c34293667.tgfilter(c)
	return c:IsLevelAbove(5) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- ②效果的目标检查函数：确认卡组存在可送墓的5星以上水属性怪兽，并登记从卡组送墓的操作信息
function c34293667.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1只符合tgfilter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c34293667.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 回收筛选函数：水属性、怪兽卡且可加入手卡
function c34293667.thfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果的处理函数：先从卡组选1只5星以上水属性怪兽送墓，成功送入墓地后可选再从墓地选1只不受王家长眠之谷影响的自己水属性怪兽加入手卡，最后施加直到下次自己回合结束时只能特召水属性怪兽的自肃
function c34293667.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送选卡提示：「请选择要送去墓地的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组选择1只满足tgfilter的5星以上水属性怪兽
	local g=Duel.SelectMatchingCard(tp,c34293667.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将所选怪兽以效果送去墓地，并确认实际送墓成功且当前位于墓地
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)~=0 and g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 获取自己墓地中符合thfilter且不受王家长眠之谷（NecroValley）限制的怪兽组
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c34293667.thfilter),tp,LOCATION_GRAVE,0,nil)
		-- 若存在可回收怪兽，询问玩家是否从墓地选1只水属性怪兽加入手卡
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(34293667,1)) then  --"是否从墓地选1只水属性怪兽加入手卡？"
			-- 中断效果处理，使送墓与回收视为不同时处理（符合「那之后」的OCG文本时序，可能造成错时点）
			Duel.BreakEffect()
			-- 发送选卡提示：「请选择要加入手牌的卡」
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选择的1只水属性怪兽以效果加入自己手卡
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
		end
	end
	-- 对应效果原文：「这个效果的发动后，直到下次的自己回合的结束时自己不是水属性怪兽不能特殊召唤。」
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c34293667.splimit)
	-- 判定当前是否为自己回合：若在自己回合发动，自肃需持续到第2个自己的结束阶段（RESET_SELF_TURN,2）；若在对方回合发动，则持续到下一个自己的结束阶段
	if Duel.GetTurnPlayer()==tp then
		e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN,2)
	else
		e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN)
	end
	-- 在场上注册玩家级特殊召唤限制效果e1（目标为tp）
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制目标函数：禁止特殊召唤所有非水属性的怪兽
function c34293667.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsAttribute(ATTRIBUTE_WATER)
end
