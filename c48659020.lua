--魂を呼ぶ者
-- 效果：
-- 反转：从自己墓地里特殊召唤1只3星以下的通常怪兽上场。
function c48659020.initial_effect(c)
	-- 反转：从自己墓地里特殊召唤1只3星以下的通常怪兽上场。【真实缺陷/YGO304】：e1 是取对象效果（EFFECT_FLAG_CARD_TARGET），但 target 的 chk==0 分支误用了 Duel.IsExistingMatchingCard 而非 Duel.IsExistingTarget，且 filter 缺少 IsCanBeEffectTarget 校验，可能导致墓地仅有不可取对象的怪兽时误判可发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48659020,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetTarget(c48659020.target)
	e1:SetOperation(c48659020.operation)
	c:RegisterEffect(e1)
end
-- 特殊召唤对象过滤器：筛选3星以下且可被特殊召唤的通常怪兽
function c48659020.filter(c,e,tp)
	return c:IsType(TYPE_NORMAL) and c:IsLevelBelow(3) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 反转效果的目标函数：校验取对象条件及发动条件。【真实缺陷/YGO304】：chk==0 分支使用 Duel.IsExistingMatchingCard 且 filter 缺乏 IsCanBeEffectTarget，未检查候选怪兽能否成为效果对象，应改用 Duel.IsExistingTarget。
function c48659020.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c48659020.filter(chkc,e,tp) end
	-- 检查发动条件：自己怪兽区是否存在可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足条件的怪兽。【真实缺陷/YGO304】：本效果带有 EFFECT_FLAG_CARD_TARGET，此处却调用了不检查取对象抗性的 Duel.IsExistingMatchingCard，且 filter 未校验 IsCanBeEffectTarget(e)。实际影响：当墓地只有不能成为效果对象的3星以下通常怪兽时会被误判为满足发动条件。正确思路：改用 Duel.IsExistingTarget(c48659020.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)。
		and Duel.IsExistingMatchingCard(c48659020.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向操作玩家发出选择要特殊召唤的卡的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只符合条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c48659020.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：将选为对象的怪兽特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 反转效果的处理函数：若对象卡仍与效果关联则将其特殊召唤
function c48659020.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
