--No.88 ギミック・パペット－デステニー・レオ
-- 效果：
-- 8星怪兽×3
-- 这张卡有3个命运指示物被放置时，自己决斗胜利。
-- ①：1回合1次，自己的魔法与陷阱区域没有卡存在的场合才能发动。这张卡1个超量素材取除，给这张卡放置1个命运指示物。这个效果发动的回合，自己不能进行战斗阶段。
function c48995978.initial_effect(c)
	c:EnableCounterPermit(0x2b)
	-- 设置超量召唤手续：使用3只8星怪兽进行超量召唤（对应卡文「8星怪兽×3」）
	aux.AddXyzProcedure(c,nil,8,3)
	c:EnableReviveLimit()
	-- ①：1回合1次，自己的魔法与陷阱区域没有卡存在的场合才能发动。这张卡1个超量素材取除，给这张卡放置1个命运指示物。这个效果发动的回合，自己不能进行战斗阶段。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48995978,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c48995978.condition)
	e1:SetCost(c48995978.cost)
	e1:SetTarget(c48995978.target)
	e1:SetOperation(c48995978.operation)
	c:RegisterEffect(e1)
	-- 这张卡有3个命运指示物被放置时，自己决斗胜利。（此效果属于卡片规定的特殊胜利条件，不入连锁、不能被无效也不可复制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_ADJUST)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetOperation(c48995978.winop)
	c:RegisterEffect(e2)
end
-- 在aux.xyz_number表中登记本卡的「No.」编号为88
aux.xyz_number[48995978]=88
c48995978.mentioned_counter={
	[0x2b]=true,
}
-- 定义条件辅助过滤函数：筛选处于自己通常魔法与陷阱区域（序号0-4，排除场地魔法区序号5）的卡片
function c48995978.filter(c)
	return c:GetSequence()<5
end
-- ①效果的发动条件函数：确认自己的魔法与陷阱区域（序号0-4）没有任何卡存在
function c48995978.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔法与陷阱区域（序号0-4）不存在任何卡片
	return not Duel.IsExistingMatchingCard(c48995978.filter,tp,LOCATION_SZONE,0,1,nil)
end
-- ①效果的发动代价函数（cost）：确认当前处于主要阶段1，并在发动时施加本回合不能进行战斗阶段的誓约效果
function c48995978.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查当前是否处于主要阶段1（因一旦进入过战斗阶段即不能再于主要阶段2发动）
	if chk==0 then return Duel.GetCurrentPhase()==PHASE_MAIN1 end
	-- 这个效果发动的回合，自己不能进行战斗阶段。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BP)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向当前玩家tp注册本回合不能进入战斗阶段的誓约效果e1
	Duel.RegisterEffect(e1,tp)
end
-- ①效果的发动合法性检查与操作信息函数：确认自身可取除1个超量素材且可以放置1个命运指示物，并登记指示物操作信息
function c48995978.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
		and e:GetHandler():IsCanAddCounter(0x2b,1) end
	-- 登记效果处理信息：预计放置1个命运指示物（0x2b）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x2b)
end
-- ①效果的处理函数（operation）：若自身仍表侧表示且与效果关联，则取除1个超量素材并放置1个命运指示物（注意第56行存在LUA108真实缺陷）
function c48995978.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实缺陷 / LUA108】此处直接将Card.RemoveOverlayCard的返回值用作布尔条件，但Lua中数值0也为真。经核实ocgcore libcard.cpp:1616及operations.cpp:804-806，无法取除超量素材时（例如连锁中被对方效果取除最后一个素材），RemoveOverlayCard返回整数0而非false/nil，导致if条件依然成立，仍然会执行c:AddCounter(0x2b,1)白嫖命运指示物甚至非法触发特殊胜利。应改为c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)>0（或~=0）
	if c:IsRelateToEffect(e) and c:IsFaceup() and c:RemoveOverlayCard(tp,1,1,REASON_EFFECT) then
		c:AddCounter(0x2b,1)
	end
end
-- 特殊胜利条件的检测函数（winop）：每当EVENT_ADJUST时检查本卡命运指示物数量是否为3，若是则宣告控制者tp决斗胜利
function c48995978.winop(e,tp,eg,ep,ev,re,r,rp)
	local WIN_REASON_DESTINY_LEO=0x17
	local c=e:GetHandler()
	if c:GetCounter(0x2b)==3 then
		-- 宣告控制者tp以WIN_REASON_DESTINY_LEO（0x17）赢得决斗
		Duel.Win(tp,WIN_REASON_DESTINY_LEO)
	end
end
