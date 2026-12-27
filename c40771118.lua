--死の宣告
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：从自己墓地的怪兽以及除外的自己怪兽之中以最多有自己场上的「通灵盘」以及「死之信息」卡数量的恶魔族怪兽为对象才能发动。那些怪兽加入手卡。
-- ②：把魔法与陷阱区域的这张卡送去墓地才能发动。从自己的手卡·卡组·墓地选1张「死之信息」卡当作「通灵盘」的效果在自己的魔法与陷阱区域出现。
function c40771118.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：从自己墓地的怪兽以及除外的自己怪兽之中以最多有自己场上的「通灵盘」以及「死之信息」卡数量的恶魔族怪兽为对象才能发动。那些怪兽加入手卡。（与②效果共用1回合1次的次数限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(40771118,0))  --"回收怪兽"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,40771118)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetTarget(c40771118.thtg)
	e2:SetOperation(c40771118.thop)
	c:RegisterEffect(e2)
	-- ②：把魔法与陷阱区域的这张卡送去墓地才能发动。从自己的手卡·卡组·墓地选1张「死之信息」卡当作「通灵盘」的效果在自己的魔法与陷阱区域出现。（与①效果共用1回合1次的次数限制）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(40771118,1))  --"让「死之信息」出现"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,40771118)
	e3:SetHintTiming(0,TIMING_END_PHASE)
	e3:SetCost(c40771118.plcost)
	e3:SetTarget(c40771118.pltg)
	e3:SetOperation(c40771118.plop)
	c:RegisterEffect(e3)
