--地獄詩人ヘルポエマー
-- 效果：
-- 这张卡不能作从墓地的特殊召唤。
-- ①：被战斗破坏的这张卡在墓地存在的场合，对方战斗阶段结束时发动。这张卡在墓地存在的场合，对方手卡随机选1张丢弃。
function c76052811.initial_effect(c)
	-- 这张卡不能作从墓地的特殊召唤。（不可无效、不可复制、仅对自身墓地生效的特殊召唤限制效果外文本）
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SINGLE_RANGE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- ①：被战斗破坏的这张卡在墓地存在的场合，……（内部辅助登记器e2，用于在战斗破坏送墓后给自身注册标识76052811）。[隐患/YGO344] e2缺少EFFECT_FLAG_CANNOT_DISABLE，若此前处于无效状态可能导致regop漏注册。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	-- 设置e2的触发事件为被战斗破坏（EVENT_BATTLE_DESTROYED）。[脚本隐患/YGO344] e2是用于记录战斗破坏送墓的SINGLE+CONTINUOUS内部标记器，未设置EFFECT_FLAG_CANNOT_DISABLE；若这张卡被效果无效时战破送墓，可能导致regop无法触发而漏注册76052811标识，使墓地的①效果不能发动，建议为e2添加e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetOperation(c76052811.regop)
	c:RegisterEffect(e2)
	-- ……对方战斗阶段结束时发动。这张卡在墓地存在的场合，对方手卡随机选1张丢弃。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(76052811,0))  --"丢弃手牌"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCategory(CATEGORY_HANDES_OPPO)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1)
	e3:SetCondition(c76052811.hdcon)
	e3:SetTarget(c76052811.hdtg)
	e3:SetOperation(c76052811.hdop)
	c:RegisterEffect(e3)
end
-- e2的登记处理：若这张卡因战斗破坏位于墓地，则在自身注册标识效果76052811（离场/移动等RESET_EVENT+RESETS_STANDARD时重置）。
function c76052811.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_BATTLE) then
		c:RegisterFlagEffect(76052811,RESET_EVENT+RESETS_STANDARD,0,0)
	end
end
-- ①效果的发动条件：当前是对方回合，且这张卡身上带有76052811标识（即被战斗破坏送入墓地后未离开墓地）。
function c76052811.hdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（~=tp），且自身存在76052811标识效果。
	return Duel.GetTurnPlayer()~=tp and e:GetHandler():GetFlagEffect(76052811)~=0
end
-- ①效果的发动检查与信息设置：必发效果总是满足发动条件，并设置丢弃对方1张手卡的操作信息。
function c76052811.hdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计因效果丢弃对方（1-tp）1张手卡（CATEGORY_HANDES_OPPO）。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_OPPO,nil,0,1-tp,1)
end
-- ①效果的处理：若这张卡仍在墓地（与效果有联系），则从对方手卡随机选1张作为效果丢弃。
function c76052811.hdop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 获取对方（1-tp）的所有手卡作为卡片组g。
		local g=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
		if g:GetCount()==0 then return end
		local sg=g:RandomSelect(1-tp,1)
		-- 将随机选出的对方手卡sg以效果丢弃的方式送去墓地（REASON_DISCARD+REASON_EFFECT）。
		Duel.SendtoGrave(sg,REASON_DISCARD+REASON_EFFECT)
	end
end
