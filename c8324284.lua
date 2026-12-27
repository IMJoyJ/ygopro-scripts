--死霊の盾
-- 效果：
-- ①：对方怪兽的攻击宣言时1次，从自己墓地把1只恶魔族·不死族怪兽除外才能发动。那次攻击无效。
-- ②：1回合1次，要让卡破坏的效果由对方发动时，从自己墓地把1只恶魔族·不死族怪兽除外才能发动。那个发动无效。
-- ③：自己·对方的结束阶段，恶魔族·不死族怪兽不在自己场上存在的场合发动。这张卡送去墓地。
local s,id,o=GetID()
-- 初始化卡片「死灵之盾」的全部效果：e1永续陷阱卡片发动入口、e2攻击宣言无效攻击、e3连锁破坏效果使其发动无效（注：e3缺少伤害步骤标志，详见id 4诊断说明）、e4结束阶段自送墓。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：对方怪兽的攻击宣言时1次，从自己墓地把1只恶魔族·不死族怪兽除外才能发动。那次攻击无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"攻击无效"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetCondition(s.condition)
	e2:SetCost(s.cost)
	e2:SetOperation(s.activate)
	c:RegisterEffect(e2)
	-- ②：1回合1次，要让卡破坏的效果由对方发动时，从自己墓地把1只恶魔族·不死族怪兽除外才能发动。那个发动无效。（注：e3未设置EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL，详见id 4诊断说明）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"发动无效"
	e3:SetCategory(CATEGORY_NEGATE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_SZONE)
	-- 【真实脚本缺陷 / YGO364】经查Konami官方FAQ（cid=20391），「死灵之盾」②效果明确裁定为“ダメージステップでも発動できます”（伤害步骤中也能发动）。但e3未设置EFFECT_FLAG_DAMAGE_STEP与EFFECT_FLAG_DAMAGE_CAL标志，导致在伤害步骤中对方发动包含破坏的效果时无法连锁发动e3。正确写法：补充e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)。
	e3:SetCode(EVENT_CHAINING)
	e3:SetCountLimit(1)
	e3:SetCondition(s.negcon)
	e3:SetCost(s.cost)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
	-- ③：自己·对方的结束阶段，恶魔族·不死族怪兽不在自己场上存在的场合发动。这张卡送去墓地。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"送去墓地"
	e4:SetCategory(CATEGORY_TOGRAVE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(s.tgcon)
	e4:SetTarget(s.tgtg)
	e4:SetOperation(s.tgop)
	c:RegisterEffect(e4)
end
-- 定义①效果的发动条件函数condition：仅在对方怪兽攻击宣言时才能发动。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前攻击怪兽的控制者是否为对方玩家1-tp。
	return Duel.GetAttacker():IsControler(1-tp)
end
-- 定义代价过滤函数cfilter：筛选种族为恶魔族或不死族且可作为代价除外的卡片。
function s.cfilter(c)
	return c:IsRace(RACE_FIEND+RACE_ZOMBIE) and c:IsAbleToRemoveAsCost()
end
-- 定义①②效果共用的代价函数cost：检查自己墓地存在符合条件的怪兽，选择1只表侧除外作为发动代价。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查条件：自己墓地中存在至少1只可作为代价除外的恶魔族·不死族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向玩家tp发送提示消息：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从自己墓地选择1只满足cfilter的恶魔族·不死族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 以代价原因将选中的怪兽g表侧表示除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义①效果的处理函数activate：使当前那次攻击无效。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使当前这次攻击无效。
	Duel.NegateAttack()
end
-- 定义②效果的发动条件函数negcon：检查当前连锁项ev是否由对方发动且包含CATEGORY_DESTROY（让卡破坏）操作信息。
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁项ev中关于CATEGORY_DESTROY的操作信息（ex为是否存在该类操作）。
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	return ex and rp==1-tp
end
-- 定义②效果的对象/处理检查函数negtg：设置发动无效的操作信息并向对方提示选择了本效果。
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：使连锁项eg（1张）的发动无效。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 向对方玩家1-tp提示自己选择了发动无效效果的描述文本。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- 定义②效果的处理函数negop：使连锁项ev的发动无效。
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁编号为ev的效果发动无效。
	Duel.NegateActivation(ev)
end
-- 定义③效果的发动条件函数tgcon：检查自己怪兽区是否不存在表侧表示的恶魔族·不死族怪兽。
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 使用aux.AND组合Card.IsFaceup与Card.IsRace，检查自己怪兽区不存在表侧表示的恶魔族或不死族怪兽。
	return not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsRace),tp,LOCATION_MZONE,0,1,nil,RACE_FIEND+RACE_ZOMBIE)
end
-- 定义③效果的检查函数tgtg：必发效果返回true，设置将自身送去墓地的操作信息并向对方提示。
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：将效果持有者自身（1张）送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,e:GetHandler(),1,0,0)
	-- 向对方玩家1-tp提示自己选择了送去墓地效果的描述文本。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- 定义③效果的处理函数tgop：若自身仍与效果相关联且表侧表示，则以效果原因将自身送去墓地。
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 以效果原因将这张卡自身送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
	end
end
