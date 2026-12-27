--P.U.N.K.JAM FEVER!
-- 效果：
-- 8星怪兽×2
-- 「朋克即兴狂热！」1回合1次也能在自己场上的「朋克」融合·同调怪兽上面重叠来超量召唤。这个卡名的①②的效果1回合各能使用1次。
-- ①：支付600基本分，把这张卡1个超量素材取除才能发动。自己抽1张。
-- ②：自己墓地有念动力族·3星怪兽存在，这张卡以外的怪兽的效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效并破坏。
local s,id,o=GetID()
-- 注册卡片初始化效果：添加通常及叠加超量召唤手续，并注册①抽卡起动效果与②无效并破坏的诱发即时效果（注意：第22行误写成 e1:SetDescription 覆盖了已注册的 e1 描述，导致 e2 缺少描述）。
function s.initial_effect(c)
	aux.AddXyzProcedure(c,nil,8,2,s.ovfilter,aux.Stringid(id,0),2,s.xyzop)  --"是否在「朋克」融合·同调怪兽上面重叠来超量召唤？"
	c:EnableReviveLimit()
	-- ①：支付600基本分，把这张卡1个超量素材取除才能发动。自己抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.drtg)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)
	-- ②：自己墓地有念动力族·3星怪兽存在，这张卡以外的怪兽的效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效并破坏。
	local e2=Effect.CreateEffect(c)
	-- 【脚本缺陷/YGO324】e1 已在第20行完成 RegisterEffect 注册，此处却误写为 e1:SetDescription(aux.Stringid(id,2))（应为 e2:SetDescription(aux.Stringid(id,2))）。实战中会导致①效果的描述被覆盖为“无效发动”，而②效果缺少效果描述；需将变量名改为 e2。
	e1:SetDescription(aux.Stringid(id,2))  --"无效发动"
	e2:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
end
-- 过滤条件：表侧表示的「朋克」（0x171）融合或同调怪兽，用于判定能否作为重叠超量召唤的素材。
function s.ovfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x171) and c:IsType(TYPE_FUSION+TYPE_SYNCHRO)
end
-- 叠加超量召唤的发动条件与使用登记：每回合最多只能进行1次在「朋克」融合·同调怪兽上重叠的超量召唤。
function s.xyzop(e,tp,chk)
	-- 检查本回合玩家 tp 是否尚未进行过此卡的重叠超量召唤（对应标识效果数为0）。
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	-- 为玩家 tp 注册回合结束重置的誓约标识效果，记录本回合已使用过叠加超量召唤。
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end
-- ①效果的发动代价：支付600基本分并取除这张卡的1个超量素材。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认这张卡能作为代价取除1个超量素材，且自己能够支付600基本分。
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) and Duel.CheckLPCost(tp,600) end
	-- 让玩家 tp 支付600基本分作为代价。
	Duel.PayLPCost(tp,600)
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果的对象/信息设置：确认自己可以抽1张卡，并将抽卡玩家与数量设为当前连锁信息。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认玩家 tp 当前是否能够通过效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为 tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为 1。
	Duel.SetTargetParam(1)
	-- 设置当前连锁的抽卡操作信息（预计由 tp 抽1张卡）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理：读取连锁的对象玩家与抽卡数量并执行抽卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出预先设定的对象玩家 p 与抽卡数量 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因抽 d 张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 墓地过滤条件：等级为3星的念动力族怪兽。
function s.cfilter(c)
	return c:IsLevel(3) and c:IsRace(RACE_PSYCHO)
end
-- ②效果的发动条件：当前连锁可被无效、自身未被战破、发动效果的是这张卡以外的怪兽，且自己墓地存在念动力族·3星怪兽。
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查连锁 ev 的发动能否被无效，且这张卡本身不处于已被战斗破坏的状态。
	return Duel.IsChainNegatable(ev) and not c:IsStatus(STATUS_BATTLE_DESTROYED)
		and re:GetHandler()~=c and re:IsActiveType(TYPE_MONSTER)
		-- 检查自己墓地是否存在至少1只满足 s.cfilter（3星·念动力族）的怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil)
end
-- ②效果的发动代价：检查并取除这张卡的1个超量素材。
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的发动信息设置：登记无效发动的操作信息，若目标卡可破坏且与原连锁相关联则一并登记破坏信息。
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的无效发动操作信息，对象为连锁发动的卡 eg。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置当前连锁的破坏操作信息，对象为连锁发动的卡 eg。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ②效果的处理：尝试使该怪兽效果的发动无效，若成功且原卡仍与该效果相关联则将其破坏。
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁 ev 的发动无效，若无效成功且引发连锁的卡仍与原效果 re 保持关联则继续执行破坏。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因破坏引发连锁 re 的那张卡。
		Duel.Destroy(re:GetHandler(),REASON_EFFECT)
	end
end
