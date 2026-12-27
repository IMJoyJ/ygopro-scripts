--スプライト・スターター
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从卡组把1只「卫星闪灵」怪兽特殊召唤，自己失去那只怪兽的原本攻击力数值的基本分。这张卡的发动后，直到回合结束时自己不是2星·2阶·连接2的怪兽不能特殊召唤。
function c15443125.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从卡组把1只「卫星闪灵」怪兽特殊召唤，自己失去那只怪兽的原本攻击力数值的基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,15443125+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c15443125.target)
	e1:SetOperation(c15443125.activate)
	c:RegisterEffect(e1)
end
-- 筛选卡组中可被本效果特殊召唤的「卫星闪灵」怪兽。
function c15443125.filter(c,e,tp)
	return c:IsSetCard(0x180) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动可行性检查与操作信息登记：确认自己怪兽区有空位且卡组存在可特召的「卫星闪灵」怪兽。
function c15443125.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己主要怪兽区是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动时检查自己卡组中是否存在满足 filter 条件的「卫星闪灵」怪兽。
		and Duel.IsExistingMatchingCard(c15443125.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置本次连锁的操作信息：预计从自己卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理：若自己怪兽区有空位则从卡组特召1只「卫星闪灵」怪兽并失去其原本攻击力数值的基本分，最后为自己施加本回合只能特召2星·2阶·连接2怪兽的自肃。【真实脚本缺陷YGO356】第24行顶层早退 return 会跳过第33~40行的回合自肃注册，导致效果处理时怪兽区已满未能特召的情况下自肃被错误跳过。
function c15443125.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷YGO356】若效果处理时自己怪兽区已无空位则直接 return 退出整个函数，错误地跳过了尾部第33~40行的回合自肃 Duel.RegisterEffect(e1,tp)。按 OCG 规则，发动后的无条件回合限制在前半段未能特殊召唤时仍必须适用；应改写为 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then ... end 包裹特召与扣 LP 逻辑，确保自肃注册始终执行。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息（HINTMSG_SPSUMMON）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从卡组中选择1只满足条件的「卫星闪灵」怪兽。
	local g=Duel.SelectMatchingCard(tp,c15443125.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 将选中的怪兽以表侧表示特殊召唤到自己场上，并确认特召成功。
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 读取自己当前的基本分数值。
		local lp=Duel.GetLP(tp)
		-- 将自己的基本分设为当前值减去该怪兽的原本攻击力（作为失去基本分处理，不触发伤害类效果）。
		Duel.SetLP(tp,lp-tc:GetBaseAttack())
	end
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡的发动后，直到回合结束时自己不是2星·2阶·连接2的怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c15443125.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己注册直到回合结束时生效的特殊召唤限制效果（禁止特召非2星·2阶·连接2的怪兽）。
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制判定函数：当怪兽既不是2星、也不是2阶、也不是连接2时返回 true（禁止特殊召唤）。
function c15443125.splimit(e,c)
	return not c:IsLevel(2) and not c:IsRank(2) and not c:IsLink(2)
end
