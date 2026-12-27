--リトル・オポジション
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：指定相同纵列的没有使用的主要怪兽区域2处才能发动。自己让以下效果适用。那之后，对方可以让以下效果适用。
-- ●从自身的手卡·卡组选1只2星以下的怪兽在指定的自身的主要怪兽区域表侧攻击表示或里侧守备表示特殊召唤。
local s,id,o=GetID()
-- 卡片初始效果注册函数：注册速攻魔法/陷阱发动效果e1（卡名1回合只能发动1张，使用EFFECT_COUNT_CODE_OATH）
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：指定相同纵列的没有使用的主要怪兽区域2处才能发动。自己让以下效果适用。那之后，对方可以让以下效果适用。●从自身的手卡·卡组选1只2星以下的怪兽在指定的自身的主要怪兽区域表侧攻击表示或里侧守备表示特殊召唤。【真实脚本缺陷 YGO266】e1未声明CATEGORY_DECKDES且s.target未调用SetOperationInfo标注LOCATION_DECK，会导致《灰流丽》等检测从卡组特殊召唤的效果无法连锁
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 特殊召唤过滤函数：筛选2星以下且能够以表侧攻击表示或里侧守备表示特殊召唤到指定区域z的怪兽
function s.filter(c,e,tp,z)
	return c:IsLevelBelow(2)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE,tp,z)
end
-- 发动目标与区域选择函数：收集双方相同纵列均未使用的主要怪兽区域掩码z，检查自己手卡·卡组是否存在可特殊召唤的2星以下怪兽，并让发动玩家指定1组相同纵列空位（【真实脚本缺陷 YGO266】漏调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,PLAYER_ALL,LOCATION_DECK+LOCATION_HAND)标注从卡组特殊召唤，导致《灰流丽》无法连锁）
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local z=0
	for i=0,4 do
		-- 遍历主要怪兽区格子0到4，若自己i号格与对方同纵列(4-i)号格均为空位，则将该位加入可用区域掩码z
		if Duel.CheckLocation(tp,LOCATION_MZONE,i) and Duel.CheckLocation(1-tp,LOCATION_MZONE,4-i) then z=z|2^i end
	end
	-- 发动前检查自己手卡·卡组是否存在至少1只满足filter且可特殊召唤到可用纵列空位z中的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp,z) end
	-- 向玩家发送选择提示信息：请选择要指定的区域
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
	-- 让玩家在可用纵列空位掩码z中选择1处己方主要怪兽区域（局部变量s临时遮蔽了脚本表名s，仅在本函数内生效）
	local s=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,~z)
	local ts=math.log(s,2)
	e:SetLabel(s)
	-- 向玩家高亮提示被指定的相同纵列双方2处主要怪兽区域
	Duel.Hint(HINT_ZONE,tp,s|2^(4-ts)<<16)
end
-- 效果处理函数：先由自己在指定区域从手卡·卡组特殊召唤1只2星以下怪兽；若成功，对方也可以在对应同纵列空位从手卡·卡组特殊召唤1只2星以下怪兽（若为里侧守备表示则需向对方确认）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local z=e:GetLabel()
	-- 检查此前指定的己方主要怪兽区z当前是否仍然可用，不可用则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)<=0 then return end
	-- 向玩家发送选择提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡·卡组选择1只满足filter的2星以下怪兽
	local sc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp,z):GetFirst()
	-- 将自己选择的怪兽以表侧攻击表示或里侧守备表示特殊召唤到指定区域z。【真实脚本缺陷 YGO266】本效果包含从卡组特殊召唤怪兽的处理，但e1:SetCategory未包含CATEGORY_DECKDES且s.target未调用Duel.SetOperationInfo标注LOCATION_DECK（例如SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)），会导致《灰流丽》无法正常连锁此效果；正确思路是在s.target中补充标注LOCATION_DECK的SetOperationInfo（或相应CATEGORY_DECKDES分类）
	if Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE,z)>0 then
		-- 若自己特殊召唤的怪兽为里侧表示，则必须向对方玩家确认该卡信息
		if sc:IsFacedown() then Duel.ConfirmCards(1-tp,sc) end
		local sq=4-sc:GetSequence()
		-- 获取对方手卡·卡组中满足filter且能特殊召唤到同纵列对应空位sq的2星以下怪兽组
		local g=Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_DECK+LOCATION_HAND,nil,e,1-tp,2^sq)
		-- 检查对方同纵列对应的主要怪兽区sq是否为空位，且对方存在可特殊召唤的怪兽
		if Duel.CheckLocation(1-tp,LOCATION_MZONE,sq) and #g>0
			-- 询问对方玩家是否要适用从手卡·卡组特殊召唤怪兽的效果
			and Duel.SelectYesNo(1-tp,aux.Stringid(id,1)) then  --"是否选怪兽特殊召唤？"
			-- 向对方玩家发送选择提示信息：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sc2=g:Select(1-tp,1,1,nil):GetFirst()
			-- 中断当前效果处理，使对方的特殊召唤视为与己方特殊召唤不同时处理
			Duel.BreakEffect()
			-- 将对方选择的怪兽以表侧攻击表示或里侧守备表示特殊召唤到其同纵列对应区域
			Duel.SpecialSummon(sc2,0,1-tp,1-tp,false,false,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE,2^sq)
			-- 若对方特殊召唤的怪兽为里侧表示，则必须向己方玩家确认该卡信息
			if sc2:IsFacedown() then Duel.ConfirmCards(tp,sc2) end
		end
	end
end
