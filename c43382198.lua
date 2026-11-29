--魔獣の昂進
local s,id,o=GetID()
-- 注册这张永续魔法卡的发动效果，以及从卡组上方里侧除外5/10/15张卡来适用对应妨碍效果的起动效果。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的效果1回合只能使用1次。从自己卡组上面把5·10·15张卡里侧除外，以场上1只表侧表示怪兽为对象才能发动。根据作为代价除外的数量适用以下效果。●5张：那只怪兽的攻击力·守备力变成0。●10张：那只怪兽的效果无效。●15张：那只怪兽里侧除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.recost)
	e2:SetTarget(s.retg)
	e2:SetOperation(s.reop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选场上表侧表示且可以被自己里侧除外的怪兽。
function s.rmfilter(c,tp)
	return c:IsFaceup() and c:IsAbleToRemove(tp,POS_FACEDOWN)
end
-- 过滤函数：筛选场上表侧表示且攻击力和守备力不全为0的怪兽。
function s.tzfilter(c)
	return c:IsFaceup() and not (c:IsAttack(0) and c:IsDefense(0))
end
-- ①效果的发动代价函数：检查各档位（5/10/15张）的可行性，由玩家选择除外数量并将自己卡组上方对应数量的卡里侧除外。
function s.recost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方场上是否存在可作为「攻守变0」效果对象的表侧表示怪兽。
	local b1=Duel.IsExistingTarget(s.tzfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 检查自己卡组最上方5张卡是否全部能作为代价里侧除外。
		and Duel.GetDecktopGroup(tp,5):FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==5
	-- 检查双方场上是否存在可作为「效果无效」对象的表侧表示效果怪兽。
	local b2=Duel.IsExistingTarget(aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 检查自己卡组最上方10张卡是否全部能作为代价里侧除外。
		and Duel.GetDecktopGroup(tp,10):FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==10
	-- 检查双方场上是否存在可作为「里侧除外」对象的表侧表示怪兽。
	local b3=Duel.IsExistingTarget(s.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp)
		-- 检查自己卡组最上方15张卡是否全部能作为代价里侧除外。
		and Duel.GetDecktopGroup(tp,15):FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==15
	if chk==0 then return b1 or b2 or b3 end
	-- 弹出选项让玩家从可执行的除外数量（5张、10张或15张）中选择一项。
	local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,1),5},
			{b2,aux.Stringid(id,2),10},
			{b3,aux.Stringid(id,3),15})
	e:SetLabel(op)
	-- 禁止系统在接下来的操作后自动洗切卡组。
	Duel.DisableShuffleCheck()
	-- 获取自己卡组最上方对应所选数量（op张）的卡片组。
	local g=Duel.GetDecktopGroup(tp,op)
	-- 将获取到的卡组上方卡片以发动代价的形式里侧除外。
	Duel.Remove(g,POS_FACEDOWN,REASON_COST)
end
-- ①效果的目标设定函数：根据代价所选的除外数量，在双方怪兽区选择1只满足对应条件的表侧表示怪兽作为对象。
function s.retg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local op=e:GetLabel()
	if chkc then
		if op==5 then
			return chkc:IsLocation(LOCATION_MZONE) and s.tzfilter(chkc)
		elseif op==10 then
			-- 重选对象验证时，确认对象卡在怪兽区且仍为表侧表示未被无效的效果怪兽。
			return chkc:IsLocation(LOCATION_MZONE) and aux.NegateMonsterFilter(chkc)
		elseif op==15 then
			return chkc:IsLocation(LOCATION_MZONE) and s.rmfilter(chkc,tp)
		end
	end
	if chk==0 then return e:IsCostChecked() end
	if op==5 then
		-- 向自己玩家发送「请选择表侧表示的卡」的选择提示（5张档位）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 选择双方怪兽区1只攻击力或守备力不为0的表侧表示怪兽作为对象。
		local g=Duel.SelectTarget(tp,s.tzfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		-- 设置改变攻击力·守备力的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,g,1,0,0)
	elseif op==10 then
		-- 向自己玩家发送「请选择表侧表示的卡」的选择提示（10张档位）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 选择双方怪兽区1只未被无效的表侧表示效果怪兽作为对象。
		local g=Duel.SelectTarget(tp,aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		-- 设置无效怪兽效果的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
	elseif op==15 then
		-- 向自己玩家发送「请选择要除外的卡」的选择提示（15张档位）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 选择双方怪兽区1只可里侧除外的表侧表示怪兽作为对象。
		local g=Duel.SelectTarget(tp,s.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
		-- 设置除外卡片的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	end
end
-- ①效果的处理函数：确认对象怪兽仍与连锁相关后，根据所支付的代价数量执行攻守归0、效果无效或里侧除外处理。
function s.reop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	-- 获取本次效果选取的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
		if op==5 and tc:IsFaceup() then
			-- 那只怪兽的攻击力变成0。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetValue(0)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
			tc:RegisterEffect(e2)
		elseif op==10 and tc:IsFaceup() then
			if tc:IsCanBeDisabledByEffect(e,true) then
				-- 使与对象怪兽相关的连锁效果无效。
				Duel.NegateRelatedChain(tc,RESET_TURN_SET)
				-- 那只怪兽的效果无效。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
				-- 对象怪兽的效果无效化（直至变成里侧表示或离场）。
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2)
			end
		elseif op==15 then
			-- 将对象怪兽以效果形式里侧表示除外。
			Duel.Remove(tc,POS_FACEDOWN,REASON_EFFECT)
		end
	end
end
