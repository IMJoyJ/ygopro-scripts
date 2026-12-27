--H－C クレイヴソリッシュ
-- 效果：
-- 战士族4星怪兽×2
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：对方不能选择其他怪兽作为攻击对象。
-- ②：把基本分支付到变成500基本分才能发动。这个回合的战斗阶段开始时，选自己场上1只怪兽把攻击力变成2倍。
-- ③：对方怪兽进行战斗的攻击宣言时，把这张卡1个超量素材取除，以对方场上1只表侧表示怪兽为对象才能发动。这张卡的攻击力直到回合结束时上升那只怪兽的攻击力数值。
local s,id,o=GetID()
-- 注册超量召唤手续、苏生限制以及①②③三个效果。
function c97453744.initial_effect(c)
	-- 战士族4星怪兽×2。
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_WARRIOR),4,2)
	c:EnableReviveLimit()
	-- ①：对方不能选择其他怪兽作为攻击对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetValue(c97453744.atklimit)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把基本分支付到变成500基本分才能发动。这个回合的战斗阶段开始时，选自己场上1只怪兽把攻击力变成2倍。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(97453744,0))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,97453744)
	e2:SetCondition(c97453744.dbcon)
	e2:SetCost(c97453744.dbcost)
	e2:SetOperation(c97453744.dbop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：对方怪兽进行战斗的攻击宣言时，把这张卡1个超量素材取除，以对方场上1只表侧表示怪兽为对象才能发动。这张卡的攻击力直到回合结束时上升那只怪兽的攻击力数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(97453744,1))
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,97453744+o)
	e3:SetCondition(c97453744.upcon)
	e3:SetCost(c97453744.upcost)
	e3:SetTarget(c97453744.uptg)
	e3:SetOperation(c97453744.upop)
	c:RegisterEffect(e3)
end
-- 攻击对象限制判定：除这张卡自身外的所有怪兽均不可被对方选为攻击对象。
function c97453744.atklimit(e,c)
	return c~=e:GetHandler()
end
-- ②效果的发动条件：要求当前回合玩家能够进入战斗阶段。
function c97453744.dbcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动玩家本回合是否能够进入战斗阶段。
	return Duel.IsAbleToEnterBP()
end
-- ②效果的发动代价：将自己的基本分支付到变为500点。
function c97453744.dbcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取发动玩家当前的基本分。
	local lp=Duel.GetLP(tp)
	-- 检查能否支付「当前基本分-500」点基本分（基本分不足或刚好500时无法支付）。
	if chk==0 then return Duel.CheckLPCost(tp,lp-500) end
	-- 支付「当前基本分-500」点基本分，使基本分变为500。
	Duel.PayLPCost(tp,lp-500)
end
-- ②效果处理函数：注册一个直到回合结束时有效的延迟连续效果，在本回合战斗阶段开始时执行攻击力翻倍处理。
function c97453744.dbop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合的战斗阶段开始时，选自己场上1只怪兽把攻击力变成2倍。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e1:SetCountLimit(1)
	e1:SetOperation(c97453744.sop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将战斗阶段开始时触发的延迟效果注册到己方决斗环境中。
	Duel.RegisterEffect(e1,tp)
end
-- 战斗阶段开始时的实际处理：从自己场上表侧表示怪兽中选1只，将其攻击力永久变成当时攻击力的2倍。
function c97453744.sop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区域所有表侧表示的怪兽。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	if g:GetCount()>0 then
		-- 提示玩家选择要把攻击力变成2倍的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(97453744,2))  --"请选择要把攻击力变成2倍的怪兽"
		local sg=g:Select(tp,1,1,nil)
		-- 为选中的怪兽播放被选中的提示动画。
		Duel.HintSelection(sg)
		local tc=sg:GetFirst()
		-- 把那只怪兽的攻击力变成2倍（不受无效影响，直到离场等常规条件重置）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(tc:GetAttack()*2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
-- ③效果的发动条件：确认攻击宣言时对方存在正处于战斗中且仍与战斗有联系的怪兽（无论对方主动攻击还是被攻击）。
function c97453744.upcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方操控的当前正在进行战斗的怪兽。
	local tc=Duel.GetBattleMonster(1-tp)
	return tc and tc:IsRelateToBattle()
end
-- ③效果的发动代价：作为代价取除这张卡的1个超量素材。
function c97453744.upcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ③效果的对象检查与选择函数：选择对方场上1只攻击力大于0的表侧表示怪兽作为对象。
function c97453744.uptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：确保新对象是对方怪兽区域攻击力大于0的表侧表示怪兽。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and aux.nzatk(chkc) end
	-- 发动合法性检查：确认对方场上至少存在1只攻击力不为0的表侧表示怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(aux.nzatk,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择对方场上1只攻击力不为0的表侧表示怪兽作为对象。
	Duel.SelectTarget(tp,aux.nzatk,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ③效果处理函数：若自身与对象怪兽均表侧表示且仍与效果有联系，则使这张卡攻击力直到回合结束时上升对象怪兽的当前攻击力数值（第95行存在冒号误用，见该行注释）。
function c97453744.upop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【脚本写法缺陷(LUA104)】静态库 Duel 应使用点号 '.' 而非冒号 ':' 调用 GetFirstTarget（冒号会多余传入 Duel 表作为第1个参数）；核查 ocgcore（libduel.cpp）可知 duel_get_first_target 未读取栈参数因此运行时碰巧不崩溃，但仍属不规范写法，应改为 Duel.GetFirstTarget()。
	local tc=Duel:GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 这张卡的攻击力直到回合结束时上升那只怪兽的攻击力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetAttack())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
