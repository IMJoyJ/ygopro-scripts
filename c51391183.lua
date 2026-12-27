--魔界劇団－ワイルド・ホープ
-- 效果：
-- ←2 【灵摆】 2→
-- ①：1回合1次，以另一边的自己的灵摆区域1张「魔界剧团」卡为对象才能发动。那张卡的灵摆刻度直到回合结束时变成9。这个效果的发动后，直到回合结束时自己不是「魔界剧团」怪兽不能特殊召唤。
-- 【怪兽效果】
-- 这个卡名的②的怪兽效果1回合只能使用1次。
-- ①：1回合1次，自己主要阶段才能发动。这张卡的攻击力直到回合结束时上升自己场上的「魔界剧团」怪兽种类×100。
-- ②：这张卡被战斗·效果破坏的场合才能发动。从卡组把「魔界剧团-狂放新秀」以外的1张「魔界剧团」卡加入手卡。
function c51391183.initial_effect(c)
	-- 为这张卡添加灵摆怪兽属性（灵摆召唤规则与灵摆卡的发动）。
	aux.EnablePendulumAttribute(c)
	-- ←2 【灵摆】 2→ ①：1回合1次，以另一边的自己的灵摆区域1张「魔界剧团」卡为对象才能发动。那张卡的灵摆刻度直到回合结束时变成9。这个效果的发动后，直到回合结束时自己不是「魔界剧团」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51391183,0))
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c51391183.target)
	e1:SetOperation(c51391183.operation)
	c:RegisterEffect(e1)
	-- 【怪兽效果】①：1回合1次，自己主要阶段才能发动。这张卡的攻击力直到回合结束时上升自己场上的「魔界剧团」怪兽种类×100。（注：该效果对自身攻守变更的 SetReset 缺少 RESET_DISABLE，详见第87行说明）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c51391183.atktg)
	e2:SetOperation(c51391183.atkop)
	c:RegisterEffect(e2)
	-- 这个卡名的②的怪兽效果1回合只能使用1次。②：这张卡被战斗·效果破坏的场合才能发动。从卡组把「魔界剧团-狂放新秀」以外的1张「魔界剧团」卡加入手卡。（ocgcore 中 EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O 默认允许在伤害步骤发动，与官方 FAQ cid=12716 一致）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,51391183)
	e3:SetCondition(c51391183.thcon)
	e3:SetTarget(c51391183.thtg)
	e3:SetOperation(c51391183.thop)
	c:RegisterEffect(e3)
end
-- 灵摆①效果的取对象与发动校验函数：确认另一边灵摆区域存在「魔界剧团」卡并自动将其设为连锁对象。
function c51391183.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己另一边灵摆区域是否存在可成为对象的「魔界剧团」卡（排除自身）。
	if chk==0 then return Duel.IsExistingTarget(Card.IsSetCard,tp,LOCATION_PZONE,0,1,e:GetHandler(),0x10ec) end
	-- 获取自己另一边灵摆区域中排除自身后的第一张「魔界剧团」卡。
	local tc=Duel.GetFirstMatchingCard(Card.IsSetCard,tp,LOCATION_PZONE,0,e:GetHandler(),0x10ec)
	-- 将获取到的另一边灵摆区域的「魔界剧团」卡设为本次连锁的对象。
	Duel.SetTargetCard(tc)
end
-- 灵摆①效果的处理函数：将目标灵摆卡的左右灵摆刻度在回合结束前改为9，并施加直到回合结束时只能特殊召唤「魔界剧团」怪兽的限制。
function c51391183.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取本次连锁发动时指定的灵摆区域对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 那张卡的灵摆刻度直到回合结束时变成9。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LSCALE)
		e1:SetValue(9)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CHANGE_RSCALE)
		tc:RegisterEffect(e2)
	end
	-- 这个效果的发动后，直到回合结束时自己不是「魔界剧团」怪兽不能特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetTargetRange(1,0)
	e3:SetTarget(c51391183.splimit)
	e3:SetReset(RESET_PHASE+PHASE_END)
	-- 将非「魔界剧团」怪兽不能特殊召唤的场地限制效果注册到发动方玩家 tp 上，持续至回合结束。
	Duel.RegisterEffect(e3,tp)
end
-- 特殊召唤限制的过滤函数：禁止特殊召唤卡名不含「魔界剧团」（0x10ec）的怪兽。
function c51391183.splimit(e,c)
	return not c:IsSetCard(0x10ec)
end
-- 统计攻击力上升量的怪兽过滤函数：筛选表侧表示且属于「魔界剧团」（0x10ec）的卡。
function c51391183.atkfilter(c)
	return c:IsSetCard(0x10ec) and c:IsFaceup()
end
-- 怪兽①效果的目标检查函数：确认自己怪兽区存在表侧表示的「魔界剧团」怪兽。
function c51391183.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1只表侧表示的「魔界剧团」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c51391183.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
end
-- 怪兽①效果的处理函数：按自己场上表侧表示的「魔界剧团」怪兽卡名种类数×100提升自身攻击力直到回合结束时（注意第87行 SetReset 缺少 RESET_DISABLE）。
function c51391183.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己怪兽区所有表侧表示的「魔界剧团」怪兽组成卡片组，用于统计种类数。
	local g=Duel.GetMatchingGroup(c51391183.atkfilter,tp,LOCATION_MZONE,0,nil)
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		local atkval=g:GetClassCount(Card.GetCode)*100
		-- 这张卡的攻击力直到回合结束时上升自己场上的「魔界剧团」怪兽种类×100。（注：该自身攻击力变更效果缺少 RESET_DISABLE，详见第87行）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atkval)
		-- 【真实缺陷/YGO401】该效果由自身起动效果施加于自身（owner==handler==c）且仅修改自身攻击力，SetReset 缺少 RESET_DISABLE。依据官方 OCG FAQ 18191 与 ocgcore（card.cpp:1750、effect.cpp:629-637），缺少 RESET_DISABLE 会导致该怪兽被「无限泡影」「效果遮蒙者」等临时无效时攻击力上升不被重置、且无效解除后错误保留/回弹；正确做法是补充 +RESET_DISABLE，改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 怪兽②效果的发动条件函数：确认这张卡是因效果或战斗而被破坏。
function c51391183.thcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0
end
-- 怪兽②效果的检索过滤函数：筛选卡名不含「魔界剧团-狂放新秀」（51391183）、属于「魔界剧团」（0x10ec）且能加入手卡的卡。
function c51391183.filter(c)
	return c:IsSetCard(0x10ec) and c:IsAbleToHand() and not c:IsCode(51391183)
end
-- 怪兽②效果的目标检查与操作信息设置函数：确认卡组存在可检索的「魔界剧团」卡并登记检索信息。
function c51391183.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张「魔界剧团-狂放新秀」以外的可加入手卡的「魔界剧团」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c51391183.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 怪兽②效果的处理函数：从卡组选择1张符合条件的「魔界剧团」卡加入手卡并向对方展示确认。
function c51391183.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动方玩家 tp 发送“请选择要加入手牌的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动方玩家 tp 从卡组选择1张「魔界剧团-狂放新秀」以外的「魔界剧团」卡。
	local g=Duel.SelectMatchingCard(tp,c51391183.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选的卡以效果原因加入其持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方玩家（1-tp）确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
