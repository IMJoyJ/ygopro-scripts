--妖刀－不知火
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡在墓地存在的场合，以调整以外的自己墓地1只不死族怪兽为对象才能发动。那只怪兽和这张卡从墓地除外，把持有和那2只的等级合计相同等级的1只不死族同调怪兽从额外卡组特殊召唤。这个效果在这张卡送去墓地的回合不能发动。
function c36630403.initial_effect(c)
	-- ①：这张卡在墓地存在的场合，以调整以外的自己墓地1只不死族怪兽为对象才能发动。那只怪兽和这张卡从墓地除外，把持有和那2只的等级合计相同等级的1只不死族同调怪兽从额外卡组特殊召唤。这个效果在这张卡送去墓地的回合不能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,36630403)
	-- 设置发动条件：这张卡送去墓地的回合不能发动此效果（aux.exccon）
	e1:SetCondition(aux.exccon)
	e1:SetTarget(c36630403.target)
	e1:SetOperation(c36630403.operation)
	c:RegisterEffect(e1)
end
-- 过滤条件（墓地对象）：等级大于0、非调整、不死族、可被除外，且额外卡组存在等级等于双方等级之和的可特殊召唤不死族同调怪兽
function c36630403.filter1(c,e,tp,lv)
	local clv=c:GetLevel()
	return clv>0 and not c:IsType(TYPE_TUNER) and c:IsRace(RACE_ZOMBIE) and c:IsAbleToRemove()
		-- 检查额外卡组是否存在等级等于lv+clv且满足filter2的怪兽
		and Duel.IsExistingMatchingCard(c36630403.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,lv+clv)
end
-- 过滤条件（额外卡组）：等级等于lv、种族为不死族、属于同调怪兽、可被本效果特殊召唤且额外怪兽区/可用格有空位
function c36630403.filter2(c,e,tp,lv)
	return c:IsLevel(lv) and c:IsRace(RACE_ZOMBIE) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查玩家tp场上是否有能从额外卡组特殊召唤怪兽c的可用格子
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ①效果的目标函数：校验自身与对象怪兽可除外且额外卡组有对应同调怪兽，选择墓地对象并设置操作信息
function c36630403.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c36630403.filter1(chkc,e,tp,e:GetHandler():GetLevel()) end
	if chk==0 then return e:GetHandler():IsAbleToRemove()
		-- 发动前校验（chk==0）：自己墓地是否存在至少1只满足filter1且可成为对象的怪兽
		and Duel.IsExistingTarget(c36630403.filter1,tp,LOCATION_GRAVE,0,1,nil,e,tp,e:GetHandler():GetLevel()) end
	-- 向发动玩家tp发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从自己墓地选择1只满足filter1的非调整不死族怪兽作为对象
	local g=Duel.SelectTarget(tp,c36630403.filter1,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,e:GetHandler():GetLevel())
	g:AddCard(e:GetHandler())
	-- 设置操作信息：预计除外墓地中对象与自身共2张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,2,tp,LOCATION_GRAVE)
	-- 设置操作信息：预计从额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理函数：校验双方仍与本效果相关联，计算等级合计并将2只怪兽表侧除外；若成功除外2张，则从额外卡组选择并特殊召唤对应等级的不死族同调怪兽
function c36630403.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
	local lv=c:GetLevel()+tc:GetLevel()
	local g=Group.FromCards(c,tc)
	-- 【真实脚本缺陷·YGO402】Operation调用了Duel.Remove以REASON_EFFECT表侧除外自身与对象怪兽，但e1的SetCategory仅写了CATEGORY_SPECIAL_SUMMON而漏了CATEGORY_REMOVE，影响基于Effect.GetCategory的连锁检测与AI判断；应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE
	if Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==2 then
		-- 向发动玩家tp发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家tp从额外卡组选择1只等级等于双方合计等级lv的不死族同调怪兽
		local sg=Duel.SelectMatchingCard(tp,c36630403.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,lv)
		if sg:GetCount()>0 then
			-- 将选中的不死族同调怪兽以表侧攻击表示特殊召唤到自己场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
