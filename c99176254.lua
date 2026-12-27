--青い涙の乙女
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：自己场上有连接怪兽存在，对方把怪兽特殊召唤的场合，以那之内的1只为对象才能发动。那只怪兽破坏，给与对方那个原本攻击力一半数值的伤害。
-- ②：这张卡在墓地存在的状态，自己或对方受到效果伤害的场合，把这张卡除外，以自己的墓地·除外状态的1张通常魔法卡为对象才能发动。那张卡在自己场上盖放。那张卡在这个回合不能发动。
local s,id,o=GetID()
-- 初始化蓝泪的处女的全部效果，注册墓地存在状态检测辅助效果（e0）、对方特召合并延迟触发的破坏并烧血发动效果（e1）以及墓地受效果伤害时除外自身盖放通常魔法的效果（e2）。
function s.initial_effect(c)
	-- 注册辅助效果e0，用于记录本卡在发生伤害事件前是否已经存在于墓地，防止与同一连锁内送墓的情况混淆。
	local e0=aux.AddThisCardInGraveAlreadyCheck(c)
	-- ①：自己场上有连接怪兽存在，对方把怪兽特殊召唤的场合，以那之内的1只为对象才能发动。那只怪兽破坏，给与对方那个原本攻击力一半数值的伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏效果"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_CUSTOM+id)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- 为本卡注册合并延迟事件，将同一连锁内对方多次特殊召唤成功的事件合并为一次自定义事件（EVENT_CUSTOM+id）供e1触发。
	aux.RegisterMergedDelayedEvent(c,id,EVENT_SPSUMMON_SUCCESS)
	-- ②：这张卡在墓地存在的状态，自己或对方受到效果伤害的场合，把这张卡除外，以自己的墓地·除外状态的1张通常魔法卡为对象才能发动。那张卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"盖放效果"
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DAMAGE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetLabelObject(e0)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.setcon)
	-- 设置e2的发动代价为将墓地中的这张卡以表侧表示除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- 过滤函数：判定怪兽c是否由对方玩家（1-tp）特殊召唤。
function s.cfilter(c,tp)
	return c:IsSummonPlayer(1-tp)
end
-- 过滤函数：判定怪兽c是否为表侧表示的连接怪兽。
function s.cfilter2(c)
	return c:IsType(TYPE_LINK) and c:IsFaceup()
end
-- e1的发动条件函数：确认本次合并事件中存在对方特殊召唤的怪兽，且自己怪兽区存在表侧表示的连接怪兽。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查事件组eg中是否有对方特召的怪兽，同时检查自己场上是否有表侧表示的连接怪兽。
	return eg:IsExists(s.cfilter,1,nil,tp) and Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_MZONE,0,1,nil)
end
-- 过滤函数：判定怪兽c是否仍在怪兽区且能够成为当前效果的对象。
function s.filter(c,e)
	return c:IsLocation(LOCATION_MZONE) and c:IsCanBeEffectTarget(e)
end
-- e1的目标函数：在发动条件检查与取对象时从事件组eg中选取1只怪兽作为对象，并登记破坏（CATEGORY_DESTROY）及可能的伤害（CATEGORY_DAMAGE）操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return eg:IsContains(chkc) and s.filter(chkc,e) end
	if chk==0 then return eg:IsExists(s.filter,1,nil,e) end
	-- 向玩家提示选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	local g=eg:FilterSelect(tp,s.filter,1,1,nil,e)
	-- 将选中的怪兽设定为当前连锁的对象。
	Duel.SetTargetCard(g)
	local tc=g:GetFirst()
	local dam=math.max(math.floor(tc:GetTextAttack()/2),0)
	-- 登记破坏对象怪兽tc的操作信息（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	if tc:IsFaceup() and dam>0 then
		-- 若对象表侧表示且原本攻击力一半大于0，则登记给与对方效果伤害（CATEGORY_DAMAGE）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
	end
end
-- e1的处理函数：确认对象仍与效果关联且为怪兽并将其破坏，破坏成功后给与对方该怪兽原本攻击力一半数值的效果伤害。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象与当前效果有关联、仍为怪兽类型，并且成功被效果破坏（返回值不为0）。
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		local atk=math.floor(tc:GetTextAttack()/2)
		if atk>0 then
			-- 给与对方数值为被破坏怪兽原本攻击力一半（向下取整）的效果伤害。
			Duel.Damage(1-tp,atk,REASON_EFFECT)
		end
	end
end
-- e2的发动条件函数：确认本次伤害为效果伤害（REASON_EFFECT），且本卡在伤害事件发生前已处于墓地而非同一效果送入墓地。
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local se=e:GetLabelObject():GetLabelObject()
	return bit.band(r,REASON_EFFECT)~=0 and (se==nil or e:GetHandler():GetReasonEffect()~=se)
end
-- 过滤函数：筛选处于表侧或可确认状态、类型为通常魔法（严格等于TYPE_SPELL）且能够盖放到场上的卡片。
function s.setfilter(c)
	return c:IsFaceupEx() and c:GetType()==TYPE_SPELL and c:IsSSetable()
end
-- e2的目标函数：检查并选择自己墓地·除外状态中的1张通常魔法卡作为对象，若来自墓地则登记离开墓地（CATEGORY_LEAVE_GRAVE）操作信息。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.setfilter(chkc) end
	-- 发动条件检查：确认自己墓地或除外区存在至少1张可作为对象盖放的通常魔法卡。
	if chk==0 then return Duel.IsExistingTarget(s.setfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 向玩家提示选择要盖放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从自己墓地·除外区选择1张满足s.setfilter条件的通常魔法卡作为对象。
	local g=Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 若所选对象位于墓地，则登记离开墓地（CATEGORY_LEAVE_GRAVE）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,g:GetCount(),0,0)
	end
end
-- e2的处理函数：确认对象仍与效果关联后将其盖放至自己场上，并附加本回合不能发动的效果限制。【真实缺陷·YGO329】Duel.SSet(tp,tc)未检查返回值即注册EFFECT_CANNOT_TRIGGER（见id 30）。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象通常魔法卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 【真实缺陷·YGO329】将对象通常魔法卡tc盖放至自己场上。错误原因：未检查Duel.SSet(tp,tc)的返回值（~=0或>0）就直接对tc注册EFFECT_CANNOT_TRIGGER。影响：若连锁处理中自己魔陷区被占满或受禁止盖放效果影响导致盖放失败，tc仍停留在墓地或除外区，EFFECT_CANNOT_TRIGGER会被错误附加到原区域的卡上。正确思路：改为if Duel.SSet(tp,tc)~=0 then后再创建并注册EFFECT_CANNOT_TRIGGER。
		Duel.SSet(tp,tc)
		-- 那张卡在这个回合不能发动。（通过给对象卡tc注册持续至回合结束的EFFECT_CANNOT_TRIGGER实现；因未检查Duel.SSet返回值，盖放失败时该效果会错误挂在原区域的tc上）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