end
-- 筛选位于自己墓地或表侧除外的、可加入手卡的恶魔族怪兽。
function c40771118.thfilter(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsRace(RACE_FIEND) and c:IsAbleToHand()
end
-- 筛选自己场上表侧表示的「通灵盘」或「死之信息」卡。
function c40771118.cfilter(c)
	return c:IsFaceup() and (c:IsCode(94212438) or c:IsSetCard(0x1c))
end
-- 效果①的目标处理函数：确认墓地或除外区存在目标恶魔族怪兽，按自己场上「通灵盘」与「死之信息」卡的种类数作为上限选择对象并登记回收操作信息。
function c40771118.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and c40771118.thfilter(chkc) end
	-- 检查自己墓地或除外区是否存在至少1只可成为对象并满足 thfilter 条件的恶魔族怪兽。
	if chk==0 then return Duel.IsExistingTarget(c40771118.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 获取自己场上满足 cfilter 条件的「通灵盘」和「死之信息」卡组。
	local cg=Duel.GetMatchingGroup(c40771118.cfilter,tp,LOCATION_ONFIELD,0,nil)
	local ct=cg:GetClassCount(Card.GetCode)
	-- 向自己玩家发送选择提示：“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己玩家从自己墓地和除外区选择1只至 ct 只满足 thfilter 条件的恶魔族怪兽作为对象。
	local g=Duel.SelectTarget(tp,c40771118.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,ct,nil)
	-- 设置操作信息：预计将所选对象怪兽加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,#g,0,0)
end
-- 效果①的结算处理函数：筛选仍与本效果关联的对象怪兽并加入自己手卡。
function c40771118.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁中指定的全部对象卡。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	if sg:GetCount()>0 then
		-- 将仍与本效果关联的对象怪兽全部以效果原因加入手卡。
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end
-- 效果②的发动代价函数：检查魔法·陷阱区的这张卡是否可以作为代价送去墓地且处于生效状态，并将自身送去墓地。
function c40771118.plcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost() and c:IsStatus(STATUS_EFFECT_ENABLED) end
	-- 将这张卡作为发动代价送去墓地。
	Duel.SendtoGrave(c,REASON_COST)
end
-- 筛选可置场的「死之信息」卡：若「暗黑圣域」适用且怪兽区有空位并可作为衍生物规格通常怪兽特殊召唤则返回真，否则检查魔法·陷阱区空位与是否被禁止置场。
function c40771118.plfilter(c,tp,mc)
	if not c:IsSetCard(0x1c) then return false end
	-- 检查自己是否受「暗黑圣域」效果影响且主要怪兽区是否有空位。
	if Duel.IsPlayerAffectedByEffect(tp,16625614) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己是否可以以「暗黑圣域」的特殊召唤类型将该卡作为1星暗属性恶魔族通常怪兽特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,c:GetCode(),0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FIEND,ATTRIBUTE_DARK,POS_FACEUP,tp,SUMMON_VALUE_DARK_SANCTUARY) then return true end
	-- 获取自己魔法·陷阱区的可用空格数（若本卡尚在魔法·陷阱区则预加1格）。
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if mc:IsLocation(LOCATION_SZONE) then ft=ft+1 end
	return ft>0 and not c:IsForbidden()
end
-- 效果②的目标处理函数：检查自己手卡·卡组·墓地是否存在至少1张满足 plfilter 条件的「死之信息」卡。
function c40771118.pltg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡·卡组·墓地是否存在至少1张可以出现或特招的「死之信息」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c40771118.plfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,nil,tp,e:GetHandler()) end
end
-- 效果②的结算处理函数：从自己手卡·卡组·墓地选择1张「死之信息」卡，在「暗黑圣域」适用时可选择将其作为通常怪兽特殊召唤并赋予抗性与不被攻击，否则将其表侧置入魔法·陷阱区。
function c40771118.plop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己玩家发送选择提示：“请选择要出现的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(40771118,2))  --"请选择要出现的卡"
	-- 【缺陷/YGO384】混合区域（LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK）含墓地且为非取对象效果，但未使用 aux.NecroValleyFilter 包裹过滤函数；因王家长眠之谷的自动无效仅在参数严格等于 LOCATION_GRAVE 时触发，此写法在王谷适用中可能允许玩家错误地从墓地选出「死之信息」卡离墓特招或置场，应改为 aux.NecroValleyFilter(c40771118.plfilter)。
	local g=Duel.SelectMatchingCard(tp,c40771118.plfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil,tp,c)
	local tc=g:GetFirst()
	-- 判断是否满足「暗黑圣域」适用、选出卡片有效且自己主要怪兽区有空位。
	if tc and Duel.IsPlayerAffectedByEffect(tp,16625614) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查是否可以以「暗黑圣域」的特殊召唤方式将该「死之信息」卡作为通常怪兽特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,tc:GetCode(),0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FIEND,ATTRIBUTE_DARK,POS_FACEUP,tp,SUMMON_VALUE_DARK_SANCTUARY)
		-- 询问自己玩家是否要将该「死之信息」卡当作通常怪兽特殊召唤。
		and Duel.SelectYesNo(tp,aux.Stringid(16625614,0)) then  --"是否作为通常怪兽特殊召唤？"
		tc:AddMonsterAttribute(TYPE_NORMAL,ATTRIBUTE_DARK,RACE_FIEND,1,0,0)
		-- 以「暗黑圣域」的特殊召唤方式开始将该「死之信息」卡作为表侧表示怪兽特殊召唤的步骤。
		Duel.SpecialSummonStep(tc,SUMMON_VALUE_DARK_SANCTUARY,tp,tp,true,false,POS_FACEUP)
		-- 「暗黑圣域」效果①：赋予该特殊召唤的「死之信息」卡不受「通灵盘」以外的卡的效果影响。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetValue(c16625614.efilter)
		e1:SetReset(RESET_EVENT+0x47c0000)
		tc:RegisterEffect(e1)
		-- 「暗黑圣域」效果①：赋予该特殊召唤的「死之信息」卡不会被作为攻击对象。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_IGNORE_BATTLE_TARGET)
		e2:SetValue(1)
		e2:SetReset(RESET_EVENT+0x47c0000)
		tc:RegisterEffect(e2)
		-- 完成特殊召唤步骤。
		Duel.SpecialSummonComplete()
	-- 否则若选出的卡片有效且自己魔法·陷阱区有空位，则进入表侧置场分支。
	elseif tc and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 将选出的「死之信息」卡以表侧表示移动到自己的魔法·陷阱区并启用其效果。
		Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end
