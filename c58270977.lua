--マジスタリー・アルケミスト
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从自己墓地以及自己场上的表侧表示怪兽之中把4只「英雄」怪兽除外，以自己墓地1只「英雄」怪兽为对象才能发动。那只怪兽无视召唤条件特殊召唤。把「地」「水」「炎」「风」的全部属性除外发动的场合，这个效果特殊召唤的怪兽的原本攻击力变成2倍，对方场上的全部表侧表示的卡的效果无效化。
function c58270977.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从自己墓地以及自己场上的表侧表示怪兽之中把4只「英雄」怪兽除外，以自己墓地1只「英雄」怪兽为对象才能发动。那只怪兽无视召唤条件特殊召唤。把「地」「水」「炎」「风」的全部属性除外发动的场合，这个效果特殊召唤的怪兽的原本攻击力变成2倍，对方场上的全部表侧表示的卡的效果无效化。（缺陷：第70行e3缺少SetValue(RESET_TURN_SET)）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,58270977+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c58270977.cost)
	e1:SetTarget(c58270977.target)
	e1:SetOperation(c58270977.activate)
	c:RegisterEffect(e1)
end
-- 代价过滤函数：筛选自己场上表侧表示或墓地中、可作为代价除外的「英雄」怪兽
function c58270977.cfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsSetCard(0x8) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- 苏生过滤函数：筛选墓地中可被本效果无视召唤条件特殊召唤的「英雄」怪兽
function c58270977.spfilter(c,e,tp)
	return c:IsSetCard(0x8) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- 子集校验函数：确认选定作为代价除外的4只怪兽g离开后，墓地仍至少有1只可特召对象且自己怪兽区有空位
function c58270977.fselect(g,e,tp)
	-- 检查排除g后墓地是否仍存在1只可作为对象的「英雄」怪兽，且假设g离场后自己怪兽区空位大于0
	return Duel.IsExistingTarget(c58270977.spfilter,tp,LOCATION_GRAVE,0,1,g,e,tp) and Duel.GetMZoneCount(tp,g)>0
end
-- 发动代价函数：从自己场上表侧怪兽与墓地中挑选并除外4只「英雄」怪兽，并记录是否同时包含地、水、炎、风四种属性
function c58270977.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己怪兽区与墓地中所有满足代价条件的「英雄」怪兽
	local g=Duel.GetMatchingGroup(c58270977.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	if chk==0 then return g:CheckSubGroup(c58270977.fselect,4,4,e,tp) end
	-- 向自己玩家发送「请选择要除外的卡」的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local sg=g:SelectSubGroup(tp,c58270977.fselect,false,4,4,e,tp)
	local b1=sg:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_EARTH)
	local b2=sg:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WATER)
	local b3=sg:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_FIRE)
	local b4=sg:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WIND)
	if b1 and b2 and b3 and b4 then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
	-- 将选中的4只「英雄」怪兽以表侧表示作为代价除外
	Duel.Remove(sg,POS_FACEUP,REASON_COST)
end
-- 发动目标函数：以自己墓地1只可无视召唤条件特殊召唤的「英雄」怪兽为对象，并登记CATEGORY_SPECIAL_SUMMON操作信息
function c58270977.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c58270977.spfilter(chkc,e,tp) end
	-- 发动检测：确认自己墓地存在至少1只符合条件的「英雄」怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c58270977.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家发送「请选择要特殊召唤的卡」的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的「英雄」怪兽设为连锁对象
	local g=Duel.SelectTarget(tp,c58270977.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，预计特殊召唤对象怪兽g
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数：无视召唤条件特召对象怪兽，若代价除外了地水炎风全部属性，则将其原本攻击力变为2倍并无效对方场上所有表侧表示的卡（缺陷：e3缺少SetValue(RESET_TURN_SET)）
function c58270977.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地「英雄」怪兽对象
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与效果相关、以SpecialSummonStep成功无视召唤条件特召，且代价标记为全四属性（label==1），则进入追加强化与全场无效处理
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) and e:GetLabel()==1 then
		local batk=tc:GetBaseAttack()
		-- 这个效果特殊召唤的怪兽的原本攻击力变成2倍
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_BASE_ATTACK)
		e1:SetValue(batk*2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 获取对方场上全部表侧表示的卡
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
		local gc=g:GetFirst()
		while gc do
			-- 对方场上的全部表侧表示的卡的效果无效化（付与EFFECT_DISABLE）
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			gc:RegisterEffect(e2)
			-- 对方场上的全部表侧表示的卡的效果无效化（付与EFFECT_DISABLE_EFFECT，但缺少SetValue(RESET_TURN_SET)）
			local e3=Effect.CreateEffect(e:GetHandler())
			e3:SetType(EFFECT_TYPE_SINGLE)
			-- 【真实缺陷/YGO307】单卡无效化效果e3（EFFECT_DISABLE_EFFECT）缺少e3:SetValue(RESET_TURN_SET)；ocgcore（processor.cpp:2068、4115）会读取deffect->get_value()写入派生EFFECT_DISABLE_CHAIN的reset_flag，缺失时为0，导致被无效的怪兽若在自身效果结算前变为里侧表示，其已发动效果的无效状态可能无法正确重置，应补充e3:SetValue(RESET_TURN_SET)
			e3:SetCode(EFFECT_DISABLE_EFFECT)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			gc:RegisterEffect(e3)
			gc=g:GetNext()
		end
	end
	-- 结束分解特殊召唤流程，正式完成怪兽的特殊召唤
	Duel.SpecialSummonComplete()
end
