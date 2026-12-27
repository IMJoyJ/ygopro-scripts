--ミレニアム・アイズ・イリュージョニスト
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把这张卡从手卡丢弃，以对方场上1只效果怪兽为对象才能发动。选自己场上1只「眼纳祭神」融合怪兽或者「纳祭之魔」把作为对象的对方的效果怪兽当作那个效果的装备卡使用来装备。这个效果在对方回合也能发动。
-- ②：场上有「眼纳祭神」融合怪兽或者「纳祭之魔」特殊召唤的场合发动。墓地的这张卡加入手卡。
function c89785779.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：把这张卡从手卡丢弃，以对方场上1只效果怪兽为对象才能发动。选自己场上1只「眼纳祭神」融合怪兽或者「纳祭之魔」把作为对象的对方的效果怪兽当作那个效果的装备卡使用来装备。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(89785779,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,89785779)
	e1:SetCost(c89785779.eqcost)
	e1:SetTarget(c89785779.eqtg)
	e1:SetOperation(c89785779.eqop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：场上有「眼纳祭神」融合怪兽或者「纳祭之魔」特殊召唤的场合发动。墓地的这张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(89785779,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,89785780)
	e2:SetCondition(c89785779.thcon)
	e2:SetTarget(c89785779.thtg)
	e2:SetOperation(c89785779.thop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价函数：检查并从手卡丢弃自身送去墓地。
function c89785779.eqcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 将这张卡作为代价从手卡丢弃并送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 对象怪兽过滤函数：检查是否为表侧表示、效果怪兽且能够改变控制权。
function c89785779.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT) and c:IsAbleToChangeControler()
end
-- 装备主体过滤函数：检查己方场上是否存在未无效且具备can_equip_monster方法并允许继续装备的「眼纳祭神」融合怪兽或「纳祭之魔」。
function c89785779.eqfilter(c)
	local m=_G["c"..c:GetCode()]
	return m and c:IsFaceup() and ((c:IsSetCard(0x1110) and c:IsType(TYPE_FUSION)) or c:IsCode(64631466))
		and not c:IsDisabled() and m.can_equip_monster and m.can_equip_monster(c)
end
-- ①效果的对象检查与选择函数：检查对象转移合法性、发动条件及选取对方场上1只效果怪兽作为对象。注意：第43行if chkc分支存在YGO304缺陷，详见第8条注释。
function c89785779.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验缺少单侧控制者限定（如chkc:IsControler(1-tp)）且位置使用了过宽的chkc:IsOnField()，与卡文“对方场上1只效果怪兽”及同函数单侧Duel.IsExistingTarget(tp,0,LOCATION_MZONE,...)矛盾。影响：发生对象转移效果校验时可能将己方怪兽误判为合法对象（虽eqop中补判了IsControler(1-tp)避免实际装备，但转移选择阶段仍会异常）。正确写法：if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c89785779.filter(chkc) end。
	if chkc then return chkc:IsOnField() and c89785779.filter(chkc) and chkc~=e:GetHandler() end
	-- 检查发动时自己魔法与陷阱区是否至少有1个空位用于放置装备卡。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查对方怪兽区是否存在至少1只满足filter条件（表侧效果怪兽且可改变控制权）的怪兽可作为对象。
		and Duel.IsExistingTarget(c89785779.filter,tp,0,LOCATION_MZONE,1,nil)
		-- 检查自己怪兽区是否存在至少1只满足eqfilter条件且可继续装备怪兽的「眼纳祭神」融合怪兽或「纳祭之魔」。
		and Duel.IsExistingMatchingCard(c89785779.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方玩家发送选择提示信息：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让己方从对方怪兽区选择1只满足filter条件的怪兽并设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,c89785779.filter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ①效果的处理函数：获取目标对方怪兽，在己方场上选择1只符合条件的「眼纳祭神」融合怪兽或「纳祭之魔」，调用其脚本中的equip_monster方法将对象怪兽作为装备卡装备。
function c89785779.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动①效果时指定的对方场上效果怪兽对象。
	local tc1=Duel.GetFirstTarget()
	-- 向己方玩家发送选择提示信息：“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让己方从自己怪兽区选择1只满足eqfilter条件的「眼纳祭神」融合怪兽或「纳祭之魔」。
	local g=Duel.SelectMatchingCard(tp,c89785779.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc2=g:GetFirst()
	if not tc2 then return end
	local m=_G["c"..tc2:GetCode()]
	if tc1:IsFaceup() and tc1:IsRelateToEffect(e) and tc1:IsControler(1-tp) then
		m.equip_monster(tc2,tp,tc1)
	end
end
-- ②效果的触发过滤函数：检查被特殊召唤的怪兽是否为表侧表示的「眼纳祭神」融合怪兽或「纳祭之魔」。
function c89785779.thfilter(c)
	return c:IsFaceup() and ((c:IsSetCard(0x1110) and c:IsType(TYPE_FUSION)) or c:IsCode(64631466))
end
-- ②效果的发动条件函数：检查本次特殊召唤事件组eg中是否存在满足thfilter条件的怪兽。
function c89785779.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c89785779.thfilter,1,nil)
end
-- ②效果的目标函数：必发效果始终可发动，并设置将自身加入手卡的操作信息。
function c89785779.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置将墓地的这张卡加入手卡的操作信息（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：若这张卡仍在墓地且与效果保持联系，则将其加入手卡。
function c89785779.thop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡加入持有者手卡。
		Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
	end
end
