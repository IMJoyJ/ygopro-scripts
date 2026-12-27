--浅すぎた墓穴
-- 效果：
-- 双方玩家选择各自墓地1只怪兽在各自场上里侧守备表示盖放。
function c43434803.initial_effect(c)
	-- 双方玩家选择各自墓地1只怪兽在各自场上里侧守备表示盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c43434803.target)
	e1:SetOperation(c43434803.operation)
	c:RegisterEffect(e1)
end
-- 过滤墓地中可以被效果以里侧守备表示特殊召唤的怪兽
function c43434803.filter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 发动检查与目标选择函数：检查双方各自墓地是否都有可里侧守备特殊召唤的怪兽且各自主要怪兽区都有空位，然后由双方各选1只取对象并保存到e的LabelObject中
function c43434803.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then
		-- 检查自己（tp）墓地是否存在至少1只可成为对象且能里侧守备表示特殊召唤的怪兽
		return Duel.IsExistingTarget(c43434803.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
			-- 检查自己（tp）主要怪兽区是否有至少1个空位
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 检查对方（1-tp）墓地是否存在至少1只可成为对象且能里侧守备表示特殊召唤的怪兽
			and Duel.IsExistingTarget(c43434803.filter,1-tp,LOCATION_GRAVE,0,1,nil,e,1-tp)
			-- 检查对方（1-tp）主要怪兽区是否有至少1个空位
			and Duel.GetLocationCount(1-tp,LOCATION_MZONE,1-tp)>0
	end
	-- 提示发动玩家tp选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让tp从自己墓地选择1只符合条件的怪兽作为对象
	local sg=Duel.SelectTarget(tp,c43434803.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 提示对方玩家1-tp选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让1-tp从对方自己墓地选择1只符合条件的怪兽作为对象
	local og=Duel.SelectTarget(1-tp,c43434803.filter,1-tp,LOCATION_GRAVE,0,1,1,nil,e,1-tp)
	local sc=sg:GetFirst()
	local oc=og:GetFirst()
	local g=Group.FromCards(sc,oc)
	-- 设置当前连锁的特殊召唤操作信息：目标为双方所选的2只怪兽（g），数量2
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,2,0,0)
	e:SetLabelObject(sc)
end
-- 效果处理函数：分别取得双方仍与效果有联系的对象怪兽，用SpecialSummonStep依次在各自场上里侧守备表示盖放，最后调用SpecialSummonComplete完成特殊召唤
function c43434803.operation(e,tp,eg,ep,ev,re,r,rp)
	local sc=e:GetLabelObject()
	-- 获取当前连锁的全部对象卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local oc=g:GetFirst()
	if oc==sc then oc=g:GetNext() end
	if sc:IsRelateToEffect(e) then
		-- 在tp场上将sc以里侧守备表示特殊召唤（盖放）。【静态误报判定 YGO350】墓地是公开情报区域且发动时已取对象（SelectTarget），双方均已知晓盖放的是哪只怪兽，无需再调用Duel.ConfirmCards向对手确认，诊断属误报。
		Duel.SpecialSummonStep(sc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
	end
	if oc:IsRelateToEffect(e) then
		-- 在1-tp场上将oc以里侧守备表示特殊召唤（盖放）。【静态误报判定 YGO350】理由同上，墓地为公开区域且已取对象，无需调用Duel.ConfirmCards向对手确认，诊断属误报。
		Duel.SpecialSummonStep(oc,0,1-tp,1-tp,false,false,POS_FACEDOWN_DEFENSE)
	end
	-- 结束分解式特殊召唤并统一处理召唤时点及后续事件
	Duel.SpecialSummonComplete()
end
