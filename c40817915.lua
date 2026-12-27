--クリボルト
-- 效果：
-- 自己的主要阶段时，选择持有超量素材的1只超量怪兽才能发动。把选择的怪兽1个超量素材取除，从自己卡组把1只「电击栗子」特殊召唤。这张卡不能作为同调素材。
function c40817915.initial_effect(c)
	-- 自己的主要阶段时，选择持有超量素材的1只超量怪兽才能发动。把选择的怪兽1个超量素材取除，从自己卡组把1只「电击栗子」特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40817915,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c40817915.target)
	e1:SetOperation(c40817915.activate)
	c:RegisterEffect(e1)
	-- 这张卡不能作为同调素材。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	e2:SetValue(1)
	c:RegisterEffect(e2)
end
-- 筛选场上表侧表示且持有超量素材的怪兽。
function c40817915.ofilter(c)
	return c:IsFaceup() and c:GetOverlayCount()~=0
end
-- 筛选卡组中可被特殊召唤的「电击栗子」。
function c40817915.spfilter(c,e,tp)
	return c:IsCode(40817915) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的目标处理函数：检查怪兽区空位、持有超量素材的目标怪兽及卡组中可特招的「电击栗子」，选择1只持有超量素材的怪兽作为对象并登记特殊召唤操作信息。
function c40817915.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c40817915.ofilter(chkc) end
	-- 检查自己主要怪兽区是否存在至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查双方场上是否存在至少1只持有超量素材且可成为对象的表侧表示怪兽。
		and Duel.IsExistingTarget(c40817915.ofilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 检查自己卡组是否存在至少1只可被特殊召唤的「电击栗子」。
		and Duel.IsExistingMatchingCard(c40817915.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	end
	-- 向自己玩家发送选择提示：“请选择要取除超量素材的怪兽”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DEATTACHFROM)  --"请选择要取除超量素材的怪兽"
	-- 让自己玩家选择双方场上1只持有超量素材的表侧表示怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c40817915.ofilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计从自己卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果①的结算处理函数：取除对象怪兽的1个超量素材，然后从自己卡组选择并特殊召唤1只「电击栗子」。
function c40817915.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁取对象的那只怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:GetOverlayCount()==0 then return end
	-- 【缺陷/YGO351】获取 Duel.GetFirstTarget() 后仅判了 tc:GetOverlayCount()==0，缺少 tc:IsRelateToEffect(e) 关联检查；若对象在连锁中暂时离场后返回或状态重置而与本效果失去联系，仍会误取除其超量素材并继续从卡组特招，违背取对象效果结算规则。同时未检查 RemoveOverlayCard 返回值是否成功取除素材。应先判断 if not tc:IsRelateToEffect(e) or tc:GetOverlayCount()==0 then return end 并确认取除成功后再特招。
	tc:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
	-- 如果自己主要怪兽区已没有空位，则终止后续特殊召唤处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送选择提示：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己玩家从自己卡组选择1只可被特殊召唤的「电击栗子」。
	local g=Duel.SelectMatchingCard(tp,c40817915.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「电击栗子」以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
