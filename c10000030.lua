--マジマジ☆マジシャンギャル
-- 效果：
-- 魔法师族6星怪兽×2
-- 1回合1次，可以把这张卡1个超量素材取除，把1张手卡从游戏中除外从以下效果选择1个发动。
-- ●选择对方场上1只怪兽直到这个回合的结束阶段时得到控制权。
-- ●选择对方墓地1只怪兽在自己场上特殊召唤。
function c10000030.initial_effect(c)
	-- 魔法师族6星怪兽×2
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER),6,2)
	c:EnableReviveLimit()
	-- 1回合1次，可以把这张卡1个超量素材取除，把1张手卡从游戏中除外从以下效果选择1个发动。●选择对方场上1只怪兽直到这个回合的结束阶段时得到控制权。●选择对方墓地1只怪兽在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c10000030.cost)
	e1:SetTarget(c10000030.target1)
	e1:SetOperation(c10000030.operation1)
	c:RegisterEffect(e1)
end
-- 效果代价函数：检查能否取除自身 1 个超量素材及除外 1 张手卡，并在支付阶段实际执行。（注：脚本缺陷 YGO352——chk==0 与选择阶段误用了 Card.IsAbleToRemove，应改用 Card.IsAbleToRemoveAsCost）
function c10000030.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST)
		-- 真实脚本缺陷 YGO352：Cost 中以 REASON_COST 执行 Duel.Remove，但此处校验使用了默认按 REASON_EFFECT 判定的 Card.IsAbleToRemove；在 ocgcore 中 card::is_removeable_as_cost 会额外检查 EFFECT_CANNOT_USE_AS_COST、当前位置及 REASON_COST 下的重定向等，因此应改用 Card.IsAbleToRemoveAsCost。
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,nil) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
	-- 向发动玩家显示选择要除外的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家从手卡选择 1 张可除外的卡。（注：同 YGO352 缺陷，此处也使用了 Card.IsAbleToRemove 而非 Card.IsAbleToRemoveAsCost，应一并替换）
	local rg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,1,nil)
	-- 将选中的手卡以代价原因表侧表示除外。
	Duel.Remove(rg,POS_FACEUP,REASON_COST)
end
-- 第 1 个选项的过滤函数：判断怪兽控制权是否可以改变。
function c10000030.filter1(c)
	return c:IsControlerCanBeChanged()
end
-- 第 2 个选项的过滤函数：判断墓地怪兽是否可以被此效果正常特殊召唤到自己场上。
function c10000030.filter2(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动与取对象函数：依据场地空位和可选目标决定可发动的选项（b1/b2），让玩家选择其一并记录到 e:SetLabel，随后动态设置分类、选择对象并登记操作信息。
function c10000030.target1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		if e:GetLabel()==0 then
			return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c10000030.filter1(chkc)
		else
			return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and c10000030.filter2(chkc,e,tp)
		end
	end
	-- 检查对方场上是否存在可改变控制权的怪兽作为选项 1 的发动条件。
	local b1=Duel.IsExistingTarget(c10000030.filter1,tp,0,LOCATION_MZONE,1,nil)
	-- 检查自己主要怪兽区是否有空位且对方墓地是否存在可特殊召唤的怪兽作为选项 2 的发动条件。
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(c10000030.filter2,tp,0,LOCATION_GRAVE,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 当两个选项都满足时，让玩家在得到控制权与特殊召唤之间选择 1 个。
		op=Duel.SelectOption(tp,aux.Stringid(10000030,1),aux.Stringid(10000030,2))  --"对方场上1只怪兽得到控制权/对方墓地1只怪兽特殊召唤"
	elseif b1 then
		-- 仅选项 1 满足时，提示并选择得到控制权效果。
		op=Duel.SelectOption(tp,aux.Stringid(10000030,1))  --"对方场上1只怪兽得到控制权"
	else
		-- 仅选项 2 满足时，提示并选择特殊召唤效果，并将返回值加 1 以对应 label 1。
		op=Duel.SelectOption(tp,aux.Stringid(10000030,2))+1  --"对方墓地1只怪兽特殊召唤"
	end
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_CONTROL)
		-- 向发动玩家显示选择要改变控制权的怪兽的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
		-- 让发动玩家取对方场上 1 只可转移控制权的怪兽为对象。
		local g=Duel.SelectTarget(tp,c10000030.filter1,tp,0,LOCATION_MZONE,1,1,nil)
		-- 设置操作信息：预计改变对象怪兽（1 张）的控制权。
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 向发动玩家显示选择要特殊召唤的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动玩家取对方墓地 1 只可特殊召唤的怪兽为对象。
		local g=Duel.SelectTarget(tp,c10000030.filter2,tp,0,LOCATION_GRAVE,1,1,nil,e,tp)
		-- 设置操作信息：预计特殊召唤对象怪兽（1 张）。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	end
end
-- 效果处理函数：根据 Label 判断执行分支，若对象仍与效果有关联，则转移控制权至结束阶段或在自己场上表侧表示特殊召唤。
function c10000030.operation1(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetLabel()==0 then
		if tc:IsRelateToEffect(e) then
			-- 让发动玩家获得对象怪兽的控制权，持续到这个回合的结束阶段。
			Duel.GetControl(tc,tp,PHASE_END,1)
		end
	else
		if tc:IsRelateToEffect(e) then
			-- 将对象怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
