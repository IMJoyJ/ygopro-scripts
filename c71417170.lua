--ディフェンダーズ・クロス
-- 效果：
-- 战斗阶段中才能发动。对方场上守备表示存在的怪兽变成表侧攻击表示，那些怪兽的效果无效化。
function c71417170.initial_effect(c)
	-- 战斗阶段中才能发动。对方场上守备表示存在的怪兽变成表侧攻击表示，那些怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c71417170.condition)
	e1:SetTarget(c71417170.target)
	e1:SetOperation(c71417170.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：仅可在战斗阶段中发动
function c71417170.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否在战斗阶段开始（PHASE_BATTLE_START）至战斗阶段结束（PHASE_BATTLE）之间
	return (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE)
end
-- target函数：检查对方怪兽区是否存在守备表示怪兽并设置操作信息
function c71417170.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认对方场上至少存在1只守备表示的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDefensePos,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区所有守备表示的怪兽组
	local g=Duel.GetMatchingGroup(Card.IsDefensePos,tp,0,LOCATION_MZONE,nil)
	-- 设置操作信息：预计改变这些守备表示怪兽的表示形式
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- activate操作：获取对方场上所有守备表示怪兽，将其全部变为表侧攻击表示，并逐个附加无效化效果
function c71417170.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取效果处理时对方场上所有守备表示的怪兽组
	local g=Duel.GetMatchingGroup(Card.IsDefensePos,tp,0,LOCATION_MZONE,nil)
	-- 将对方场上所有守备表示（含表侧守备与里侧守备）的怪兽变为表侧攻击表示
	Duel.ChangePosition(g,0,0,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
	local tc=g:GetFirst()
	while tc do
		-- 那些怪兽的效果无效化。（注册EFFECT_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那些怪兽的效果无效化。（注册EFFECT_DISABLE_EFFECT；注意第35行缺少SetValue(RESET_TURN_SET)）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 / YGO307】单卡无效化效果 e2 (EFFECT_DISABLE_EFFECT) 缺少 e2:SetValue(RESET_TURN_SET)。根据 ocgcore processor.cpp 的实现，派生的 EFFECT_DISABLE_CHAIN 会使用 deffect->get_value() 作为重置标志（缺少时为0），导致受影响怪兽在变成里侧表示时，已建立的连锁无效状态可能无法正确重置。正确写法应在 e2 注册前补充 e2:SetValue(RESET_TURN_SET)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
