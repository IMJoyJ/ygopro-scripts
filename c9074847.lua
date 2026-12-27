--大騒動
-- 效果：
-- 自己的怪兽被对方控制的卡的效果从场地回到手卡时才能发动。场上的全部怪兽回到持有者手卡。那之后，双方从手卡把回去数量的怪兽里侧守备表示特殊召唤。
function c9074847.initial_effect(c)
	-- 自己的怪兽被对方控制的卡的效果从场地回到手卡时才能发动。场上的全部怪兽回到持有者手卡。那之后，双方从手卡把回去数量的怪兽里侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetCondition(c9074847.condition)
	e1:SetTarget(c9074847.target)
	e1:SetOperation(c9074847.operation)
	c:RegisterEffect(e1)
end
-- 定义发动条件过滤函数：筛选之前位于自己怪兽区域的自己控制的怪兽。
function c9074847.confilter(c,tp)
	return c:IsControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
end
-- 定义发动条件函数：确认事件原因玩家是对方且事件群组中存在从自己怪兽区回到手卡的自己怪兽。
function c9074847.condition(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and eg:IsExists(c9074847.confilter,1,nil,tp)
end
-- 定义弹手计数过滤函数：筛选实际回到了指定玩家手卡的怪兽。
function c9074847.thfilter(c,tp)
	return c:IsLocation(LOCATION_HAND) and c:IsControler(tp)
end
-- 定义特殊召唤过滤函数：筛选可被以里侧守备表示特殊召唤的怪兽。
function c9074847.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 定义发动目标函数：检查双方场上是否存在至少1只可回手卡的怪兽，并声明回手卡操作信息（顺带注意未声明CATEGORY_SPECIAL_SUMMON的操作信息）。
function c9074847.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件：双方场上是否存在至少1只可以回到手卡的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 获取双方场上所有可以回到手卡的怪兽群组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置操作信息：预计将场上的可弹手怪兽全部返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- 定义结算操作函数：将双方场上所有怪兽弹回持有者手卡，中断效果后统计双方实际回到手卡的怪兽数量，并要求双方从手卡把等量怪兽里侧守备表示同时特殊召唤。
function c9074847.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取结算时双方场上所有可以回到手卡的怪兽群组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()==0 then return end
	-- 将场上的全部怪兽以效果原因返回持有者手卡。
	Duel.SendtoHand(g,nil,REASON_EFFECT)
	-- 中断当前效果，使回手卡与随后的特殊召唤视为不同时处理。
	Duel.BreakEffect()
	-- 获取上一次SendtoHand实际操作的卡片组，用于统计双方各自回到手卡的怪兽数量。
	local og=Duel.GetOperatedGroup()
	local ct1=og:FilterCount(c9074847.thfilter,nil,tp)
	local ct2=og:FilterCount(c9074847.thfilter,nil,1-tp)
	-- 向自己发出选择提示，要求选择要从手卡里侧守备表示特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡强制选择ct1只可里侧守备特殊召唤的怪兽。
	local g1=Duel.SelectMatchingCard(tp,c9074847.spfilter,tp,LOCATION_HAND,0,ct1,ct1,nil,e,tp)
	if g1:GetCount()>0 then
		local tc=g1:GetFirst()
		local cg1=Group.CreateGroup()
		-- 循环将自己选中的怪兽逐一执行SpecialSummonStep准备同时里侧守备特召。（真实缺陷[YGO383]：当ct1>=2时属于强制同时多只特殊召唤，但脚本未检查青眼精灵龙效果Duel.IsPlayerAffectedByEffect(tp,59822133)；按OCG裁定fid=18176/24150，若该效果适用则不能同时特殊召唤2只以上怪兽，此处若留场等情况下会违规同时特召多只；应在选择与特召前增加ct1>1 and Duel.IsPlayerAffectedByEffect(tp,59822133)的判定拦截）
		while tc do
			if tc:IsPublic() then cg1:AddCard(tc) end
			-- 分步将自己选中的怪兽以里侧守备表示特殊召唤到自己场上，稍后统一结算完成。
			Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
			tc=g1:GetNext()
		end
		if cg1:GetCount()>0 then
			-- 向对方确认自己选中的原本在手卡中处于公开状态的怪兽。
			Duel.ConfirmCards(1-tp,cg1)
		end
	end
	-- 向对方发出选择提示，要求选择要从手卡里侧守备表示特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从对方手卡强制选择ct2只可里侧守备特殊召唤的怪兽。
	local g2=Duel.SelectMatchingCard(1-tp,c9074847.spfilter,1-tp,LOCATION_HAND,0,ct2,ct2,nil,e,1-tp)
	if g2:GetCount()>0 then
		local tc=g2:GetFirst()
		local cg2=Group.CreateGroup()
		-- 循环将对方选中的怪兽逐一执行SpecialSummonStep准备同时里侧守备特召。（真实缺陷[YGO383]：当ct2>=2时属于强制同时多只特殊召唤，但脚本未检查青眼精灵龙效果Duel.IsPlayerAffectedByEffect(1-tp,59822133)；按OCG裁定fid=18176/24150，若该效果适用则不能同时特殊召唤2只以上怪兽，此处未作限制会违规同时特召多只；应在选择与特召前增加ct2>1 and Duel.IsPlayerAffectedByEffect(1-tp,59822133)的判定拦截）
		while tc do
			if tc:IsPublic() then cg2:AddCard(tc) end
			-- 分步将对方选中的怪兽以里侧守备表示特殊召唤到对方场上，稍后统一结算完成。
			Duel.SpecialSummonStep(tc,0,1-tp,1-tp,false,false,POS_FACEDOWN_DEFENSE)
			tc=g2:GetNext()
		end
		if cg2:GetCount()>0 then
			-- 向自己确认对方选中的原本在手卡中处于公开状态的怪兽。
			Duel.ConfirmCards(tp,cg2)
		end
	end
	-- 完成之前所有通过SpecialSummonStep发起的同时特殊召唤。
	Duel.SpecialSummonComplete()
end
