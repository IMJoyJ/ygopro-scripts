--揺れる眼差し
-- 效果：
-- ①：双方的灵摆区域的卡全部破坏。那之后，这个效果破坏的卡数量的以下效果适用。
-- ●1张以上：给与对方500伤害。
-- ●2张以上：可以从卡组把1只灵摆怪兽加入手卡。
-- ●3张以上：可以选场上1张卡除外。
-- ●4张：可以从卡组把1张「摇晃的目光」加入手卡。
function c31222701.initial_effect(c)
	-- ①：双方的灵摆区域的卡全部破坏。那之后，这个效果破坏的卡数量的以下效果适用。●1张以上：给与对方500伤害。●2张以上：可以从卡组把1只灵摆怪兽加入手卡。●3张以上：可以选场上1张卡除外。●4张：可以从卡组把1张「摇晃的目光」加入手卡。【真实脚本缺陷/YGO402】第10行SetCategory未包含CATEGORY_REMOVE，遗漏了“3张以上除外”分支的除外分类，会导致依赖效果分类检测的卡无法识别本卡包含除外效果。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c31222701.target)
	e1:SetOperation(c31222701.activate)
	c:RegisterEffect(e1)
end
-- 定义①效果的发动检查与操作信息设置函数。
function c31222701.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方灵摆区域合计是否至少存在1张卡。
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_PZONE,LOCATION_PZONE)>0 end
	-- 获取双方灵摆区域中的所有卡。
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,LOCATION_PZONE)
	-- 登记效果操作信息：预计破坏双方灵摆区域的全部卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 登记效果操作信息：预计给与对方500点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
-- 定义2张以上分支的检索筛选函数：筛选可以加入手卡的灵摆怪兽。
function c31222701.thfilter1(c)
	return c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
-- 定义4张分支的检索筛选函数：筛选卡号为「摇晃的目光」(31222701)且可以加入手卡的卡。
function c31222701.thfilter2(c)
	return c:IsCode(31222701) and c:IsAbleToHand()
end
-- 定义①效果的结算处理函数：破坏双方灵摆区全部卡，并按破坏数量依次适用1张以上/2张以上/3张以上/4张的附加效果。
function c31222701.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方灵摆区域中的所有卡。
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,LOCATION_PZONE)
	-- 以效果破坏这些卡并记录实际破坏的数量ct。
	local ct=Duel.Destroy(g,REASON_EFFECT)
	if ct>=1 then
		-- 若破坏1张以上，中断当前效果处理以与破坏视为不同时处理。
		Duel.BreakEffect()
		-- 给与对方500点效果伤害。
		Duel.Damage(1-tp,500,REASON_EFFECT)
	end
	-- 获取自己卡组中可以加入手卡的所有灵摆怪兽。
	local hg1=Duel.GetMatchingGroup(c31222701.thfilter1,tp,LOCATION_DECK,0,nil)
	-- 若破坏2张以上、卡组有符合条件的灵摆怪兽且玩家选择发动该可选效果。
	if ct>=2 and hg1:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(31222701,0)) then  --"是否从卡组把1只灵摆怪兽加入手卡？"
		-- 中断当前效果处理以视为不同时处理。
		Duel.BreakEffect()
		-- 向发动玩家发送选择要加入手卡的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local shg1=hg1:Select(tp,1,1,nil)
		-- 将选中的灵摆怪兽以效果加入其持有者的手卡。
		Duel.SendtoHand(shg1,nil,REASON_EFFECT)
		-- 向对方玩家确认加入手卡的灵摆怪兽。
		Duel.ConfirmCards(1-tp,shg1)
	end
	-- 获取双方场上除正在结算且仍与本效果关联的本卡自身外所有可以除外的卡。
	local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
	-- 若破坏3张以上、存在可除外的场上卡片且玩家选择发动该可选效果。
	if ct>=3 and rg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(31222701,1)) then  --"是否选场上1张卡除外？"
		-- 中断当前效果处理以视为不同时处理。
		Duel.BreakEffect()
		-- 向发动玩家发送选择要除外的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local srg=rg:Select(tp,1,1,nil)
		-- 【真实脚本缺陷/YGO402】将选中的场上卡片以表侧表示效果除外。但第10行e1:SetCategory仅设置了CATEGORY_DESTROY+CATEGORY_DAMAGE+CATEGORY_SEARCH，缺少CATEGORY_REMOVE，会导致依赖IsHasCategory(CATEGORY_REMOVE)判定分类的效果无法正确识别此除外处理；正确写法应补充CATEGORY_REMOVE。
		Duel.Remove(srg,POS_FACEUP,REASON_EFFECT)
	end
	-- 获取自己卡组中所有可加入手卡的「摇晃的目光」。
	local hg2=Duel.GetMatchingGroup(c31222701.thfilter2,tp,LOCATION_DECK,0,nil)
	-- 若破坏恰好4张、卡组有「摇晃的目光」且玩家选择发动该可选效果。
	if ct==4 and hg2:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(31222701,2)) then  --"是否从卡组把1张「摇晃的目光」加入手卡？"
		-- 中断当前效果处理以视为不同时处理。
		Duel.BreakEffect()
		-- 向发动玩家发送选择要加入手卡的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local shg2=hg2:Select(tp,1,1,nil)
		-- 将选中的「摇晃的目光」以效果加入其持有者的手卡。
		Duel.SendtoHand(shg2,nil,REASON_EFFECT)
		-- 向对方玩家确认加入手卡的「摇晃的目光」。
		Duel.ConfirmCards(1-tp,shg2)
	end
end
