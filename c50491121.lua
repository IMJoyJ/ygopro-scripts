--H・C スパルタス
-- 效果：
-- 1回合1次，对方怪兽的攻击宣言时选择这张卡以外的自己场上1只名字带有「英豪」的怪兽才能发动。这张卡的攻击力直到战斗阶段结束时上升选择的怪兽的原本攻击力数值。
function c50491121.initial_effect(c)
	-- 1回合1次，对方怪兽的攻击宣言时选择这张卡以外的自己场上1只名字带有「英豪」的怪兽才能发动。这张卡的攻击力直到战斗阶段结束时上升选择的怪兽的原本攻击力数值。（缺陷：atktg第25行chkc漏排自身；atkop第38行缺少RESET_DISABLE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(50491121,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCountLimit(1)
	e1:SetCondition(c50491121.atkcon)
	e1:SetTarget(c50491121.atktg)
	e1:SetOperation(c50491121.atkop)
	c:RegisterEffect(e1)
end
-- 发动条件函数：确认当前为对方回合（即对方怪兽攻击宣言时）。【诊断核实/YGO399误报】YGO399按「欧尼斯特」误判此处需校验对方攻击怪兽攻击力>0；但本卡提升的是所选自己「英豪」怪兽的原本攻击力(tc:GetBaseAttack())，与对方怪兽攻击力无关，不应校验对方攻击怪兽攻击力。
function c50491121.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家不是自己，即属于对方怪兽的攻击宣言。
	return Duel.GetTurnPlayer()~=tp
end
-- 目标过滤函数：要求表侧表示且卡名含有「英豪」(0x6f)的怪兽。
function c50491121.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x6f)
end
-- 效果目标函数：验证转移对象、检查存在性与选择这张卡以外的自己场上1只「英豪」怪兽为对象。（缺陷：第25行chkc分支漏排自身，见ID 6）
function c50491121.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真缺陷/YGO304】对象转移校验if chkc then缺少and chkc~=e:GetHandler()，与第26/28行排除e:GetHandler()及卡文“这张卡以外”不一致。若对方连锁暗迁士等转移对象效果，本卡自身可能被非法选为对象。应补充and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c50491121.filter(chkc) end
	-- 检查自己场上是否存在至少1只此卡以外且满足filter的可取对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(c50491121.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向玩家tp发送“请选择表侧表示的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家tp从自己怪兽区选择1只此卡以外的「英豪」怪兽作为效果对象。
	Duel.SelectTarget(tp,c50491121.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果处理函数：若自身和对象均仍表侧在场且与效果相关，则使自身攻击力直到战斗阶段结束时上升对象的原本攻击力。（缺陷：第38行缺少RESET_DISABLE）
function c50491121.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选择的「英豪」对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsFaceup() and c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 这张卡的攻击力直到战斗阶段结束时上升选择的怪兽的原本攻击力数值。（缺陷：SetReset缺少RESET_DISABLE，见ID 13）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetBaseAttack())
		-- 【真缺陷/YGO401】仅作用于自身的攻击力上升效果e1未包含RESET_DISABLE（RESETS_STANDARD不含RESET_DISABLE，且e1未设EFFECT_FLAG_CANNOT_DISABLE）。按官方OCG FAQ 18191与ocgcore(card.cpp:1750/effect.cpp:629)，被无限泡影/效果遮蒙者等临时无效结束后攻击力会错误回弹；应改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_BATTLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		c:RegisterEffect(e1)
	end
end
