--聖蔓の守護者
-- 效果：
-- 植物族通常怪兽1只
-- ①：自己场上的「圣天树」连接怪兽因效果从场上离开的场合发动。这张卡破坏。
-- ②：和「圣天树」连接怪兽成为连接状态的这张卡在和对方怪兽进行战斗的攻击宣言时才能发动。那次战斗发生的对自己的战斗伤害变成一半。
-- ③：这张卡被战斗破坏时才能发动。那次伤害步骤结束后战斗阶段结束。
function c28168762.initial_effect(c)
	-- 为这张卡添加连接召唤手续：使用1只满足mfilter条件的怪兽作为连接素材
	aux.AddLinkProcedure(c,c28168762.mfilter,1,1)
	c:EnableReviveLimit()
	-- ①：自己场上的「圣天树」连接怪兽因效果从场上离开的场合发动。这张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(28168762,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_LEAVE_FIELD)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c28168762.descon)
	e1:SetTarget(c28168762.destg)
	e1:SetOperation(c28168762.desop)
	c:RegisterEffect(e1)
	-- ②：和「圣天树」连接怪兽成为连接状态的这张卡在和对方怪兽进行战斗的攻击宣言时才能发动。那次战斗发生的对自己的战斗伤害变成一半。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(28168762,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetCondition(c28168762.dmcon)
	e2:SetOperation(c28168762.dmop)
	c:RegisterEffect(e2)
	-- ③：这张卡被战斗破坏时才能发动。那次伤害步骤结束后战斗阶段结束。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetOperation(c28168762.op)
	c:RegisterEffect(e3)
end
-- 定义连接素材过滤条件：植物族的通常怪兽
function c28168762.mfilter(c)
	return c:IsLinkType(TYPE_NORMAL) and c:IsLinkRace(RACE_PLANT)
end
-- 定义触发条件过滤函数：卡片离场前为自己场上表侧表示、属于「圣天树」(0x2158)系列的连接怪兽，且因效果从怪兽区域离开
function c28168762.cfilter(c,tp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp) and c:IsReason(REASON_EFFECT)
		and bit.band(c:GetPreviousTypeOnField(),TYPE_LINK)~=0 and c:IsPreviousSetCard(0x2158) and c:IsPreviousLocation(LOCATION_MZONE)
end
-- 判断触发事件涉及的卡片组eg中是否存在满足cfilter条件的卡
function c28168762.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c28168762.cfilter,1,nil,tp)
end
-- 目标函数：必发效果总是返回true，并设置破坏自身的操作信息
function c28168762.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计破坏e:GetHandler()这张卡本身（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- 处理函数：若这张卡仍与效果有联系，则以效果原因破坏自身
function c28168762.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以效果原因破坏这张卡本身
		Duel.Destroy(c,REASON_EFFECT)
	end
end
-- 定义过滤条件：表侧表示的「圣天树」(0x2158)连接怪兽，且与ec互相或单向处于连接状态
function c28168762.filter(c,ec)
	return c:IsFaceup() and c:IsSetCard(0x2158) and c:IsType(TYPE_LINK) and (c:GetLinkedGroup():IsContains(ec) or ec:GetLinkedGroup():IsContains(c))
end
-- 判断②效果发动条件：这张卡与对方怪兽处于战斗中，且场上存在与这张卡成为连接状态的「圣天树」连接怪兽
function c28168762.dmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己场上正在进行战斗的怪兽a以及对方的战斗怪兽d
	local a,d=Duel.GetBattleMonster(tp)
	local c=e:GetHandler()
	-- 确认存在对方战斗怪兽d且自己的战斗怪兽为这张卡本身，同时场上存在与这张卡处于连接状态的「圣天树」连接怪兽
	return d and a==c and Duel.IsExistingMatchingCard(c28168762.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,c)
end
-- 处理函数：注册一个持续到伤害步骤结束的全局效果，将本次战斗中自己受到的战斗伤害减半
function c28168762.dmop(e,tp,eg,ep,ev,re,r,rp)
	-- 那次战斗发生的对自己的战斗伤害变成一半。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(HALF_DAMAGE)
	e1:SetReset(RESET_PHASE+PHASE_DAMAGE)
	-- 为玩家tp注册上述战斗伤害减半的全局效果e1
	Duel.RegisterEffect(e1,tp)
end
-- 处理函数：注册一个在连锁串结束时触发的全局持续效果用于结束战斗阶段（注意：第79行SetReset包含无效的RESET_EVENT+RESETS_STANDARD，且第77行SetRange在全局效果上也无实际作用）
function c28168762.op(e,tp,eg,ep,ev,re,r,rp)
	-- 那次伤害步骤结束后战斗阶段结束。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetOperation(c28168762.skipop)
	-- [确认缺陷/YGO334] Duel.RegisterEffect注册的全局效果仅响应RESET_PHASE/RESET_CHAIN，不响应卡片级RESET_EVENT；此处RESET_EVENT+RESETS_STANDARD会被引擎忽略属无效冗余标志，但因同时包含RESET_PHASE+PHASE_DAMAGE，实战中仍会在伤害步骤结束时重置不会永久残留，正确写法应改为e1:SetReset(RESET_PHASE+PHASE_DAMAGE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
	-- 为玩家tp注册上述用于结束战斗阶段的全局持续效果e1
	Duel.RegisterEffect(e1,tp)
end
-- 执行跳过当前回合玩家的战斗阶段操作，从而结束战斗阶段
function c28168762.skipop(e,tp,eg,ep,ev,re,r,rp)
	-- 跳过当前回合玩家的战斗阶段，重置标志为本次战斗步骤结束
	Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
end
