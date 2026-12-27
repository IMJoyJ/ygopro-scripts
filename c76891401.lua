--神海竜ギシルノドン
-- 效果：
-- 调整＋调整以外的3星怪兽1只
-- 场上表侧表示存在的3星以下的怪兽被送去墓地时，这张卡的攻击力直到这个回合的结束阶段时变成3000。
function c76891401.initial_effect(c)
	-- 指定同调召唤素材：任意调整怪兽与1只调整以外的3星怪兽。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsLevel,3),1,1)
	c:EnableReviveLimit()
	-- 场上表侧表示存在的3星以下的怪兽被送去墓地时，这张卡的攻击力直到这个回合的结束阶段时变成3000。（注：脚本filter仅检查墓地等级且atkop缺少IsRelateToEffect与IsFaceup检查，e1的SetReset亦缺少RESET_DISABLE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(76891401,0))  --"攻击力变成3000"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c76891401.atkcon)
	e1:SetOperation(c76891401.atkop)
	c:RegisterEffect(e1)
end
-- 筛选送去墓地的卡中满足等级3以下、此前位于场上且为表侧表示的卡。（注：此处c:IsLevelBelow(3)读取的是墓地中的等级而非离场前场上等级，与官方裁定“场上适用等级为4以上时不发动”存在偏差）
function c76891401.filter(c)
	return c:IsLevelBelow(3) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
end
-- 判断本次送去墓地的事件组eg中是否存在至少1张满足filter条件的卡；因效果为EFFECT_TYPE_TRIGGER_F，ocgcore(effect.cpp:314)默认允许在伤害步骤发动。
function c76891401.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c76891401.filter,1,nil)
end
-- 为这张卡注册一个单卡效果，直到回合结束时把这张卡的攻击力变成3000。（注：未校验c:IsRelateToEffect(e) and c:IsFaceup()，且SetReset缺少RESET_DISABLE）
function c76891401.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这张卡的攻击力直到这个回合的结束阶段时变成3000。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_ATTACK_FINAL)
	-- 【真实缺陷/YGO401】仅作用于自身且由自身赋予的攻击力变化效果(owner==handler)未在SetReset中包含RESET_DISABLE。RESETS_STANDARD不含RESET_DISABLE(effect.h:164)；按官方FAQ 18191，自身效果赋予的攻守变化被效果无效后应永久失效，缺少RESET_DISABLE时在STATUS_DISABLED解除后(如技能抽取中途离场或结束阶段重置顺序错开)攻击力会错误回弹至3000。建议改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e1:SetValue(3000)
	c:RegisterEffect(e1)
end
