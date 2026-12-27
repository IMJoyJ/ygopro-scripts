--タイム・リワインダー
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段，场上的怪兽反转的场合才能发动。这张卡从手卡特殊召唤。那之后，场上1只表侧表示怪兽变成里侧守备表示。
-- ②：自己·对方的主要阶段，这张卡反转的场合，以自己墓地1只怪兽为对象才能发动。那只怪兽守备表示特殊召唤。那之后，场上1只表侧表示怪兽变成里侧守备表示。
local s,id,o=GetID()
-- 初始化「时间倒回者」的①②效果。注意：e2 存在真实脚本缺陷——第 25 行重复 SetProperty 覆盖掉了第 23 行的 EFFECT_FLAG_CARD_TARGET（导致 YGO323/YGO301），且第 26 行 e2 与 e1 共用了 SetCountLimit(1,id)（导致 YGO263）。
function s.initial_effect(c)
	-- ①：自己·对方的主要阶段，场上的怪兽反转的场合才能发动。这张卡从手卡特殊召唤。那之后，场上1只表侧表示怪兽变成里侧守备表示。（卡文「这个卡名的①②的效果1回合各能使用1次」由 e1 的 id 与 e2 的计数限制负责，但 e2 错误共用了 id）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_FLIP)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己·对方的主要阶段，这张卡反转的场合，以自己墓地1只怪兽为对象才能发动。那只怪兽守备表示特殊召唤。那之后，场上1只表侧表示怪兽变成里侧守备表示。（注：本段存在 3 个真缺陷，见 id 4、5 注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"墓地怪兽特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION+CATEGORY_MSET)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	-- 【真实脚本缺陷 YGO323 & YGO301】第 23 行已调用 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)，此处再次调用 e2:SetProperty(EFFECT_FLAG_DELAY) 会直接覆盖前值（ocgcore 不会自动合并属性位），导致 e2 丢失 EFFECT_FLAG_CARD_TARGET；但 s.fptg 调用了 Duel.IsExistingTarget/SelectTarget。实际影响：引擎会在效果处理、对象提示及耐性判定上将②效果误视为不取对象。正确思路：删除第 23 行并将此处改为 e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)。
	e2:SetProperty(EFFECT_FLAG_DELAY)
	-- 【真实脚本缺陷 YGO263】卡文明文规定「这个卡名的①②的效果1回合各能使用1次」，但 e1（第 15 行）与 e2（第 26 行）均使用 SetCountLimit(1,id) 共用了相同的计数 ID 86346363。实际影响：同一回合发动①效果后无法再发动②效果（反之亦然），严重违背卡文。正确思路：将本行改为 e2:SetCountLimit(1,id+o)。
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.fptg)
	e2:SetOperation(s.fpop)
	c:RegisterEffect(e2)
end
-- 发动条件函数：限定仅在自己或对方的主要阶段1或主要阶段2才能发动。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为主要阶段1或主要阶段2。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- ①效果的目标函数：检查自己怪兽区是否有空位且这张卡可以从手卡特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记将这张卡特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：特殊召唤自身成功后，可选择场上1只可盖放的表侧表示怪兽变为里侧守备表示。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡仍与本效果保持关联，则将其以表侧表示特殊召唤到自己场上。
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 向己方发送提示信息：请选择要改变表示形式的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
		-- 从双方怪兽区选择1只可以被盖放的怪兽。
		local g=Duel.SelectMatchingCard(tp,Card.IsCanTurnSet,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		if g:GetCount()>0 then
			-- 插入中断点，使后续改变表示形式的处理视为与特殊召唤不同时进行。
			Duel.BreakEffect()
			-- 显示所选怪兽被选中的提示动画。
			Duel.HintSelection(g)
			-- 将所选怪兽变成里侧守备表示。
			Duel.ChangePosition(g:GetFirst(),POS_FACEDOWN_DEFENSE)
		end
	end
end
-- 筛选自己墓地中可以表侧守备表示特殊召唤的怪兽。
function s.filter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果的目标函数：检查自己怪兽区是否有空位，且自己墓地是否存在可作为对象守备表示特殊召唤的怪兽。
function s.fptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可作为对象守备表示特殊召唤的怪兽。
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向己方发送提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只怪兽作为本效果的对象。
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记对所选墓地怪兽执行特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数：将对象怪兽以表侧守备表示特殊召唤，成功后可选择场上1只可盖放的怪兽变为里侧守备表示。
function s.fpop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与本效果保持关联，则将其以表侧守备表示特殊召唤到自己场上。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 then
		-- 向己方发送提示信息：请选择要改变表示形式的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
		-- 从双方怪兽区选择1只可以被盖放的怪兽。
		local g=Duel.SelectMatchingCard(tp,Card.IsCanTurnSet,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		if g:GetCount()>0 then
			-- 插入中断点，使后续改变表示形式的处理视为与特殊召唤不同时进行。
			Duel.BreakEffect()
			-- 显示所选怪兽被选中的提示动画。
			Duel.HintSelection(g)
			-- 将所选怪兽变成里侧守备表示。
			Duel.ChangePosition(g:GetFirst(),POS_FACEDOWN_DEFENSE)
		end
	end
end
