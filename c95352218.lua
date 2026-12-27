--天下統一
-- 效果：
-- 双方的准备阶段时，回合玩家从自己场上的怪兽的等级之内选1个，持有那个等级以外的等级的自己场上表侧表示存在的怪兽全部送去墓地。
function c95352218.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_STANDBY_PHASE)
	c:RegisterEffect(e1)
	-- 双方的准备阶段时，回合玩家从自己场上的怪兽的等级之内选1个，持有那个等级以外的等级的自己场上表侧表示存在的怪兽全部送去墓地。【真实缺陷·YGO402】e2实际执行Duel.SendtoGrave，但未调用e2:SetCategory(CATEGORY_TOGRAVE)。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95352218,0))  --"送去墓地"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetOperation(c95352218.adjustop)
	c:RegisterEffect(e2)
end
-- 辅助函数checklv：遍历传入的怪兽组g，检查组内所有怪兽的等级是否全部相同；若存在不同等级则返回false，全部相同则返回true。
function c95352218.checklv(g)
	local tc=g:GetFirst()
	local lv=tc:GetLevel()
	tc=g:GetNext()
	while tc do
		if not tc:IsLevel(lv) then return false end
		tc=g:GetNext()
	end
	return true
end
-- 定义过滤函数filter1：筛选场上表侧表示且拥有等级（等级≥1，排除超量/连接怪兽等）的怪兽。
function c95352218.filter1(c)
	return c:IsFaceup() and c:IsLevelAbove(1)
end
-- 定义过滤函数filter2：筛选场上表侧表示、拥有等级且等级不等于指定值lv的怪兽。
function c95352218.filter2(c,lv)
	return c:IsFaceup() and not c:IsLevel(lv) and c:IsLevelAbove(1)
end
-- e2的处理函数adjustop：获取当前回合玩家自己场上表侧表示有等级的怪兽，若少于2只或等级已全部一致则不处理；否则让回合玩家选1只怪兽确定要保留的等级，将其他等级的怪兽全部送去墓地。
function c95352218.adjustop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的回合玩家（turnp）。
	local turnp=Duel.GetTurnPlayer()
	-- 获取回合玩家自己场上所有表侧表示且拥有等级的怪兽组成的卡片组。
	local g=Duel.GetMatchingGroup(c95352218.filter1,turnp,LOCATION_MZONE,0,nil)
	if g:GetCount()<2 then return end
	if c95352218.checklv(g) then return end
	-- 向回合玩家发送选择提示信息：“请选择要保留的等级对应的怪兽”。
	Duel.Hint(HINT_SELECTMSG,turnp,aux.Stringid(95352218,1))  --"请选择要保留的等级对应的怪兽"
	local clv=g:Select(turnp,1,1,nil):GetFirst():GetLevel()
	local dg=g:Filter(c95352218.filter2,nil,clv)
	-- 将等级不等于所选怪兽等级的自己场上表侧表示有等级怪兽全部以效果送去墓地。【真实缺陷·YGO402】e2是发动型诱发必发效果且实际执行了Duel.SendtoGrave(dg,REASON_EFFECT)，但注册e2时完全漏写了e2:SetCategory(CATEGORY_TOGRAVE)，会导致依赖效果分类的相关判定/提示无法正确识别其送墓属性；正确做法是在e2注册中补充e2:SetCategory(CATEGORY_TOGRAVE)。
	Duel.SendtoGrave(dg,REASON_EFFECT)
end
