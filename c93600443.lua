--マスク・チェンジ・セカンド
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：丢弃1张手卡，以自己场上1只表侧表示怪兽为对象才能发动。把那只怪兽的属性·等级确认，送去墓地。这个效果让那只怪兽从场上离开的场合，再把比那只怪兽等级高并持有相同属性的1只「假面英雄」怪兽当作「假面变化」的效果来从额外卡组特殊召唤。
function c93600443.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：丢弃1张手卡，以自己场上1只表侧表示怪兽为对象才能发动。把那只怪兽的属性·等级确认，送去墓地。这个效果让那只怪兽从场上离开的场合，再把比那只怪兽等级高并持有相同属性的1只「假面英雄」怪兽当作「假面变化」的效果来从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,93600443+EFFECT_COUNT_CODE_OATH)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCost(c93600443.cost)
	e1:SetTarget(c93600443.target)
	e1:SetOperation(c93600443.activate)
	c:RegisterEffect(e1)
end
-- 效果①的发动代价函数：检查并丢弃1张自身以外的自己手卡。
function c93600443.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查自己手卡中除正在发动的本卡外是否存在至少1张可丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让控制者 tp 以代价丢弃原因选择并丢弃1张手卡。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 可选对象怪兽过滤函数：表侧表示且拥有等级(>0)，并且额外卡组存在满足条件的「假面英雄」怪兽。
function c93600443.filter(c,e,tp)
	local lv=c:GetLevel()
	local att=c:GetAttribute()
	return lv>0 and c:IsFaceup()
		-- 检查额外卡组是否存在至少1只满足 spfilter 条件（比该怪兽等级高、同属性、可特召且有足够额外卡组特召格子）的「假面英雄」怪兽。
		and Duel.IsExistingMatchingCard(c93600443.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,lv,att,c)
end
-- 额外卡组特召怪兽过滤函数：属于「假面英雄」(0xa008)字段、等级高于对象怪兽、属性包含对象怪兽属性、可按假面变化方式特召，且存在可用格子。
function c93600443.spfilter(c,e,tp,lv,att,mc)
	return c:IsSetCard(0xa008) and c:GetLevel()>lv and c:IsAttribute(att) and c:IsCanBeSpecialSummoned(e,SUMMON_VALUE_MASK_CHANGE,tp,false,true)
		-- 检查将 mc 离场后，从额外卡组把怪兽 c 特殊召唤到自己场上的可用格子数是否大于0。
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 转对象校验过滤函数：检查候选怪兽是否为表侧表示、等级不高于原对象等级且属性包含原对象全部属性。
function c93600443.chkfilter(c,tc)
	local lv=tc:GetLevel()
	local att=tc:GetAttribute()
	return c:IsFaceup() and c:IsLevelBelow(lv) and (c:GetAttribute()&att)==att
end
-- 效果①的目标处理函数：校验并选择自己怪兽区1只符合条件的表侧表示怪兽作为对象，设置送去墓地与特殊召唤的操作信息。
function c93600443.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c93600443.chkfilter(chkc,e:GetLabelObject()) end
	-- 发动校验：检查自己怪兽区是否存在至少1只可成为对象且满足 filter 条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c93600443.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向控制者 tp 发送选择要送去墓地的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者 tp 从自己怪兽区选择1只满足 filter 条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c93600443.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置当前连锁的送去墓地操作信息：预计把对象卡 g（1张）送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
	-- 设置当前连锁的特殊召唤操作信息：预计从 tp 的额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	e:SetLabelObject(g:GetFirst())
end
-- 效果①的效果处理函数：确认对象怪兽的属性与等级后将其送去墓地，成功离场后从额外卡组选1只符合条件的「假面英雄」怪兽特殊召唤并完成正规召唤手续。
function c93600443.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local att=tc:GetAttribute()
	local lv=tc:GetLevel()
	-- 以效果原因将对象怪兽 tc 送去墓地，若未成功送墓（返回0）则终止后续处理；[诊断确认/YGO402-真缺陷] 效果 e1 的 SetOperationInfo 与实际 Operation 均明确执行了 Duel.SendtoGrave 送墓处理，但第7行 e1:SetCategory(CATEGORY_SPECIAL_SUMMON) 漏标了 CATEGORY_TOGRAVE；影响：依赖 IsHasCategory(CATEGORY_TOGRAVE) 的效果判定或 AI/交互过滤会漏判，正确思路：改为 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)。
	if Duel.SendtoGrave(tc,REASON_EFFECT)==0 then return end
	-- 向控制者 tp 发送选择要特殊召唤的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者 tp 从额外卡组选择1只满足 spfilter 条件的「假面英雄」怪兽（此时对象怪兽已离场，格子检测参数传 nil）。
	local g=Duel.SelectMatchingCard(tp,c93600443.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,lv,att,nil)
	if g:GetCount()>0 then
		-- 中断当前效果，使之后的特殊召唤与前面的送去墓地视为不同时处理（对应卡文「再把」）。
		Duel.BreakEffect()
		-- 当作「假面变化」的效果（SUMMON_VALUE_MASK_CHANGE）无视苏生限制将所选「假面英雄」怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,SUMMON_VALUE_MASK_CHANGE,tp,tp,false,true,POS_FACEUP)
		g:GetFirst():CompleteProcedure()
	end
end
