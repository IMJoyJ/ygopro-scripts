--激撮ディスパラッチ
-- 效果：
-- 效果怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡以外的自己怪兽被选择作为攻击对象时才能发动。攻击对象转移为这张卡进行伤害计算。
-- ②：这张卡被和对方怪兽的战斗破坏时才能发动。那只对方怪兽破坏，自己基本分回复那个原本攻击力一半的数值。
function c64966519.initial_effect(c)
	-- 设置连接召唤手续：使用2只效果怪兽作为连接素材进行连接召唤
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,2)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡以外的自己怪兽被选择作为攻击对象时才能发动。攻击对象转移为这张卡进行伤害计算。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(64966519,0))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,64966519)
	e1:SetCondition(c64966519.cbcon)
	e1:SetOperation(c64966519.cbop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡被和对方怪兽的战斗破坏时才能发动。那只对方怪兽破坏，自己基本分回复那个原本攻击力一半的数值。【脚本缺陷/YGO402】e2的SetCategory仅设置了CATEGORY_DESTROY，遗漏了CATEGORY_RECOVER，可能导致检测回复基本分分类的效果无法正确识别该效果，应改为CATEGORY_DESTROY+CATEGORY_RECOVER。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(64966519,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetCountLimit(1,64966520)
	e2:SetTarget(c64966519.target)
	e2:SetOperation(c64966519.operation)
	c:RegisterEffect(e2)
end
-- 检查①效果的发动条件：攻击对象变更原因不是代替效果(r~=REASON_REPLACE)，被选为攻击对象的怪兽是这张卡以外的自己怪兽
function c64966519.cbcon(e,tp,eg,ep,ev,re,r,rp)
	local bt=eg:GetFirst()
	return r~=REASON_REPLACE and bt~=e:GetHandler() and bt:IsControler(tp)
end
-- 执行①效果处理：若这张卡表侧表示存在且仍与本效果关联，且攻击怪兽可以攻击、双方怪兽均不免疫本效果，则令该攻击怪兽与这张卡进行伤害计算
function c64966519.cbop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 获取当前攻击的怪兽卡片对象at
		local at=Duel.GetAttacker()
		if at:IsAttackable() and not at:IsImmuneToEffect(e) and not c:IsImmuneToEffect(e) then
			-- 令攻击怪兽at与这张卡c直接进行伤害计算（实现攻击对象转移并进入伤害计算）
			Duel.CalculateDamage(at,c)
		end
	end
end
-- 检查②效果发动条件并设置操作信息：确认与这张卡战斗的对方怪兽仍与本次战斗关联且由对方控制，并登记破坏与回复LP的操作信息
function c64966519.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetHandler():GetBattleTarget()
	if chk==0 then return bc:IsRelateToBattle() and bc:IsControler(1-tp) end
	-- 设置当前连锁的破坏操作信息，预计破坏战斗对手bc（1张）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,bc,1,0,0)
	-- 设置当前连锁的回复基本分操作信息，预计使自己回复战斗对手原本攻击力一半（向上取整）的LP
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,math.ceil(bc:GetBaseAttack()/2))
end
-- 执行②效果处理：若战斗对手bc仍与本次战斗关联，则将其破坏；成功破坏且其原本攻击力大于0时，自己回复其原本攻击力一半（向上取整）的LP
function c64966519.operation(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetHandler():GetBattleTarget()
	-- 检查战斗对手bc仍与本次战斗关联，尝试以效果破坏bc并确认破坏成功且其原本攻击力大于0
	if bc:IsRelateToBattle() and Duel.Destroy(bc,REASON_EFFECT)>0 and bc:GetBaseAttack()>0 then
		-- 使自己以效果原因回复战斗对手bc原本攻击力一半（向上取整）的基本分【脚本缺陷/YGO402】此处实际执行了回复LP操作且target中也设置了CATEGORY_RECOVER的操作信息，但第21行e2:SetCategory(CATEGORY_DESTROY)遗漏了CATEGORY_RECOVER，会导致基于分类检测回复效果的连锁/响应判定失准，应补充为CATEGORY_DESTROY+CATEGORY_RECOVER。
		Duel.Recover(tp,math.ceil(bc:GetBaseAttack()/2),REASON_EFFECT)
	end
end
