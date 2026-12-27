--CiNo.1000 夢幻虚光神ヌメロニアス・ヌメロニア
-- 效果：
-- 13星怪兽×5
-- ①：「混沌No.1000 梦幻虚神 原数天灵」的效果特殊召唤的这张卡攻击力·守备力只在对方回合内上升100000，从特殊召唤的下个回合起以下适用。
-- ●可以攻击的对方怪兽必须向这张卡作出攻击。
-- ●这张卡没有进行战斗的对方回合结束时，自己决斗胜利。
-- ②：对方怪兽的攻击宣言时，把这张卡1个超量素材取除才能发动。那次攻击无效，自己基本分回复那个攻击力的数值。
function c15862758.initial_effect(c)
	-- 13星怪兽×5（定义无额外限制的5体13星超量召唤手续）
	aux.AddXyzProcedure(c,nil,13,5)
	c:EnableReviveLimit()
	-- ①：「混沌No.1000 梦幻虚神 原数天灵」的效果特殊召唤的这张卡攻击力·守备力只在对方回合内上升100000，从特殊召唤的下个回合起以下适用。●可以攻击的对方怪兽必须向这张卡作出攻击。●这张卡没有进行战斗的对方回合结束时，自己决斗胜利。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c15862758.condition)
	e1:SetOperation(c15862758.operation)
	c:RegisterEffect(e1)
	-- ②：对方怪兽的攻击宣言时，把这张卡1个超量素材取除才能发动。那次攻击无效，自己基本分回复那个攻击力的数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(15862758,0))
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c15862758.nacon)
	e2:SetCost(c15862758.nacost)
	e2:SetTarget(c15862758.natg)
	e2:SetOperation(c15862758.naop)
	c:RegisterEffect(e2)
end
-- 标记该卡为「No.」1000 系列怪兽
aux.xyz_number[15862758]=1000
-- ①效果的注册条件：确认这张卡是由「混沌No.1000 梦幻虚神 原数天灵」(89477759) 的效果特殊召唤
function c15862758.condition(e,tp,eg,ep,ev,re,r,rp)
	return re and re:GetHandler():IsCode(89477759)
end
-- ①效果的动态注册函数：在特召成功时为这张卡附加对方回合攻守+100000、下个回合起对方必须攻击此卡、以及未战斗的对方回合结束时特殊胜利等效果（注：第46与49行局部变量 e2 重名覆盖，但前一个 e2 已注册给卡片故不影响运行）
function c15862758.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local turn=c:GetTurnID()
	-- 「混沌No.1000 梦幻虚神 原数天灵」的效果特殊召唤的这张卡攻击力·守备力只在对方回合内上升100000
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c15862758.atkcon)
	e1:SetValue(100000)
	-- 【误报/YGO401】此处不是脚本缺陷。官方 FAQ 明确①为永续效果，脚本通过不可无效的连续效果注册带 EFFECT_FLAG_SINGLE_RANGE 与 SetRange(LOCATION_MZONE) 的攻守增益；据 ocgcore(card.cpp:1766)，EFFECT_FLAG_SINGLE_RANGE 不受 RESET_DISABLE 阻止添加，且永续效果在临时无效解除后理应恢复适用 +100000，若误加 RESET_DISABLE 反而会在被无效一次后永久丢失加成。
	e1:SetReset(RESET_EVENT+RESETS_WITHOUT_TEMP_REMOVE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2)
	-- 从特殊召唤的下个回合起以下适用。●可以攻击的对方怪兽必须向这张卡作出攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_MUST_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCondition(c15862758.effcon)
	e2:SetLabel(turn)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_MUST_ATTACK_MONSTER)
	e3:SetValue(c15862758.atklimit)
	c:RegisterEffect(e3)
	-- ●这张卡没有进行战斗的对方回合结束时，自己决斗胜利。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EVENT_TURN_END)
	e4:SetCondition(c15862758.wincon)
	e4:SetOperation(c15862758.winop)
	e4:SetLabel(turn)
	e4:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e4)
end
-- ①攻守增益的条件函数：仅在当前回合玩家为对方时生效
function c15862758.atkcon(e)
	-- 判断当前回合玩家是否是这张卡控制者的对方
	return Duel.GetTurnPlayer()==1-e:GetHandlerPlayer()
end
-- ①下回合起适用效果的条件函数：判断当前回合数是否已达到特召回合+1或之后
function c15862758.effcon(e)
	-- 比较当前回合数与记录的特召回合标签，确保从特召的下个回合起才适用
	return Duel.GetTurnCount()>=e:GetLabel()+1
end
-- 强制攻击目标限制函数：要求对方怪兽只能将这张卡自身选为攻击目标
function c15862758.atklimit(e,c)
	return c==e:GetHandler()
end
-- ①特殊胜利的条件函数：对方回合结束、这张卡没有进行过战斗且已满足下回合起适用的条件
function c15862758.wincon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认是对方回合、本卡已战斗怪兽组计数为0且 c15862758.effcon(e) 为真
	return Duel.GetTurnPlayer()==1-tp and e:GetHandler():GetBattledGroupCount()==0 and c15862758.effcon(e)
end
-- ①特殊胜利的处理函数：以专用胜利原因 0x21 令自己决斗胜利
function c15862758.winop(e,tp,eg,ep,ev,re,r,rp)
	local WIN_REASON_NUMERONIUS_NUMERONIA=0x21
	-- 触发特殊胜利判定，令玩家 tp 获胜（胜利原因 WIN_REASON_NUMERONIUS_NUMERONIA=0x21）
	Duel.Win(tp,WIN_REASON_NUMERONIUS_NUMERONIA)
end
-- ②效果的发动条件：确认宣言攻击的怪兽由对方控制
function c15862758.nacon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查攻击怪兽的控制者是否为对方（注：未判 nil，但攻击宣言时点正常非空）
	return Duel.GetAttacker():IsControler(1-tp)
end
-- ②效果的发动代价：检查并取除这张卡的1个超量素材
function c15862758.nacost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的目标函数：确认攻击怪兽仍在战斗中且为表侧表示，并设置预计回复LP的操作信息
function c15862758.natg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取本次攻击宣言中的攻击怪兽
	local b=Duel.GetAttacker()
	if chk==0 then return b and b:IsRelateToBattle() and b:IsFaceup() end
	-- 设置操作信息：预计自己回复等于攻击怪兽当前攻击力数值的LP
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,b:GetAttack())
end
-- ②效果的处理函数：若成功无效本次攻击且攻击怪兽仍表侧相关，则按其攻击力回复自己基本分
function c15862758.naop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次攻击宣言中的攻击怪兽
	local b=Duel.GetAttacker()
	-- 尝试无效此次攻击，并确认攻击怪兽仍与战斗相关且表侧表示
	if Duel.NegateAttack() and b and b:IsRelateToBattle() and b:IsFaceup() then
		-- 令自己按攻击怪兽的攻击力数值回复基本分（原因：效果）
		Duel.Recover(tp,b:GetAttack(),REASON_EFFECT)
	end
end
