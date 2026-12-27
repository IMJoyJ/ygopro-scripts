--Ga－P.U.N.K.ワイルド・ピッキング
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己的「朋克」怪兽和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽破坏。
-- ②：魔法与陷阱区域的这张卡被对方的效果破坏的场合才能发动。自己场上的全部「朋克」怪兽在这个回合不会被战斗破坏。
function c81192859.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己的「朋克」怪兽和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(81192859,0))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,81192859)
	e2:SetCondition(c81192859.descon)
	e2:SetTarget(c81192859.destg)
	e2:SetOperation(c81192859.desop)
	c:RegisterEffect(e2)
	-- ②：魔法与陷阱区域的这张卡被对方的效果破坏的场合才能发动。自己场上的全部「朋克」怪兽在这个回合不会被战斗破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(81192859,1))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(c81192859.limcon)
	e3:SetOperation(c81192859.limop)
	-- 【待核实裁定/YGO400 Info】e3是仅施加本回合战阶相关临时效果（EFFECT_INDESTRUCTABLE_BATTLE，RESET_PHASE+PHASE_END）的可选诱发效果（EFFECT_TYPE_TRIGGER_O），limcon未校验aux.bpcon或Duel.IsAbleToEnterBP()。按OCG对纯本回合战阶效果的常见防空发裁定（如和睦の使者等），先攻第1回合、跳过战阶回合、主要阶段2与结束阶段通常不可发动；不过核查官方数据库cid=16732补充说明，仅记载「可在伤害步骤发动」「需自己怪兽区有表侧「朋克」怪兽」，并无单独Q&A明示禁用阶段。若后续官方确认为遵循常见空发裁定，应补充兼容战阶内的aux.bpcon（不可直接只写IsAbleToEnterBP，否则战阶/伤步内反而返回false）。
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件函数：检查处于战斗中的我方怪兽是否为表侧「朋克」怪兽，以及对方战斗怪兽是否存在且与本次战斗关联，并暂存对方怪兽到LabelObject。
function c81192859.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己控制且正处于战斗中的怪兽。
	local ac=Duel.GetBattleMonster(tp)
	if not (ac and ac:IsFaceup() and ac:IsSetCard(0x171)) then return false end
	local bc=ac:GetBattleTarget()
	e:SetLabelObject(bc)
	return bc and bc:IsControler(1-tp) and bc:IsRelateToBattle()
end
-- 定义①效果的对象/操作信息函数：检查LabelObject中保存的对方怪兽是否存在，并登记破坏操作信息。
function c81192859.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetLabelObject()
	if chk==0 then return bc end
	-- 登记预计破坏对方战斗怪兽bc的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,bc,1,0,0)
end
-- 定义①效果的处理函数：确认对方怪兽bc仍由对方控制且与本次战斗关联后将其破坏。
function c81192859.desop(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetLabelObject()
	if bc and bc:IsControler(1-tp) and bc:IsRelateToBattle() then
		-- 将对方正在进行战斗的怪兽以效果原因破坏。
		Duel.Destroy(bc,REASON_EFFECT)
	end
end
-- 定义②效果的怪兽过滤函数：表侧表示且卡名含有「朋克」（0x171）的怪兽。
function c81192859.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x171)
end
-- 定义②效果的发动条件函数：这张卡在魔法与陷阱区域因对方效果被破坏，且自己怪兽区存在至少1只表侧表示的「朋克」怪兽。
function c81192859.limcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsReason(REASON_EFFECT) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
		-- 发动前校验：自己怪兽区至少存在1只表侧表示的「朋克」怪兽（对应官方裁定：需场上有表侧「朋克」怪兽才能发动）。
		and Duel.GetMatchingGroupCount(c81192859.cfilter,tp,LOCATION_MZONE,0,nil)>0
end
-- 定义②效果的处理函数：获取处理时自己场上全部表侧表示「朋克」怪兽，逐一赋予直到回合结束时不会被战斗破坏的效果（之后新出场的怪兽不受影响）。
function c81192859.limop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果处理时自己怪兽区全部表侧表示的「朋克」怪兽组。
	local g=Duel.GetMatchingGroup(c81192859.cfilter,tp,LOCATION_MZONE,0,nil)
	local tc=g:GetFirst()
	while tc do
		-- 自己场上的全部「朋克」怪兽在这个回合不会被战斗破坏。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(81192859,2))  --"「雅乐朋克野蛮弹奏」效果适用中"
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
end
