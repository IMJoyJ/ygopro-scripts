--漆黒のパワーストーン
-- 效果：
-- 这张卡发动的场合，给这张卡放置3个魔力指示物来发动。
-- ①：自己回合1次，以可以放置魔力指示物的场上1张其他卡为对象才能发动。这张卡1个魔力指示物取除，给作为对象的卡放置1个魔力指示物。
-- ②：这张卡的魔力指示物全部被取除的场合这张卡破坏。
function c34029630.initial_effect(c)
	c:EnableCounterPermit(0x1)
	-- 注册永续单卡效果e1：声明本卡允许放置魔力指示物（0x1），并限定仅在魔陷区处于连锁中时满足条件（对应卡文「这张卡发动的场合，给这张卡放置3个魔力指示物来发动」的底层前提）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_COUNTER_PERMIT+0x1)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCondition(c34029630.ctpermit)
	c:RegisterEffect(e1)
	-- 对应效果原文：「这张卡发动的场合，给这张卡放置3个魔力指示物来发动。」并在发动时可选同时执行①效果：「自己回合1次，以可以放置魔力指示物的场上1张其他卡为对象才能发动。这张卡1个魔力指示物取除，给作为对象的卡放置1个魔力指示物。」
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetTarget(c34029630.target)
	e2:SetOperation(c34029630.operation)
	c:RegisterEffect(e2)
	-- 对应效果原文：「①：自己回合1次，以可以放置魔力指示物的场上1张其他卡为对象才能发动。这张卡1个魔力指示物取除，给作为对象的卡放置1个魔力指示物。」
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(34029630,1))  --"指示物转移"
	e3:SetCategory(CATEGORY_COUNTER)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetCountLimit(1)
	e3:SetCondition(c34029630.condition)
	e3:SetTarget(c34029630.target2)
	e3:SetOperation(c34029630.operation)
	c:RegisterEffect(e3)
	-- 对应效果原文：「②：这张卡的魔力指示物全部被取除的场合这张卡破坏。」
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EFFECT_SELF_DESTROY)
	e4:SetCondition(c34029630.descon)
	c:RegisterEffect(e4)
end
c34029630.mentioned_counter={
	[0x1]=true,
}
-- 判断指示物允许条件：只有当本卡位于魔法与陷阱区域且正处于连锁中（STATUS_CHAINING）时，才允许放置魔力指示物（确保只能在发动时放上3个）
function c34029630.ctpermit(e)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_SZONE) and c:IsStatus(STATUS_CHAINING)
end
-- 卡的发动时的目标函数：发动检查时确认能否给本卡放3个魔力指示物，通过后立即放上3个，并询问玩家是否在自己回合立即发动①的指示物转移效果（注意第49行chkc分支存在缺失自身排除的缺陷）
function c34029630.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真缺陷/YGO304】对象转移校验 `if chkc then` 缺少自身排除（应补上 `and chkc~=e:GetHandler()`）；与卡文「场上1张其他卡」及同函数 `IsExistingTarget`/`SelectTarget` 排除 `c` 不一致。实战中若对方发动「暗迁士」等转移对象的效果，可能将对象错误转移至本卡自身。
	if chkc then return chkc:IsOnField() and c34029630.filter(chkc) end
	local c=e:GetHandler()
	-- 发动可行性检查：确认当前玩家能否向本卡放置3个魔力指示物（0x1）
	if chk==0 then return Duel.IsCanAddCounter(tp,0x1,3,c) end
	c:AddCounter(0x1,3)
	-- 检查当前是否为自己回合，且本卡能否因效果被取除1个魔力指示物
	if Duel.GetTurnPlayer()==tp and c:IsCanRemoveCounter(tp,0x1,1,REASON_EFFECT)
		-- 检查场上是否存在除本卡自身外的至少1张可作为对象且能放置魔力指示物的表侧卡
		and Duel.IsExistingTarget(c34029630.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c)
		-- 弹出提示询问玩家是否在发动本卡的同时直接适用①的指示物转移效果
		and Duel.SelectYesNo(tp,aux.Stringid(34029630,0)) then  --"是否现在使用「漆黑的能量石」的效果？"
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		-- 发送选卡提示：「请选择要放置指示物的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)  --"请选择要放置指示物的卡"
		-- 让玩家选择场上除本卡以外的1张可放置魔力指示物的表侧卡作为效果对象
		Duel.SelectTarget(tp,c34029630.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c)
		c:RegisterFlagEffect(34029630,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	else
		e:SetProperty(0)
	end
end
-- ①效果及发动时可选转移的共通处理：若对象仍与效果关联、本卡可取除1个魔力指示物且对象可放置1个魔力指示物，则从本卡取除1个并给对象放置1个魔力指示物
function c34029630.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中指定的唯一对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and c:IsCanRemoveCounter(tp,0x1,1,REASON_EFFECT) and tc:IsCanAddCounter(0x1,1) then
		c:RemoveCounter(tp,0x1,1,REASON_EFFECT)
		tc:AddCounter(0x1,1)
	end
end
-- ①效果的发动条件函数：限定仅在自己回合才能发动
function c34029630.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为效果控制者（自己回合）
	return Duel.GetTurnPlayer()==tp
end
-- 目标卡筛选函数：表侧表示且当前能够放置至少1个魔力指示物（0x1）
function c34029630.filter(c)
	return c:IsFaceup() and c:IsCanAddCounter(0x1,1)
end
-- ①效果（e3）的目标函数：检查本回合未在发动时使用过转移效果（FlagEffect==0）、本卡可取除1个指示物且场上存在其他合法对象，然后选择1张其他卡作为对象（注意第79行chkc分支存在缺失自身排除的缺陷）
function c34029630.target2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真缺陷/YGO304】对象转移校验 `if chkc then` 缺少自身排除（应补上 `and chkc~=e:GetHandler()`）；与卡文「场上1张其他卡」及同函数 `IsExistingTarget`/`SelectTarget` 排除自身不一致。实战中若对方发动「暗迁士」等转移对象的效果，可能将对象错误转移至本卡自身。
	if chkc then return chkc:IsOnField() and c34029630.filter(chkc) end
	if chk==0 then return e:GetHandler():GetFlagEffect(34029630)==0 and e:GetHandler():IsCanRemoveCounter(tp,0x1,1,REASON_EFFECT)
		-- 检查场上是否存在除本卡自身外的至少1张符合filter且可成为对象的卡
		and Duel.IsExistingTarget(c34029630.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 发送选卡提示：「请选择要放置魔力指示物的卡」
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(34029630,2))  --"请选择要放置魔力指示物的卡"
	-- 让玩家选择场上除本卡以外的1张可放置魔力指示物的表侧卡作为效果对象
	Duel.SelectTarget(tp,c34029630.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
end
-- ②效果的自我破坏条件：当本卡身上的魔力指示物（0x1）数量为0时触发自我破坏
function c34029630.descon(e)
	return e:GetHandler():GetCounter(0x1)==0
end
