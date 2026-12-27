--電極獣アニオン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤的场合才能发动。这张卡的等级变成4星。那之后，可以从自己的卡组·墓地把1张「灵魂变换装置」加入手卡。
-- ②：以自己场上1张其他卡为对象才能发动。那张卡和这张卡送去墓地，自己抽1张。
function c58680635.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡召唤的场合才能发动。这张卡的等级变成4星。那之后，可以从自己的卡组·墓地把1张「灵魂变换装置」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(58680635,0))  --"改变等级"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,58680635)
	e1:SetTarget(c58680635.lvtg)
	e1:SetOperation(c58680635.lvop)
	c:RegisterEffect(e1)
	-- ②：以自己场上1张其他卡为对象才能发动。那张卡和这张卡送去墓地，自己抽1张。【脚本缺陷】drtg的if chkc分支缺少chkc~=c自身排除，被转对象时可能选中自身并导致无法抽卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(58680635,1))  --"抽卡效果"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,58680635+1)
	e2:SetTarget(c58680635.drtg)
	e2:SetOperation(c58680635.drop)
	c:RegisterEffect(e2)
end
-- 定义检索过滤条件：卡名为「灵魂变换装置」(20802187)且可以加入手卡
function c58680635.thfilter(c)
	return c:IsCode(20802187) and c:IsAbleToHand()
end
-- ①效果的目标检查与操作信息设置函数
function c58680635.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chk==0 then return not c:IsLevel(4) end
	-- 设置当前连锁的操作信息：可能从自己卡组或墓地把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ①效果的处理函数：将自身等级变为4星，随后可选择从自己卡组·墓地把1张「灵魂变换装置」加入手卡
function c58680635.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() and not c:IsLevel(4) then
		-- 这张卡的等级变成4星
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(4)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
		-- 判断自身等级是否已成功变为4星，且自己卡组·墓地存在不受王家长眠之谷影响的「灵魂变换装置」
		if c:IsLevel(4) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c58680635.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
			-- 询问自己是否把1张「灵魂变换装置」加入手卡
			and Duel.SelectYesNo(tp,aux.Stringid(58680635,2)) then  --"是否把1张「灵魂变换装置」加入手卡？"
			-- 中断效果处理，使之后的检索动作与前面的等级变化视为不同时处理
			Duel.BreakEffect()
			-- 提示自己选择要加入手卡的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			-- 从自己卡组·墓地选择1张满足条件的「灵魂变换装置」
			local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c58680635.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
			if g:GetCount()>0 then
				-- 以效果原因将选中的卡加入手卡
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				-- 向对方玩家展示加入手卡的卡
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
end
-- ②效果的对象选择与操作信息设置函数【脚本缺陷】if chkc分支缺少自身排除chkc~=c，与下方排除自身c的IsExistingTarget/SelectTarget不一致
function c58680635.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 【脚本缺陷/YGO304】对象转移校验缺少自身排除chkc~=c；卡文②要求以自己场上1张「其他」卡为对象，与同函数Duel.IsExistingTarget/SelectTarget排除自身c矛盾，在暗迁士等转移对象效果影响下目标可能被非法转移至本卡自身，且drop中Group.FromCards(c,tc)去重后只剩1张会导致==2判定失败无法抽卡；应补上and chkc~=c
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and chkc:IsAbleToGrave() end
	-- 发动前检查：自己场上是否存在除自身以外的至少1张可送去墓地的卡，且自己可以抽1张卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToGrave,tp,LOCATION_ONFIELD,0,1,c) and Duel.IsPlayerCanDraw(tp,1) end
	-- 提示自己选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 选择自己场上除自身以外的1张可送去墓地的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToGrave,tp,LOCATION_ONFIELD,0,1,1,c)
	g:AddCard(e:GetHandler())
	-- 设置当前连锁的操作信息：将对象卡和自身共2张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,#g,0,0)
	-- 设置当前连锁的操作信息：自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的处理函数：若对象卡和自身均与效果有联系则一起送去墓地，确认2张都进了墓地后自己抽1张
function c58680635.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
		local g=Group.FromCards(c,tc)
		-- 将自身与对象卡一起以效果原因送去墓地，并检查这2张卡是否都实际进入墓地
		if Duel.SendtoGrave(g,REASON_EFFECT)>0 and g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)==2 then
			-- 以效果原因让操作玩家抽1张卡
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end
