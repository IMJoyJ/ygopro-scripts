--邪狂神の使い
-- 效果：
-- 对方的准备阶段时只有1次，可以把自己墓地存在的暗属性怪兽任意数量从游戏中除外。直到结束阶段时，这张卡的守备力上升这个效果除外的怪兽数量×500的数值。
function c33455338.initial_effect(c)
	-- 对方的准备阶段时只有1次，可以把自己墓地存在的暗属性怪兽任意数量从游戏中除外。直到结束阶段时，这张卡的守备力上升这个效果除外的怪兽数量×500的数值。（存在多处真实缺陷：据官方补足信息，除外与守备力上升为同时进行的效果处理而非代价，但脚本误将除外写在atkcost并设为REASON_COST；第6-7行描述误作“攻击上升”且Category误设CATEGORY_ATKCHANGE而漏设CATEGORY_DEFCHANGE/CATEGORY_REMOVE；第37行守备力变化缺少RESET_DISABLE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33455338,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetCountLimit(1)
	e1:SetCondition(c33455338.atkcon)
	e1:SetCost(c33455338.atkcost)
	e1:SetOperation(c33455338.atkop)
	c:RegisterEffect(e1)
end
-- 发动条件检查：当前必须是对方回合的准备阶段
function c33455338.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是效果控制者tp（即处于对方回合）
	return Duel.GetTurnPlayer()~=tp
end
-- 筛选函数：判断卡片是否为暗属性且可作为代价除外（缺陷：官方裁定本效果的除外是效果处理而非代价，应使用IsAbleToRemove()而非IsAbleToRemoveAsCost()）
function c33455338.filter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToRemoveAsCost()
end
-- 将墓地暗属性怪兽除外并把数量存入Label（严重缺陷：据官方补足信息，除外暗属性怪兽与守备力上升是同时进行的效果处理而非代价，不应写在SetCost中以REASON_COST执行，否则效果发动被无效时怪兽也会被错误除外，且会被禁止作为代价除外等效果误限）
function c33455338.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1张可作为代价除外的暗属性怪兽（缺陷：此处按代价判定，与官方裁定除外属效果处理不符，应移至target检查IsAbleToRemove）
	if chk==0 then return Duel.IsExistingMatchingCard(c33455338.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动玩家tp发送选择提示，提示内容为「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从自己墓地选择1至99张符合filter条件的暗属性怪兽
	local g=Duel.SelectMatchingCard(tp,c33455338.filter,tp,LOCATION_GRAVE,0,1,99,nil)
	e:SetLabel(g:GetCount())
	-- 将所选怪兽以表侧表示按代价原因（REASON_COST）除外（缺陷：据官方裁定应为效果处理并使用REASON_EFFECT，与守备力上升同时处理）
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 效果处理函数：若自身仍与效果保持联系且为表侧表示，按之前Label记录的除外数量×500提升自身守备力直到结束阶段（缺陷：未在此处执行除外处理；且第37行缺少RESET_DISABLE）
function c33455338.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 直到结束阶段时，这张卡的守备力上升这个效果除外的怪兽数量×500的数值。（注：官方说明此处的“结束阶段时”按“回合结束时”处理；且第37行SetReset缺少RESET_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_DEFENSE)
		e1:SetValue(e:GetLabel()*500)
		-- 【真实缺陷 YGO401】仅作用于自身的守备力变化效果未包含RESET_DISABLE；按官方FAQ 18191，自身发动效果改变自身守备力在受到无限泡影/效果遮蒙者/技能抽取等无效时适用应永久消失，缺少RESET_DISABLE会在技抽离场或结束阶段无效先于本效果解除时导致守备力错误回弹。应在SetReset中补充+RESET_DISABLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
