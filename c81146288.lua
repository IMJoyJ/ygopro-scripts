--大凛魔天使ローザリアン
-- 效果：
-- 这张卡不能通常召唤。从自己的手卡和墓地把7星以上的植物族怪兽各1只从游戏中除外的场合可以特殊召唤。1回合1次，自己的主要阶段时才能发动。这张卡以外的场上表侧表示存在的卡的效果直到结束阶段时无效。
function c81146288.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。从自己的手卡和墓地把7星以上的植物族怪兽各1只从游戏中除外的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c81146288.spcon)
	e1:SetTarget(c81146288.sptg)
	e1:SetOperation(c81146288.spop)
	c:RegisterEffect(e1)
	-- 1回合1次，自己的主要阶段时才能发动。这张卡以外的场上表侧表示存在的卡的效果直到结束阶段时无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(81146288,0))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c81146288.distg)
	e2:SetOperation(c81146288.disop)
	c:RegisterEffect(e2)
end
-- 特殊召唤素材筛选：等级7星以上、植物族且可以作为特殊召唤代价从游戏中除外。
function c81146288.spfilter(c)
	return c:IsLevelAbove(7) and c:IsRace(RACE_PLANT) and c:IsAbleToRemoveAsCost()
end
-- 特殊召唤手续条件检查：确认己方主要怪兽区有空位，且己方手卡与墓地（排除自身c）中存在手卡1只+墓地1只共2只满足spfilter的怪兽。
function c81146288.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取己方手卡和墓地中除本卡自身外所有满足spfilter条件的怪兽卡片组。
	local g=Duel.GetMatchingGroup(c81146288.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,c)
	-- 检查己方主要怪兽区是否至少有1个空位。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查卡片组g中是否能选出2张分别位于手卡和墓地的怪兽组合（aux.gfcheck）。
		and g:CheckSubGroup(aux.gfcheck,2,2,Card.IsLocation,LOCATION_HAND,LOCATION_GRAVE)
end
-- 特殊召唤手续选择：让己方从手卡和墓地各选1只符合条件的怪兽作为代价，选定后保持卡片组存活并存入e的LabelObject。
function c81146288.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取己方手卡和墓地中除本卡自身外所有满足spfilter条件的怪兽卡片组。
	local g=Duel.GetMatchingGroup(c81146288.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,c)
	-- 向己方玩家发送选择提示信息：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从g中可取消地选择分别位于手卡和墓地的2只怪兽作为除外代价。
	local sg=g:SelectSubGroup(tp,aux.gfcheck,true,2,2,Card.IsLocation,LOCATION_HAND,LOCATION_GRAVE)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 特殊召唤手续处理：将LabelObject中保存的2只怪兽表侧除外（REASON_SPSUMMON），随后释放该卡片组。
function c81146288.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将选中的手卡与墓地各1只植物族怪兽以表侧表示除外作为特殊召唤手续代价。
	Duel.Remove(g,POS_FACEUP,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- 发动条件检查：确认双方场上除本卡自身外至少存在1张可被无效化的表侧表示卡片（aux.NegateAnyFilter）。
function c81146288.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方场上除本卡自身外是否存在至少1张满足aux.NegateAnyFilter的可无效化卡片。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
end
-- 效果处理：获取双方场上除本卡（若仍与效果有联系）外所有可无效化表侧卡，逐一赋予直至结束阶段的EFFECT_DISABLE、EFFECT_DISABLE_EFFECT（缺少SetValue(RESET_TURN_SET)缺陷）以及针对陷阱怪兽的EFFECT_DISABLE_TRAPMONSTER。
function c81146288.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取双方场上除本卡（使用aux.ExceptThisCard(e)判定联系）外所有可被无效化的表侧表示卡片。
	local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
	local tc=g:GetFirst()
	while tc do
		-- 赋予目标卡直到结束阶段（离场/里侧等标准重置）的怪兽效果无效（EFFECT_DISABLE）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 赋予目标卡直到结束阶段（离场/里侧等标准重置）的卡片效果无效（EFFECT_DISABLE_EFFECT）。注：内部e2缺少SetValue(RESET_TURN_SET)。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【脚本缺陷/YGO307】单卡无效化效果e2（EFFECT_DISABLE_EFFECT）缺少e2:SetValue(RESET_TURN_SET)。据ocgcore/processor.cpp，受EFFECT_DISABLE_EFFECT影响的卡发动效果时，引擎会以RESET_EVENT | deffect->get_value()作为派生EFFECT_DISABLE_CHAIN的重置条件；缺少SetValue(RESET_TURN_SET)导致value为0，若怪兽在效果处理前被变为里侧表示（如月之书），已发动的连锁无效状态无法随里侧重置而被错误持续无效，应补上e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 若目标卡为陷阱怪兽，额外赋予其直到结束阶段的陷阱怪兽效果无效（EFFECT_DISABLE_TRAPMONSTER）。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
		end
		tc=g:GetNext()
	end
end
