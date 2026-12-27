--カイザー・サクリファイス
-- 效果：
-- 这张卡为祭品的祭品召唤成功时，这张卡回到手卡。
function c72237166.initial_effect(c)
	-- 这张卡为祭品的祭品召唤成功时，这张卡回到手卡。【脚本缺陷/YGO402】e1漏写了e1:SetCategory(CATEGORY_TOHAND)。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(72237166,0))  --"返回手牌"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_RELEASE)
	e1:SetCondition(c72237166.retcon)
	e1:SetTarget(c72237166.rettg)
	e1:SetOperation(c72237166.retop)
	c:RegisterEffect(e1)
end
-- 效果的发动条件函数：检查这张卡被解放的原因是否包含召唤（REASON_SUMMON，即作为祭品进行祭品召唤）。
function c72237166.retcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_SUMMON)
end
-- 效果的目标检查函数：因是必发效果所以始终满足发动条件，并登记回手操作信息。
function c72237166.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：将这张卡自身（1张）返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 效果的处理函数：若这张卡仍与该效果有关联，则将其返回手卡并给对方确认。
function c72237166.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 【真实脚本缺陷/YGO402】此处调用Duel.SendtoHand将自身回手，且rettg中已设置CATEGORY_TOHAND的操作信息，但e1在注册时漏写了e1:SetCategory(CATEGORY_TOHAND)。这会导致依赖GetCategory/IsHasCategory检查效果分类的卡片或逻辑漏判此效果，应在e1注册处补上e1:SetCategory(CATEGORY_TOHAND)。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家展示回到手卡的这张卡。
		Duel.ConfirmCards(1-tp,c)
	end
end
