--DD魔導賢者コペルニクス
-- 效果：
-- ←1 【灵摆】 1→
-- ①：自己不是「DD」怪兽不能灵摆召唤。这个效果不会被无效化。
-- ②：只在这张卡在灵摆区域存在才有1次，给与自己伤害的魔法卡的效果的处理时，可以把那个效果无效。那之后，这张卡破坏。
-- 【怪兽效果】
-- 这个卡名的怪兽效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。除「DD 魔导贤者 哥白尼」外的1张「DD」卡或「契约书」卡从卡组送去墓地。
function c46796664.initial_effect(c)
	-- 为这张卡注册完整的灵摆怪兽属性（含作为灵摆卡发动的效果）。
	aux.EnablePendulumAttribute(c)
	-- ①：自己不是「DD」怪兽不能灵摆召唤。这个效果不会被无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c46796664.splimit)
	c:RegisterEffect(e1)
	-- ②：只在这张卡在灵摆区域存在才有1次，给与自己伤害的魔法卡的效果的处理时，可以把那个效果无效。那之后，这张卡破坏。（注意：discon第44行误用Duel.IsChainNegatable(ev)，在ocgcore中该函数恒返回true，与disop执行的Duel.NegateEffect(ev)不匹配，属YGO347真实缺陷。）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetCondition(c46796664.discon)
	e2:SetOperation(c46796664.disop)
	c:RegisterEffect(e2)
	-- ①：这张卡召唤·特殊召唤的场合才能发动。除「DD 魔导贤者 哥白尼」外的1张「DD」卡或「契约书」卡从卡组送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(46796664,0))  --"送去墓地"
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetCountLimit(1,46796664)
	e3:SetTarget(c46796664.tgtg)
	e3:SetOperation(c46796664.tgop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
-- 定义灵摆召唤限制函数splimit，禁止灵摆召唤「DD」以外的怪兽。
function c46796664.splimit(e,c,sump,sumtype,sumpos,targetp)
	return not c:IsSetCard(0xaf) and bit.band(sumtype,SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM
end
-- 定义②灵摆效果的处理前检查函数discon（注意第44行误用Duel.IsChainNegatable，详见该行注释）。
function c46796664.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷/YGO347】本行调用Duel.IsChainNegatable(ev)检查“发动能否被无效”，但disop第50行执行的是Duel.NegateEffect(ev)（效果处理时无效效果）；更严重的是ocgcore源码libduel.cpp中duel_is_chain_negatable恒返回true，完全不做任何判定，无法拦截受EFFECT_CANNOT_DISEFFECT保护的效果。应改用Duel.IsChainDisablable(ev)（其在chain_solving期间实际调用is_chain_disablable）。
	return Duel.IsChainNegatable(ev) and not Duel.IsChainDisabled(ev)
		-- 且检查当前连锁是魔法卡的效果、满足给与自己伤害的条件（aux.damcon1），并且本卡在灵摆区域尚未适用过该次无效效果（FlagEffect==0）。
		and re:IsActiveType(TYPE_SPELL) and aux.damcon1(e,tp,eg,ep,ev,re,r,rp) and e:GetHandler():GetFlagEffect(46796664)==0
end
-- 定义②灵摆效果的不入连锁处理函数disop：询问玩家是否适用，标记已使用次数，无效该魔法效果后再中断并破坏本卡。
function c46796664.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 询问控制者是否要适用这张卡的灵摆效果；若选择否则直接返回不处理。
	if not Duel.SelectEffectYesNo(tp,e:GetHandler()) then return end
	e:GetHandler():RegisterFlagEffect(46796664,RESET_EVENT+RESETS_STANDARD,0,1)
	-- 无效当前连锁ev的效果；若无效失败则直接返回，不执行后续自毁。
	if not Duel.NegateEffect(ev) then return end
	-- 中断效果处理，使无效该魔法效果与随后的自毁视为不同时处理（对应卡文“那之后”）。
	Duel.BreakEffect()
	-- 以效果原因破坏灵摆区域的本卡自身。
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
-- 定义过滤函数tgfilter，筛选卡组中除「DD 魔导贤者 哥白尼」外可送去墓地的「DD」卡或「契约书」卡。
function c46796664.tgfilter(c)
	return c:IsSetCard(0xaf,0xae) and not c:IsCode(46796664) and c:IsAbleToGrave()
end
-- 定义①怪兽效果的发动检查与操作信息登记函数tgtg。
function c46796664.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方卡组是否存在至少1张满足tgfilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c46796664.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记从己方卡组送1张卡去墓地的OperationInfo。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 定义①怪兽效果的处理函数tgop：从卡组选择1张满足条件的卡送去墓地。
function c46796664.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送提示信息，提示选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让发动玩家从己方卡组选择1张满足tgfilter条件的卡。
	local g=Duel.SelectMatchingCard(tp,c46796664.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 若选出了卡，则以效果原因将其送去墓地。
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
