--絶体絶命
-- 效果：
-- 只能在对方回合发动。这个回合对方怪兽的攻击，全部变成对玩家的直接攻击。
function c27744077.initial_effect(c)
	-- 只能在对方回合发动。这个回合对方怪兽的攻击，全部变成对玩家的直接攻击。（注意：发动条件存在YGO400缺陷，详见第11行。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_BATTLE_START)
	e1:SetCondition(c27744077.condition)
	e1:SetOperation(c27744077.activate)
	-- 【真实缺陷 / YGO400】该陷阱效果仅影响本回合战斗阶段攻击对象，但c27744077.condition只判定了Duel.GetCurrentPhase()<PHASE_MAIN2，未校验对方是否受EFFECT_CANNOT_BP影响无法进入战斗阶段（以及理论上先攻第1回合限制）。按ocgcore/field.cpp:3671-3675，应改为return Duel.GetTurnPlayer()~=tp and aux.bpcon(e,tp,eg,ep,ev,re,r,rp)以正确屏蔽无法进入战斗阶段的回合。
	c:RegisterEffect(e1)
end
-- 发动条件函数：校验当前为对方回合（Duel.GetTurnPlayer()~=tp）且处于主要阶段2之前（遗漏了EFFECT_CANNOT_BP与先攻第1回合校验，详见第11行诊断）。
function c27744077.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前不是自己的回合且阶段早于主要阶段2（缺少Duel.IsAbleToEnterBP()/aux.bpcon校验，导致对方不能进战阶时仍可误发动）。
	return Duel.GetTurnPlayer()~=tp and Duel.GetCurrentPhase()<PHASE_MAIN2
end
-- 卡片处理函数：注册一个持续至本回合结束的全局场效果e1（EFFECT_IGNORE_BATTLE_TARGET，带EFFECT_FLAG_IGNORE_IMMUNE使己方怪兽不能成为攻击对象，令对方攻击全部转为直接攻击），同时注册不带忽略免疫标志的占位效果e2并关联为LabelObject，借此精准排除「不受卡片效果影响」的己方怪兽。
function c27744077.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合对方怪兽的攻击，全部变成对玩家的直接攻击。（利用e1忽略免疫配合e2非忽略免疫的imval判定，正确实现免疫怪兽仍可被攻击的规则细节。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_IGNORE_BATTLE_TARGET)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetValue(c27744077.imval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 在玩家tp下注册持续至回合结束的全局效果e1（使己方场上表侧/里侧怪兽对imval返回true者被无视攻击对象，迫使对方直接攻击）。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetProperty(0)
	e2:SetValue(0)
	-- 在玩家tp下注册不带EFFECT_FLAG_IGNORE_IMMUNE与EFFECT_FLAG_SET_AVAILABLE的占位效果e2，仅用于检测己方怪兽是否免疫本卡效果。
	Duel.RegisterEffect(e2,tp)
	e1:SetLabelObject(e2)
end
-- e1的Value判定函数：返回目标怪兽c是否不免疫占位效果e2；若c免疫卡片效果（IsImmuneToEffect为true），则不适用「无视攻击对象」，仍可正常成为对方怪兽的攻击对象。
function c27744077.imval(e,c)
	return not c:IsImmuneToEffect(e:GetLabelObject())
end
