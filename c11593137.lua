--混沌の落とし穴
-- 效果：
-- 支付2000基本分发动。光属性以及暗属性怪兽的召唤·反转召唤·特殊召唤无效并从游戏中除外。
-- 卡片初始效果注册函数。【静态诊断核查：误报】YGO252提示未出现常量ATTRIBUTE_LIGHT/ATTRIBUTE_DARK，但第22行直接使用了位掩码字面量0x30（ATTRIBUTE_LIGHT 0x10 + ATTRIBUTE_DARK 0x20 = 0x30），逻辑上完全等价于同时判定光属性与暗属性，属旧版字面量写法而非缺陷
function c11593137.initial_effect(c)
	-- 支付2000基本分发动。光属性以及暗属性怪兽的召唤·反转召唤·特殊召唤无效并从游戏中除外。（本段注册召唤无效效果e1，随后e2/e3克隆用于反转召唤与特殊召唤）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_SUMMON)
	e1:SetCondition(c11593137.condition)
	e1:SetCost(c11593137.cost)
	e1:SetTarget(c11593137.target)
	e1:SetOperation(c11593137.activate)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_FLIP_SUMMON)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EVENT_SPSUMMON)
	c:RegisterEffect(e3)
end
-- 怪兽过滤函数：检查该卡是否为光属性(0x10)或暗属性(0x20)（合计位掩码0x30），且可以被除外
function c11593137.filter(c)
	return c:IsAttribute(0x30) and c:IsAbleToRemove()
end
-- 发动条件函数：确认当前处于无连锁处理中的召唤/反转召唤/特殊召唤无效时点，且事件组eg中存在至少1只符合条件的光·暗属性怪兽
function c11593137.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 调用aux.NegateSummonCondition()确认无正在处理的连锁，并检查eg中是否存在符合filter的怪兽
	return aux.NegateSummonCondition() and eg:IsExists(c11593137.filter,1,nil)
end
-- 发动代价函数：检查并支付2000基本分
function c11593137.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己是否能够支付2000基本分
	if chk==0 then return Duel.CheckLPCost(tp,2000) end
	-- 实际支付2000基本分作为发动代价
	Duel.PayLPCost(tp,2000)
end
-- 发动目标与操作信息函数：检查自己能否除外卡片，并登记无效召唤与除外的操作信息
function c11593137.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查玩家tp是否可以进行除外操作
	if chk==0 then return Duel.IsPlayerCanRemove(tp) end
	local g=eg:Filter(c11593137.filter,nil)
	-- 设置当前连锁的操作信息：无效eg中所有符合条件怪兽的召唤
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,g,g:GetCount(),0,0)
	-- 设置当前连锁的操作信息：将eg中所有符合条件的怪兽除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
end
-- 效果处理函数：筛选事件组中符合条件的光·暗属性怪兽，使其召唤无效并表侧表示除外
function c11593137.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(c11593137.filter,nil)
	-- 使筛选出的怪兽组g的召唤·反转召唤·特殊召唤无效
	Duel.NegateSummon(g)
	-- 将召唤被无效的怪兽组g以表侧表示按效果原因除外
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
