--No.40 ギミック・パペット－ヘブンズ・ストリングス
-- 效果：
-- 8星怪兽×2
-- ①：1回合1次，把这张卡1个超量素材取除才能发动。给这张卡以外的场上的表侧表示怪兽全部各放置1个线指示物。
-- ②：这张卡的①的效果把线指示物放置的场合，下次的对方结束阶段发动。有线指示物放置的怪兽全部破坏，给与对方破坏数量×500伤害。
function c75433814.initial_effect(c)
	-- 添加超量召唤手续：使用2只8星怪兽进行叠放召唤。
	aux.AddXyzProcedure(c,nil,8,2)
	c:EnableReviveLimit()
	-- ①：1回合1次，把这张卡1个超量素材取除才能发动。给这张卡以外的场上的表侧表示怪兽全部各放置1个线指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75433814,0))  --"放置指示物"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c75433814.ctcost)
	e1:SetTarget(c75433814.cttg)
	e1:SetOperation(c75433814.ctop)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的效果把线指示物放置的场合，下次的对方结束阶段发动。有线指示物放置的怪兽全部破坏，给与对方破坏数量×500伤害。【缺陷/YGO402】e2 未调用 SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(75433814,1))  --"破坏并伤害"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c75433814.descon)
	e2:SetTarget(c75433814.destg)
	e2:SetOperation(c75433814.desop)
	c:RegisterEffect(e2)
end
-- 记录该卡为「No.40」怪兽（用于号码怪兽相关效果判定）。
aux.xyz_number[75433814]=40
c75433814.mentioned_counter={
	[0x1024]=true,
}
-- ①效果的代价函数：检查并取除这张卡的1个超量素材作为发动代价。
function c75433814.ctcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果的发动检查函数：检查这张卡以外的场上是否存在可放置线指示物的表侧表示怪兽。
function c75433814.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方怪兽区除这张卡自身外，至少有1只可以放置1个线指示物(0x1024)的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler(),0x1024,1) end
end
-- ①效果的结算处理函数：给这张卡以外全场所有可放置线指示物的表侧表示怪兽各放1个线指示物，并为自身注册触发下次对方结束阶段②效果的标识。
function c75433814.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区除仍与本效果有联系的自身外，所有可以放置1个线指示物(0x1024)的怪兽组。
	local g=Duel.GetMatchingGroup(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,aux.ExceptThisCard(e),0x1024,1)
	local tc=g:GetFirst()
	while tc do
		tc:AddCounter(0x1024,1)
		tc=g:GetNext()
	end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		c:RegisterFlagEffect(75433814,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN,0,1)
	end
end
-- ②效果的发动条件函数：检查自身带有①效果设置的标识且当前处于对方回合。
function c75433814.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认这张卡仍带有标识效果(75433814)且当前回合玩家不是自己（即对方结束阶段）。
	return e:GetHandler():GetFlagEffect(75433814)~=0 and Duel.GetTurnPlayer()~=tp
end
-- ②效果的破坏对象过滤函数：检查怪兽是否放置有线指示物(0x1024)。
function c75433814.desfilter(c)
	return c:GetCounter(0x1024)~=0
end
-- ②效果的目标检查与操作信息设置函数：确认场上有放置线指示物的怪兽并登记破坏与伤害操作信息。
function c75433814.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查双方怪兽区至少存在1只放置有线指示物的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c75433814.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 获取双方怪兽区所有放置有线指示物的怪兽组。
	local g=Duel.GetMatchingGroup(c75433814.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置当前连锁的操作信息：声明将破坏所有带线指示物的怪兽 g。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 设置当前连锁的操作信息：声明将给与对方相当于怪兽数量×500的伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,g:GetCount()*500)
end
-- ②效果的结算处理函数：破坏所有放置有线指示物的怪兽，并按实际破坏数量×500给与对方效果伤害。
function c75433814.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时重新获取双方怪兽区所有放置有线指示物的怪兽组。
	local g=Duel.GetMatchingGroup(c75433814.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 按效果破坏这些怪兽并记录实际破坏数量 ct。【真实缺陷/YGO402】e2 虽在 destg 调用了 SetOperationInfo，但在 initial_effect 中漏写了 SetCategory，缺少 CATEGORY_DESTROY，影响基于 IsHasCategory 的效果检测；应补充 e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)。
	local ct=Duel.Destroy(g,REASON_EFFECT)
	-- 按实际破坏数量 ct×500 给与对方效果伤害。【真实缺陷/YGO402】e2 在 initial_effect 中漏写了 SetCategory，缺少 CATEGORY_DAMAGE，影响基于 IsHasCategory 的效果检测；应补充 e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)。
	Duel.Damage(1-tp,ct*500,REASON_EFFECT)
end
