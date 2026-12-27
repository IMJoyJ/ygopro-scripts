--螺旋のストライクバースト
-- 效果：
-- ①：可以从以下效果选择1个发动。
-- ●自己场上有「异色眼」卡存在的场合，以场上1张卡为对象才能发动。那张卡破坏。
-- ●从卡组的怪兽以及自己的额外卡组的表侧表示的灵摆怪兽之中选1只7星「异色眼」怪兽加入手卡。
function c82768499.initial_effect(c)
	-- ①：可以从以下效果选择1个发动。●自己场上有「异色眼」卡存在的场合，以场上1张卡为对象才能发动。那张卡破坏。●从卡组的怪兽以及自己的额外卡组的表侧表示的灵摆怪兽之中选1只7星「异色眼」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c82768499.target)
	e1:SetOperation(c82768499.operation)
	c:RegisterEffect(e1)
end
-- 筛选自己场上表侧表示的「异色眼」卡
function c82768499.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x99)
end
-- 筛选卡组或额外卡组表侧表示的7星「异色眼」且可加入手卡的怪兽
function c82768499.thfilter(c)
	return c:IsSetCard(0x99) and c:IsLevel(7) and (c:IsFaceup() or not c:IsLocation(LOCATION_EXTRA)) and c:IsAbleToHand()
end
-- 效果发动检查与选项分支：判断破坏与检索两项效果是否可发动，供玩家选择并动态设置分类、属性与对象；【缺陷 YGO304】if chkc 分支漏写了 chkc~=e:GetHandler() 排除自身
function c82768499.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 YGO304】此处对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数 Duel.IsExistingTarget/SelectTarget 明确排除 e:GetHandler() 不一致；若对方发动暗迁士等转移对象效果，可能将破坏对象非法转移至本卡自身，正确写法应为 if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() end
	if chkc then return chkc:IsOnField() end
	-- 判断自己场上是否存在表侧表示的「异色眼」卡
	local b1=Duel.IsExistingMatchingCard(c82768499.desfilter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 判断场上是否存在除本卡自身外至少1张可成为对象的卡
		and Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler())
	-- 判断卡组或额外卡组中是否存在至少1只满足条件的7星「异色眼」怪兽
	local b2=Duel.IsExistingMatchingCard(c82768499.thfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 两个选项都可发动时，让玩家在「卡片破坏」与「加入手卡」之间选择
		op=Duel.SelectOption(tp,aux.Stringid(82768499,0),aux.Stringid(82768499,1))  --"卡片破坏/加入手卡"
	elseif b1 then
		-- 仅破坏选项可发动时，让玩家确认选择「卡片破坏」
		op=Duel.SelectOption(tp,aux.Stringid(82768499,0))  --"卡片破坏"
	else
		-- 仅检索选项可发动时，让玩家确认选择「加入手卡」（偏移量+1对应op==1）
		op=Duel.SelectOption(tp,aux.Stringid(82768499,1))+1  --"加入手卡"
	end
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_DESTROY)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		-- 向自己发送选择提示：请选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 选择场上除本卡自身外的1张卡作为破坏对象
		local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
		-- 设置破坏操作信息，对象为选中的1张卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	else
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		e:SetProperty(0)
		-- 设置加入手卡操作信息，预计从自己卡组或额外卡组加入1张卡
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
	end
end
-- 根据发动时记录的选项序号 op 分别执行破坏处理或检索处理
function c82768499.operation(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==0 then
		c82768499.desop(e,tp,eg,ep,ev,re,r,rp)
	elseif op==1 then
		c82768499.thop(e,tp,eg,ep,ev,re,r,rp)
	end
end
-- 破坏分支处理：若对象仍与效果有关联，则将其以效果破坏
function c82768499.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选中的对象卡
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡仍与效果有关联后将其以效果破坏
	if tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
-- 检索分支处理：从卡组或额外卡组表侧表示的怪兽中选择1只7星「异色眼」怪兽加入手卡并给对方确认
function c82768499.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组或额外卡组中选择1只符合条件的7星「异色眼」怪兽
	local g=Duel.SelectMatchingCard(tp,c82768499.thfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 给对方确认加入手卡的怪兽
		Duel.ConfirmCards(1-tp,g)
	end
end
