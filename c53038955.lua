--波動の超魔導剣士－ブラック・パラディン
local s,id,o=GetID()
-- 初始化卡片效果，设定苏生限制与融合召唤手续（卡号46986414怪兽+7星以上怪兽1只），并注册融合限定召唤条件(e1)、全怪兽攻击(e2)、根据场上其他怪兽数量加攻(e3)、1回合1次无效对方魔法效果并可选炸卡(e4)以及阻止被自身破坏送墓的卡发动效果(e5)。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张卡添加融合召唤手续：需要卡号为46986414的怪兽1只和满足s.mfilter条件（7星以上）的怪兽1只作为融合素材，允许使用融合素材替代怪兽及常规融合召唤。
	aux.AddFusionProcCodeFun(c,46986414,s.mfilter,1,true,true)
	-- 这张卡不用融合召唤不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤限制值为aux.fuslimit，限定只能通过融合召唤方式特殊召唤。
	e1:SetValue(aux.fuslimit)
	c:RegisterEffect(e1)
	-- 这张卡可以向对方怪兽全部各作1次攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_ATTACK_ALL)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ①：这张卡的攻击力上升场上其他的怪兽数量×500。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(s.atkval)
	c:RegisterEffect(e3)
	-- ②：1回合1次，对方把魔法卡的效果发动时才能发动。那个效果无效。那之后，可以选场上1张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))
	e4:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(s.discon)
	e4:SetTarget(s.distg)
	e4:SetOperation(s.disop)
	c:RegisterEffect(e4)
	-- ③：只要这张卡在怪兽区域存在，被这张卡战斗或者效果破坏送去墓地的卡不能发动效果。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_DESTROYED)
	e5:SetRange(LOCATION_MZONE)
	e5:SetOperation(s.checkop)
	c:RegisterEffect(e5)
end
-- 融合素材过滤函数：筛选等级7以上的怪兽。
function s.mfilter(c)
	return c:IsLevelAbove(7)
end
-- e3的攻击力增益数值计算函数：统计场上除这张卡以外的怪兽数量并乘以500。
function s.atkval(e,c)
	-- 计算双方怪兽区域除这张卡c以外的所有怪兽数量，乘以500作为攻击力上升值返回。
	return Duel.GetMatchingGroupCount(aux.TRUE,0,LOCATION_MZONE,LOCATION_MZONE,c)*500
end
-- e4的发动条件检查：确认是由对方发动的魔法卡效果，且该连锁的效果可以被无效。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断连锁发动玩家为对方、发动效果属于魔法卡且该连锁效果可以被无效。
	return ep==1-tp and re:IsActiveType(TYPE_SPELL) and Duel.IsChainDisablable(ev)
end
-- e4的效果目标设置函数：登记当前连锁将无效对方发动的魔法效果的操作信息。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：使触发该连锁的1张卡的效果无效。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- e4的效果处理函数：无效对方的魔法卡效果，若成功且场上存在卡，可选择是否破坏场上1张卡。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使对方连锁ev的效果无效，若无效成功则继续后续处理。
	if Duel.NegateEffect(ev) then
		-- 获取双方场上所有卡组成的卡片组fg。
		local fg=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
		-- 检查场上是否有卡，并询问自己是否要选择场上1张卡破坏。
		if fg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
			-- 中断当前效果，使之后的破坏处理与前面的无效效果视为不同时进行。
			Duel.BreakEffect()
			-- 向自己发送“请选择要破坏的卡”的选择提示消息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local g=fg:Select(tp,1,1,nil)
			if #g>0 then
				-- 为选出的卡片组g显示被选中的动画提示。
				Duel.HintSelection(g)
				-- 将选出的那1张卡以效果破坏。
				Duel.Destroy(g,REASON_EFFECT)
			end
		end
	end
end
-- e5的连续事件处理函数：遍历本次被破坏的卡，对因这张卡的战斗或效果破坏而送去墓地的卡附加不能发动效果的限制。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local res=false
	while tc do
		if tc:IsLocation(LOCATION_GRAVE) and (tc:GetReasonCard()==e:GetHandler() or (tc:IsReason(REASON_EFFECT) and re:GetHandler()==e:GetHandler()))
		and tc:IsReason(REASON_DESTROY) then
			-- 被这张卡战斗或者效果破坏送去墓地的卡不能发动效果。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,2))
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			e1:SetCode(EFFECT_CANNOT_TRIGGER)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1,true)
			res=true
		end
		tc=eg:GetNext()
	end
	if res then
		-- 当至少有1张卡被施加了禁止发动效果的限制时，在客户端显示这张卡的卡图提示。
		Duel.Hint(HINT_CARD,0,id)
	end
end
