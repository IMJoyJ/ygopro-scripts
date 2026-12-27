--創世神
-- 效果：
-- 选择自己墓地的1张怪兽卡。将1张手卡送去墓地，选择的那张怪兽卡特殊召唤。这个效果1个回合只能使用1次。这张卡不能从墓地特殊召唤。
function c61505339.initial_effect(c)
	-- 这张卡不能从墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SINGLE_RANGE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 选择自己墓地的1张怪兽卡。将1张手卡送去墓地，选择的那张怪兽卡特殊召唤。这个效果1个回合只能使用1次。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(61505339,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c61505339.sptg)
	e2:SetOperation(c61505339.spop)
	c:RegisterEffect(e2)
end
-- 过滤函数：检查墓地的卡片是否可以由当前效果正规特殊召唤。
function c61505339.filter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果（起动效果）的发动合法性与对象检查函数。
function c61505339.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c61505339.filter(chkc,e,tp) end
	-- 检查自己怪兽区有空位且自己手卡至少有1张。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0
		-- 检查自己墓地是否存在至少1张可作为对象的可特殊召唤怪兽。
		and Duel.IsExistingTarget(c61505339.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1张可特殊召唤的怪兽作为对象。
	local g=Duel.SelectTarget(tp,c61505339.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：预计从自己手卡将1张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
	-- 设置操作信息：预计特殊召唤选中的对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数：先将1张手卡作为效果送去墓地，成功送入墓地后再将对象怪兽特殊召唤。
function c61505339.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时检查自己是否仍有手卡，无手卡则中止处理。
	if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)<=0 then return end
	-- 提示玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡选择1张可以送去墓地的卡。
	local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,1,nil)
	if sg:GetCount()==0 then return end
	-- 以效果（REASON_EFFECT）将所选手卡送去墓地，并确认实际送入墓地且仍在墓地。【脚本缺陷（YGO402）】e2 的 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_TOGRAVE（与 sptg 中的 SetOperationInfo(0,CATEGORY_TOGRAVE,...) 及此处的 Duel.SendtoGrave 不一致），会导致依赖 IsHasCategory(CATEGORY_TOGRAVE) 的效果无法正确识别本效果含有送墓处理；应在 e2:SetCategory 中补上 CATEGORY_TOGRAVE。
	if Duel.SendtoGrave(sg,REASON_EFFECT)==0 or not sg:GetFirst():IsLocation(LOCATION_GRAVE) then return end
	-- 获取发动时指定的墓地怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以表侧表示将对象怪兽特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
