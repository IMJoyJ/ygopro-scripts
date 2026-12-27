--真竜皇V.F.D.
-- 效果：
-- 9星怪兽×2只以上
-- ①：1回合1次，把这张卡1个超量素材取除，宣言1个属性才能发动。这个回合，以下效果适用。这个效果在对方回合也能发动。
-- ●场上的表侧表示怪兽变成宣言的属性，宣言的属性的对方怪兽不能攻击，不能把效果发动。
-- ②：只要这张卡在怪兽区域存在，自己手卡的「真龙」怪兽的效果破坏的怪兽从对方场上也能选。
-- 【静态诊断核查：误报】YGO259 提示未检测到「真龙」字段代码（0xf9），实际属于 ygopro 合法的反向标记效果惯用法：本卡 e2 注册代号为 88581108 的玩家目标永续效果，由手卡「真龙」怪兽脚本自身调用 Duel.IsPlayerAffectedByEffect(tp,88581108) 来判定能否破坏对方场上怪兽，无需在本卡脚本内引用 0xf9
function c88581108.initial_effect(c)
	-- 注册超量召唤手续：使用 2 只以上（上限 99 只）9 星怪兽作为超量素材进行超量召唤
	aux.AddXyzProcedure(c,nil,9,2,nil,nil,99)
	c:EnableReviveLimit()
	-- ①：1回合1次，把这张卡1个超量素材取除，宣言1个属性才能发动。这个回合，以下效果适用。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(88581108,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetHintTiming(0,TIMING_DRAW_PHASE)
	e1:SetCost(c88581108.atcost)
	e1:SetTarget(c88581108.attg)
	e1:SetOperation(c88581108.atop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，自己手卡的「真龙」怪兽的效果破坏的怪兽从对方场上也能选。（以玩家目标效果代码 88581108 实现，供「真龙」怪兽脚本反向检测）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(88581108)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	c:RegisterEffect(e2)
end
-- ①效果发动代价：检查并取除这张卡的 1 个超量素材（REASON_COST）
function c88581108.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果发动目标检查与属性宣言：确认场上存在表侧表示怪兽，由玩家从全部属性中宣言 1 个并存入 e:SetLabel
function c88581108.attg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方怪兽区是否至少存在 1 只表侧表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 发送选择提示：请选择要宣言的属性
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)  --"请选择要宣言的属性"
	-- 让玩家从全部属性（ATTRIBUTE_ALL）中宣言 1 个属性
	local rc=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL)
	e:SetLabel(rc)
end
-- ①效果处理函数：注册直至回合结束为止的三个场地效果（改变全场属性、禁止对方该属性怪兽发动效果、禁止对方该属性怪兽攻击）
function c88581108.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ●场上的表侧表示怪兽变成宣言的属性，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetValue(e:GetLabel())
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 注册场地效果 e1：直至回合结束，双方怪兽区的表侧表示怪兽属性全部变成宣言的属性
	Duel.RegisterEffect(e1,tp)
	-- 宣言的属性的对方怪兽不能把效果发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetTargetRange(0,1)
	e2:SetLabel(e:GetLabel())
	e2:SetValue(c88581108.aclimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 注册玩家目标效果 e2：直至回合结束，禁止对方发动与宣言属性相同的怪兽效果
	Duel.RegisterEffect(e2,tp)
	-- 宣言的属性的对方怪兽不能攻击，
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_ATTACK)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetLabel(e:GetLabel())
	e3:SetTarget(c88581108.atktarget)
	e3:SetReset(RESET_PHASE+PHASE_END)
	-- 注册场地效果 e3：直至回合结束，禁止对方场上与宣言属性相同的怪兽进行攻击
	Duel.RegisterEffect(e3,tp)
end
-- 效果发动限制判定函数：若该连锁效果类型为怪兽效果且其发动卡具有宣言的属性，则禁止发动
function c88581108.aclimit(e,re,tp)
	local c=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and c:IsAttribute(e:GetLabel())
end
-- 攻击限制目标函数：匹配具有宣言属性的怪兽
function c88581108.atktarget(e,c)
	return c:IsAttribute(e:GetLabel())
end
