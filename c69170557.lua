--CNo.40 ギミック・パペット－デビルズ・ストリングス
-- 效果：
-- 9星怪兽×3
-- ①：这张卡特殊召唤成功的场合发动。有线指示物放置的怪兽全部破坏，自己从卡组抽1张。那之后，给与对方这个效果破坏送去墓地的怪兽之内原本攻击力最高的怪兽的那个数值的伤害。
-- ②：1回合1次，把这张卡1个超量素材取除才能发动。给对方场上的表侧表示怪兽全部各放置1个线指示物。
function c69170557.initial_effect(c)
	-- 添加超量召唤手续：使用3只9星怪兽进行叠放超量召唤
	aux.AddXyzProcedure(c,nil,9,3)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤成功的场合发动。有线指示物放置的怪兽全部破坏，自己从卡组抽1张。那之后，给与对方这个效果破坏送去墓地的怪兽之内原本攻击力最高的怪兽的那个数值的伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69170557,0))  --"破坏"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c69170557.destg)
	e1:SetOperation(c69170557.desop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把这张卡1个超量素材取除才能发动。给对方场上的表侧表示怪兽全部各放置1个线指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69170557,1))  --"放置指示物"
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c69170557.ctcost)
	e2:SetTarget(c69170557.cttg)
	e2:SetOperation(c69170557.ctop)
	c:RegisterEffect(e2)
end
-- 登记这张卡的No.编号为40
aux.xyz_number[69170557]=40
c69170557.mentioned_counter={
	[0x1024]=true,
}
-- 定义①效果的破坏目标过滤函数：检查怪兽上是否放置有线指示物（0x1024）
function c69170557.desfilter(c)
	return c:GetCounter(0x1024)~=0
end
-- 定义①效果的目标函数：必发效果发动检测直接返回true，并登记破坏场上所有线指示物怪兽与自己抽1张的操作信息（注：未包含CATEGORY_DAMAGE，与SetCategory缺失CATEGORY_DAMAGE一致）
function c69170557.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方怪兽区中所有放置有线指示物的怪兽
	local g=Duel.GetMatchingGroup(c69170557.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置CATEGORY_DESTROY操作信息，登记将要破坏的怪兽组g及数量
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 设置CATEGORY_DRAW操作信息，登记自己从卡组抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义①效果的处理函数：破坏场上所有有线指示物的怪兽，若破坏成功则记录送去墓地的怪兽并抽1张；若抽卡成功且有破坏送墓的怪兽，则中止同时处理并给予对方其中原本攻击力最高数值的效果伤害
function c69170557.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时重新获取双方怪兽区中放置有线指示物的怪兽
	local g=Duel.GetMatchingGroup(c69170557.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 破坏有线指示物的怪兽；若实际破坏数为0则直接结束处理，不执行后续抽卡和伤害
	if Duel.Destroy(g,REASON_EFFECT)==0 then return end
	-- 从实际被破坏的卡片组中筛选出送去墓地的怪兽
	local og=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	-- 自己从卡组抽1张卡，且确认实际抽卡成功并且存在破坏送去墓地的怪兽
	if Duel.Draw(tp,1,REASON_EFFECT)~=0 and og:GetCount()>0 then
		-- 中断当前效果处理，使后续给予伤害的处理视为与破坏·抽卡不同时发生
		Duel.BreakEffect()
		local mg,matk=og:GetMaxGroup(Card.GetBaseAttack)
		if matk>0 then
			-- 给予对方等于破坏送墓怪兽中最高原本攻击力的效果伤害（真实脚本缺陷YGO402：e1:SetCategory仅写了CATEGORY_DESTROY+CATEGORY_DRAW，漏写CATEGORY_DAMAGE，会导致检测伤害分类的效果如材料龙等无法正确识别此效果包含伤害）
			Duel.Damage(1-tp,matk,REASON_EFFECT)
		end
	end
end
-- 定义②效果的发动代价函数：检查并取除这张卡的1个超量素材
function c69170557.ctcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义②效果的目标函数：检查对方场上是否存在至少1只可以放置线指示物（0x1024）的表侧表示怪兽
function c69170557.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：对方怪兽区须有至少1只可放置1个线指示物的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1024,1) end
end
-- 定义②效果的处理函数：获取对方场上所有可放置线指示物的表侧表示怪兽并逐一各放置1个线指示物
function c69170557.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方怪兽区中所有可以放置线指示物的怪兽组
	local g=Duel.GetMatchingGroup(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,nil,0x1024,1)
	local tc=g:GetFirst()
	while tc do
		tc:AddCounter(0x1024,1)
		tc=g:GetNext()
	end
end
