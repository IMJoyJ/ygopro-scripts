--幻惑の綺羅星
local s,id,o=GetID()
-- 卡片初始化函数，注册召唤·特召时从卡组特召幻想魔族怪兽的诱发效果、双方战斗不被破坏的永续效果，以及伤害步骤结束时变更全场怪兽表示形式的诱发效果。
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡召唤·特殊召唤的场合才能发动。从卡组把这张卡名以外的1只7星以下的幻想魔族怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(s.indtg)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ③：1回合1次，伤害步骤结束时才能发动。场上的全部怪兽的表示形式变更（攻击表示变成表侧守备表示，守备表示变成表侧攻击表示）。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_POSITION)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetTarget(s.postg)
	e4:SetOperation(s.posop)
	c:RegisterEffect(e4)
end
-- 过滤可特殊召唤的卡：检查是否为除这张卡名以外的7星以下幻想魔族怪兽且能被正常特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_ILLUSION) and not c:IsCode(id) and c:IsLevelBelow(7)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的目标函数：检查怪兽区空位与卡组中可特召幻想魔族怪兽的存在性。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己怪兽区有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己卡组存在至少1只满足s.spfilter条件的幻想魔族怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记此效果包含从自己卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果①的效果处理函数：从卡组特召1只7星以下幻想魔族怪兽，并为其附加结束阶段回到手卡的持续效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否仍有可用空位。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向自己玩家发送“请选择要特殊召唤的卡”的提示消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组中选择1只满足s.spfilter条件的幻想魔族怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			-- 将所选怪兽以表侧表示特殊召唤到自己场上并判断是否成功。
			if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
				-- 这个效果特殊召唤的怪兽在结束阶段回到手卡。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
				e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
				e1:SetRange(LOCATION_MZONE)
				e1:SetCode(EVENT_PHASE+PHASE_END)
				e1:SetOperation(s.thop)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetCountLimit(1)
				tc:RegisterEffect(e1)
			end
		end
	end
end
-- 结束阶段回手卡的处理函数：用效果将拥有该效果的怪兽返回持有者手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 将效果所在的怪兽通过效果返回手卡。
	Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
end
-- 效果②的适用目标函数：筛选自身以及与自身进行战斗的对方怪兽。
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
-- 效果③的目标函数：获取场上可变更表示形式的怪兽并检查是否存在，同时设置操作信息。
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方怪兽区所有可以变更表示形式的怪兽。
	local g=Duel.GetMatchingGroup(Card.IsCanChangePosition,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 登记此效果包含变更场上全部候选怪兽表示形式的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- 效果③的效果处理函数：获取场上所有可变更表示形式的怪兽并将其表示形式全部变更。
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次获取双方怪兽区所有可以变更表示形式的怪兽。
	local sg=Duel.GetMatchingGroup(Card.IsCanChangePosition,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if sg:GetCount()>0 then
		-- 将选定怪兽的表示形式变更（攻击表示变为表侧守备表示，守备表示变为表侧攻击表示）。
		Duel.ChangePosition(sg,POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
	end
end
