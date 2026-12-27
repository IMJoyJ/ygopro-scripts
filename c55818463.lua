--死王リッチーロード
-- 效果：
-- 这张卡上级召唤的场合，解放的怪兽必须是暗属性怪兽。
-- ①：这张卡被效果解放送去墓地的场合发动。墓地的这张卡加入手卡。
function c55818463.initial_effect(c)
	-- 这张卡上级召唤的场合，解放的怪兽必须是暗属性怪兽。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_TRIBUTE_LIMIT)
	e1:SetValue(c55818463.tlimit)
	c:RegisterEffect(e1)
	-- ①：这张卡被效果解放送去墓地的场合发动。墓地的这张卡加入手卡。（注：e2漏设SetCategory(CATEGORY_TOHAND)）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55818463,0))  --"返回手牌"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_RELEASE)
	e2:SetCondition(c55818463.retcon)
	e2:SetTarget(c55818463.rettg)
	e2:SetOperation(c55818463.retop)
	c:RegisterEffect(e2)
end
-- 解放限制判定：禁止解放非暗属性怪兽用于此卡的上级召唤
function c55818463.tlimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_DARK)
end
-- ①效果发动条件：此卡因效果被解放且当前位于墓地
function c55818463.retcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and e:GetHandler():IsReason(REASON_EFFECT)
end
-- ①效果对象阶段：必发效果始终返回true，并登记自身回手卡的操作信息
function c55818463.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记将墓地的此卡自身加入手卡的操作信息（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ①效果处理：若此卡仍与效果有联系，将自身加入手卡并给对方确认
function c55818463.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 【脚本缺陷/YGO402】此处调用Duel.SendtoHand将自身加入手卡，但发动型效果e2的初始化中完全漏掉了e2:SetCategory(CATEGORY_TOHAND)；虽然rettg中调用了SetOperationInfo，但漏设SetCategory会导致依赖Effect.IsHasCategory(CATEGORY_TOHAND)的效果判定异常，应补上e2:SetCategory(CATEGORY_TOHAND)
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 给对方确认加入手卡的此卡
		Duel.ConfirmCards(1-tp,c)
	end
end
