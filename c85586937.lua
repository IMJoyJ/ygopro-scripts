--WAKE CUP！ アル
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合才能发动。从自己手卡选1只其他的反转怪兽丢弃，这张卡表侧攻击表示或里侧守备表示特殊召唤。
-- ②：这张卡反转的场合才能发动。把最多有自己场上的反转怪兽数量的对方场上的表侧表示卡送去墓地。
-- ③：自己结束阶段，以自己墓地1只反转怪兽为对象才能发动。那只怪兽里侧守备表示特殊召唤。
local s,id,o=GetID()
-- 注册卡片「睡醒一杯！伯爵茶」的①②③三个效果（各1回合1次）。
function s.initial_effect(c)
	-- ①：这张卡在手卡存在的场合才能发动。从自己手卡选1只其他的反转怪兽丢弃，这张卡表侧攻击表示或里侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_HANDES_SELF+CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡反转的场合才能发动。把最多有自己场上的反转怪兽数量的对方场上的表侧表示卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"送去墓地"
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	-- ③：自己结束阶段，以自己墓地1只反转怪兽为对象才能发动。那只怪兽里侧守备表示特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.spcon2)
	e3:SetTarget(s.sptg2)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)
end
-- ①效果丢弃过滤条件：反转怪兽且可以因效果被丢弃。
function s.dfilter(c)
	return c:IsType(TYPE_FLIP) and c:IsDiscardable(REASON_EFFECT)
end
-- 定义①效果的发动检查：确认自己怪兽区有空位、手卡有其他可丢弃反转怪兽，且自身能以表侧攻击或里侧守备表示特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡中是否存在除这张卡自身外的至少1只可丢弃反转怪兽。
		and Duel.IsExistingMatchingCard(s.dfilter,tp,LOCATION_HAND,0,1,e:GetHandler())
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
	end
	-- 登记将这张卡自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：从手卡选1只其他反转怪兽作为效果丢弃，若成功送墓且自身仍与当前连锁有联系，则表侧攻击或里侧守备表示特殊召唤自身。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向控制者发送选择要丢弃的手牌的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
	-- 让控制者从自己手卡选择1只除自身外（若自身仍与当前效果有联系）满足 dfilter 的反转怪兽。
	local tc=Duel.SelectMatchingCard(tp,s.dfilter,tp,LOCATION_HAND,0,1,1,aux.ExceptThisCard(e))
	-- 将所选反转怪兽作为效果丢弃送去墓地，确认成功且自身仍与当前连锁有联系（注：Group 对象在 Lua 中恒为真值，tc 判空略显多余但 SendtoGrave 对空组返回 0，不影响实际行为）。
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT+REASON_DISCARD)>0 and c:IsRelateToChain() then
		-- 【轻微规范提示 / YGO350】以表侧攻击表示或里侧守备表示特殊召唤自身到自己场上。此行未在里侧守备特召后调用 Duel.ConfirmCards(1-tp, c)；由于①效果是从手卡发动自身（发动时已向对方公开卡名），规则上对方已知晓该卡，未确认不致引发实际信息问题，但若遵循最严格的 YGOPro 脚本规范，可在 c:IsFacedown() 时补上 Duel.ConfirmCards(1-tp, c)。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
	end
end
-- ②效果送墓过滤条件：表侧表示且能够送去墓地的卡。
function s.tgfilter(c)
	return c:IsFaceup() and c:IsAbleToGrave()
end
-- ②效果计数过滤条件：表侧表示的反转怪兽。
function s.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_FLIP)
end
-- 定义②效果的发动检查与操作信息：统计己方表侧反转怪兽数量并确认对方存在表侧可送墓卡。
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计自己怪兽区表侧表示的反转怪兽数量。
	local ct=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE,0,nil)
	-- 检查自己场上有至少1只表侧反转怪兽，且对方场上存在至少1张表侧表示且可送去墓地的卡。
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(s.tgfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上所有表侧表示且可送去墓地的卡组。
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 登记将对方场上满足条件的卡送去墓地（预计至少1张）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- ②效果处理：按处理时己方表侧反转怪兽数量为上限，选对方场上表侧表示卡提示对象并送去墓地。
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新统计处理时自己怪兽区表侧表示的反转怪兽数量。
	local ct=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE,0,nil)
	if ct==0 then return end
	-- 向控制者发送选择要送去墓地的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者从对方场上选择1到 ct 张表侧表示且可送去墓地的卡。
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,0,LOCATION_ONFIELD,1,ct,nil)
	if g:GetCount()>0 then
		-- 手动为选中的对方卡片显示被选中的高亮提示动画。
		Duel.HintSelection(g)
		-- 将选中的对方卡片因效果送去墓地。
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ③效果的发动条件：当前回合玩家为自己。
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否是自己的回合。
	return Duel.GetTurnPlayer()==tp
end
-- ③效果特召过滤条件：反转怪兽且能够以里侧守备表示特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_FLIP) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 定义③效果的对象转移校验与发动检查：检查自己怪兽区有空位且自己墓地有可里侧守备特召的反转怪兽。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否有空位，且自己墓地存在至少1只满足 spfilter 条件的反转怪兽。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向控制者发送选择要特殊召唤的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地选择1只满足 spfilter 条件的反转怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记将该对象怪兽特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果处理：若对象仍与当前连锁有联系且不受王家长眠之谷限制，则将其以里侧守备表示特殊召唤到自己场上。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取③效果指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与当前连锁有联系且未被王家长眠之谷等效果限制离开墓地。
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 【轻微规范提示 / YGO350】将对象怪兽以里侧守备表示特殊召唤到自己场上。此行未调用 Duel.ConfirmCards(1-tp, tc)；由于对象来自公开的墓地且发动时已通过 SelectTarget 公开确认，规则上无信息不对称问题，但按部分 YGOPro 脚本惯例可在特召后补充 Duel.ConfirmCards(1-tp, tc)。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
	end
end
