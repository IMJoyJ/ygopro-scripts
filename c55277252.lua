--魔轟神獣ノズチ
-- 效果：
-- ①：这张卡在手卡存在的场合才能发动。从手卡选1只「魔轰神」怪兽丢弃，这张卡特殊召唤。
-- ②：这张卡的①的效果特殊召唤时才能发动。从手卡把1只2星以下的「魔轰神」怪兽特殊召唤。
function c55277252.initial_effect(c)
	-- ①：这张卡在手卡存在的场合才能发动。从手卡选1只「魔轰神」怪兽丢弃，这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55277252,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetTarget(c55277252.tg)
	e1:SetOperation(c55277252.op)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的效果特殊召唤时才能发动。从手卡把1只2星以下的「魔轰神」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55277252,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCondition(c55277252.con2)
	e2:SetTarget(c55277252.tg2)
	e2:SetOperation(c55277252.op2)
	c:RegisterEffect(e2)
end
-- ①效果的手卡丢弃过滤函数：筛选「魔轰神」字段（0x35）怪兽。
function c55277252.filter(c)
	return c:IsSetCard(0x35) and c:IsType(TYPE_MONSTER)
end
-- ①效果的对象检查函数：确认自己场上有空怪兽格、手卡有除自身外的「魔轰神」怪兽且自身可被特殊召唤。
function c55277252.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡中（排除自身）是否存在至少1只「魔轰神」怪兽。
		and Duel.IsExistingMatchingCard(c55277252.filter,tp,LOCATION_HAND,0,1,e:GetHandler())
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	-- 设置操作信息：预计特殊召唤自身（1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：从手卡选择1只「魔轰神」怪兽以效果丢弃，成功送墓后特殊召唤自身（带 SUMMON_VALUE_SELF 标记供②效果识别）。
function c55277252.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取仍与效果有联系的自身卡片，用于优先排除自身作为丢弃候选。
	local ec=aux.ExceptThisCard(e)
	-- 获取手卡中除自身外的「魔轰神」怪兽组（若无其他候选且自身仍有关联，则仅允许丢弃自身）。
	local g=Duel.GetMatchingGroup(c55277252.filter,tp,LOCATION_HAND,0,ec)
	if #g==0 and ec then
		g:AddCard(ec)
	end
	-- 向自己发送选择要丢弃的手卡「魔轰神」怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
	local tc=g:Select(tp,1,1,nil):GetFirst()
	-- 【诊断确认·分类遗漏（Warning/YGO402）】e1 的 Operation 调用了 Duel.SendtoGrave(tc,REASON_EFFECT+REASON_DISCARD) 执行效果丢弃，但 e1:SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，既未包含诊断指出的 CATEGORY_TOGRAVE，也未包含手卡丢弃效果更常用的 CATEGORY_HANDES（tg 中也未设置对应 OperationInfo）。建议按 ygopro 规范至少补充 CATEGORY_HANDES（或视需要同时核对 CATEGORY_TOGRAVE）。
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT+REASON_DISCARD)>0 and tc:IsLocation(LOCATION_GRAVE)
		and c:IsRelateToEffect(e) then
		-- 以 SUMMON_VALUE_SELF 标记表侧特殊召唤自身，供②效果判断是否由①效果特召。
		Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的发动条件函数：确认这张卡是通过①效果（SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF）特殊召唤成功的。
function c55277252.con2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- ②效果的过滤函数：筛选等级2以下、字段为「魔轰神」（0x35）且可被特殊召唤的怪兽。
function c55277252.filter2(c,e,tp)
	return c:IsLevelBelow(2) and c:IsSetCard(0x35) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的对象检查函数：确认自己场上有空怪兽格且手卡存在符合条件的2星以下「魔轰神」怪兽。
function c55277252.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡是否存在至少1只可特殊召唤的2星以下「魔轰神」怪兽。
		and Duel.IsExistingMatchingCard(c55277252.filter2,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：预计从手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的处理函数：若场上有空位，从手卡选择1只2星以下「魔轰神」怪兽并表侧特殊召唤。
function c55277252.op2(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否有空位，无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只2星以下的「魔轰神」怪兽。
	local g=Duel.SelectMatchingCard(tp,c55277252.filter2,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 以表侧表示特殊召唤选中的「魔轰神」怪兽到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
