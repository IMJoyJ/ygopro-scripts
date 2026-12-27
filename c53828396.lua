--瞬着ボマー
-- 效果：
-- 里侧守备表示的这张卡被对方怪兽攻击的场合，不进行伤害计算让这张卡变成攻击怪兽的装备卡。下次的对方回合的准备阶段时，那只装备怪兽破坏。
function c53828396.initial_effect(c)
	-- 里侧守备表示的这张卡被对方怪兽攻击的场合，不进行伤害计算让这张卡变成攻击怪兽的装备卡。下次的对方回合的准备阶段时，那只装备怪兽破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(53828396,0))  --"变成装备卡"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_BATTLE_CONFIRM)
	e1:SetCondition(c53828396.eqcon)
	e1:SetOperation(c53828396.eqop)
	c:RegisterEffect(e1)
end
-- 发动条件：这张卡是被攻击目标，且在本次战斗发生前处于里侧守备表示
function c53828396.eqcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断被攻击怪兽是否为自身，且自身战斗前表示形式为里侧守备表示（POS_FACEDOWN_DEFENSE）
	return Duel.GetAttackTarget()==e:GetHandler() and e:GetHandler():GetBattlePosition()==POS_FACEDOWN_DEFENSE
end
-- 装备处理：若双方仍与战斗相关，无魔陷空位或攻击怪兽变成里侧则破坏自身；否则将自身装备给攻击怪兽，并赋予装备限制e1和延迟破坏效果e2
function c53828396.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次战斗的攻击怪兽
	local tc=Duel.GetAttacker()
	if not tc:IsRelateToBattle() or not c:IsRelateToBattle() then return end
	-- 检查自己魔陷区是否已满或攻击怪兽已变成里侧表示
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsFacedown() then
		-- 若无法装备，则以效果原因破坏这张卡自身
		Duel.Destroy(c,REASON_EFFECT)
		return
	end
	-- 将这张卡作为自己的装备卡装备给攻击怪兽tc
	Duel.Equip(tp,c,tc)
	-- 为装备卡赋予装备对象限制：仅能装备给原本攻击自己的那只怪兽
	local e1=Effect.CreateEffect(tc)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c53828396.eqlimit)
	c:RegisterEffect(e1)
	-- 下次的对方回合的准备阶段时，那只装备怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(53828396,1))  --"破坏"
	-- 【真实残留缺陷/Info】虚标CATEGORY_DAMAGE！卡文无任何效果伤害描述，desop及关联函数也未调用Duel.Damage（第64-65行还残留着空if分支，疑似复制模板删除伤害逻辑后留下的痕迹），会导致分类判定误判，应改为e2:SetCategory(CATEGORY_DESTROY)
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c53828396.descon)
	e2:SetTarget(c53828396.destg)
	e2:SetOperation(c53828396.desop)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN,2)
	c:RegisterEffect(e2)
end
-- 装备限制判断函数：只允许装备对象为e的Owner（即原本的攻击怪兽tc）
function c53828396.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 延迟破坏触发条件：当前回合为对方的回合
function c53828396.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方
	return Duel.GetTurnPlayer()~=tp
end
-- 延迟破坏目标函数：必发效果始终返回true，获取装备怪兽建立效果联系并存入LabelObject，登记破坏操作信息
function c53828396.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local ec=e:GetHandler():GetEquipTarget()
	ec:CreateEffectRelation(e)
	e:SetLabelObject(ec)
	-- 登记破坏装备怪兽ec的操作信息（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,ec,1,0,0)
end
-- 延迟破坏处理：确认自身与装备怪兽均仍与效果相关且装备怪兽表侧存在时，破坏装备怪兽
function c53828396.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local ec=e:GetLabelObject()
	if ec:IsRelateToEffect(e) and ec:IsFaceup() then
		-- 尝试以效果原因破坏装备怪兽ec，此处保留了空then分支（疑似旧模板删除伤害逻辑后的残留）
		if Duel.Destroy(ec,REASON_EFFECT)~=0 then
		-- 若装备怪兽未被破坏成功，则改为以效果原因破坏这张卡自身
		else Duel.Destroy(c,REASON_EFFECT) end
	end
end
