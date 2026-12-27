--聖騎士ペリノア
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：以这张卡装备的1张「圣剑」装备魔法卡和对方场上1只表侧表示怪兽为对象才能发动。那些卡破坏。那之后，自己从卡组抽1张。这个效果的发动后，直到回合结束时这张卡不能攻击。
function c5361816.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：以这张卡装备的1张「圣剑」装备魔法卡和对方场上1只表侧表示怪兽为对象才能发动。那些卡破坏。那之后，自己从卡组抽1张。这个效果的发动后，直到回合结束时这张卡不能攻击。（【真实缺陷】e1:SetCountLimit(1)误写成软一回合一次，漏传卡号5361816）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(5361816,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 【真实缺陷 / YGO263】卡文明文「这个卡名的效果1回合只能使用1次」（卡名硬一回合一次），但本行写成e1:SetCountLimit(1)（无卡密参数的软一回合一次）。实际影响：同回合内召唤第2只同名卡，或这张卡离场重返/变里侧再翻开后，会错误地允许再次发动该效果。正确思路：应补传卡号改为e1:SetCountLimit(1,5361816)。
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c5361816.destg)
	e1:SetOperation(c5361816.desop)
	c:RegisterEffect(e1)
end
-- 过滤条件：表侧表示、属于「圣剑」（0x207a）且包含在当前怪兽装备组g中的卡
function c5361816.desfilter(c,g)
	return c:IsFaceup() and c:IsSetCard(0x207a) and g:IsContains(c)
end
-- 目标函数：确认己方可抽1张卡且双方存在合法对象，分别选择这张卡装备的1张「圣剑」卡和对方场上1只表侧表示怪兽为对象并登记操作信息
function c5361816.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local g=e:GetHandler():GetEquipGroup()
	if chkc then return false end
	-- 检查己方是否可以以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 检查双方魔法陷阱区是否存在至少1张装备在这张卡上的「圣剑」卡可作为对象
		and Duel.IsExistingTarget(c5361816.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil,g)
		-- 检查对方怪兽区是否存在至少1只表侧表示怪兽可作为对象
		and Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要破坏的「圣剑」卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 选择这张卡装备的1张「圣剑」卡作为效果对象
	local g1=Duel.SelectTarget(tp,c5361816.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil,g)
	-- 提示玩家选择要破坏的对方怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 选择对方场上1只表侧表示怪兽作为效果对象
	local g2=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
	g1:Merge(g2)
	-- 登记本次连锁的操作信息：破坏选中的2张对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,2,0,0)
	-- 登记本次连锁的操作信息：己方抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理：破坏仍与效果有关联的对象卡，若至少破坏了1张则中断后抽1张卡；最后给这张卡施加直到回合结束时不能攻击的限制
function c5361816.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁所有对象卡并筛选出仍与效果有关联的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 若存在有效对象且成功破坏了至少1张卡，则继续执行后续抽卡处理
	if g:GetCount()>0 and Duel.Destroy(g,REASON_EFFECT)~=0 then
		-- 中断当前效果，使破坏处理与后续抽卡处理视为不同时进行
		Duel.BreakEffect()
		-- 己方以效果从卡组抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这个效果的发动后，直到回合结束时这张卡不能攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
