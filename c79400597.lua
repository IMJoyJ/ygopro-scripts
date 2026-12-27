--静冠の呪眼
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：这张卡也能从自己墓地把1张「咒眼」卡除外来发动。那个场合，自己从卡组抽1张。
-- ②：1回合1次，有「太阴之咒眼」装备的自己的「咒眼」怪兽向对方怪兽攻击的伤害计算后才能发动。那只对方怪兽除外。
-- ③：魔法与陷阱区域的这张卡被效果破坏的场合，以除外的最多3张自己的「咒眼」卡为对象才能发动。那些卡回到墓地。
function c79400597.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：这张卡也能从自己墓地把1张「咒眼」卡除外来发动。那个场合，自己从卡组抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,79400597+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c79400597.target)
	e1:SetOperation(c79400597.activate)
	c:RegisterEffect(e1)
	-- ②：1回合1次，有「太阴之咒眼」装备的自己的「咒眼」怪兽向对方怪兽攻击的伤害计算后才能发动。那只对方怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetCode(EVENT_BATTLED)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c79400597.rmtg)
	e2:SetOperation(c79400597.rmop)
	c:RegisterEffect(e2)
	-- ③：魔法与陷阱区域的这张卡被效果破坏的场合，以除外的最多3张自己的「咒眼」卡为对象才能发动。那些卡回到墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(c79400597.tgcon)
	e3:SetTarget(c79400597.tgtg)
	e3:SetOperation(c79400597.tgop)
	c:RegisterEffect(e3)
end
-- 定义代价过滤函数：筛选卡名带有「咒眼」（0x129）且可以作为代价除外的卡。
function c79400597.costfilter(c)
	return c:IsSetCard(0x129) and c:IsAbleToRemoveAsCost()
end
-- ①效果发动时的目标与可选代价处理：可选择除外自己墓地1张「咒眼」卡来发动，选择后记录Label为1并登记抽1张卡的操作信息。
function c79400597.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 检查自己墓地是否存在至少1张可作为代价除外的「咒眼」卡。
	if Duel.IsExistingMatchingCard(c79400597.costfilter,tp,LOCATION_GRAVE,0,1,nil)
		-- 检查自己是否可以效果抽1张卡，并弹窗询问玩家是否除外墓地「咒眼」卡来发动并抽卡。
		and Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(79400597,0)) then  --"是否除外墓地「咒眼」卡并抽卡？"
		-- 向发动玩家发送选择提示信息：“请选择要除外的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让玩家从自己墓地选择1张满足代价条件的「咒眼」卡。
		local g=Duel.SelectMatchingCard(tp,c79400597.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
		-- 将选中的「咒眼」卡以表侧表示除外作为发动代价（REASON_COST）。
		Duel.Remove(g,POS_FACEUP,REASON_COST)
		e:SetLabel(1)
		-- 登记当前连锁的操作信息：预计让发动者从卡组抽1张卡（CATEGORY_DRAW）。
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	else
		e:SetLabel(0)
	end
end
-- ①效果的处理函数：若这张卡仍与效果保持联系且发动时支付了除外代价（Label为1），则抽1张卡。
function c79400597.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) and e:GetLabel()==1 then
		-- 让发动者以效果原因抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
-- ②效果的目标与发动条件检查：确认存在被攻击怪兽、该怪兽可被除外、攻击怪兽为自己控制且带有「咒眼」字段并装备有「太阴之咒眼」（44133040）。
function c79400597.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取此次战斗中进行攻击的怪兽。
	local a=Duel.GetAttacker()
	-- 获取此次战斗中的攻击对象怪兽。
	local d=Duel.GetAttackTarget()
	if chk==0 then return d~=nil and d:IsAbleToRemove() and a:IsControler(tp) and a:IsSetCard(0x129)
		and a:GetEquipGroup() and a:GetEquipGroup():IsExists(Card.IsCode,1,nil,44133040) end
	e:SetLabelObject(d)
	-- 登记当前连锁的操作信息：预计将攻击对象怪兽除外（CATEGORY_REMOVE）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,d,1,0,0)
end
-- ②效果的处理函数：若这张卡仍与效果保持联系且被攻击怪兽仍与战斗保持联系，则将其除外。
function c79400597.rmop(e,tp,eg,ep,ev,re,r,rp)
	local d=e:GetLabelObject()
	if e:GetHandler():IsRelateToEffect(e) and d:IsRelateToBattle() then
		-- 将记录的对方攻击对象怪兽以表侧表示效果除外。
		Duel.Remove(d,POS_FACEUP,REASON_EFFECT)
	end
end
-- ③效果的发动条件函数：检查这张卡是否因效果原因被破坏且之前位于魔法与陷阱区域。
function c79400597.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_SZONE)
end
-- 定义③效果的过滤函数：筛选表侧表示且卡名带有「咒眼」（0x129）的卡。
function c79400597.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x129)
end
-- ③效果的目标处理函数：选择自己除外区最多3张表侧表示「咒眼」卡作为对象并登记回到墓地的操作信息。
function c79400597.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移时的合法性校验：检查转移后的对象是否位于除外区且满足filter条件。 [轻微缺陷/YGO304：缺少单侧控制者限定chkc:IsControler(tp)，与卡文“自己的「咒眼」卡”及同函数单侧Duel.IsExistingTarget/SelectTarget(tp,LOCATION_REMOVED,0,...)不一致；当前OCG暂无非场上（除外区）转对象卡，故实战影响极低，属防御性/规范性修正，正确写法应补充chkc:IsControler(tp)]
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and c79400597.filter(chkc) end
	-- 发动条件检查：确认自己除外区至少存在1张可作为对象的表侧表示「咒眼」卡。
	if chk==0 then return Duel.IsExistingTarget(c79400597.filter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 向发动玩家发送选择提示信息：“请选择要回到墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(79400597,1))  --"请选择要回到墓地的卡"
	-- 让玩家从自己除外区选择1至3张表侧表示「咒眼」卡并将其设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,c79400597.filter,tp,LOCATION_REMOVED,0,1,3,nil)
	-- 登记当前连锁的操作信息：预计将所选对象卡返回墓地（CATEGORY_TOGRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,g:GetCount(),0,0)
end
-- ③效果的处理函数：筛选仍与效果保持联系的对象卡，若仍有卡片则使其回到墓地。
function c79400597.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁发动时指定的所有对象卡组。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=tg:Filter(Card.IsRelateToEffect,nil,e)
	if sg:GetCount()>0 then
		-- 将仍与效果保持联系的对象卡以效果原因返回墓地（REASON_EFFECT+REASON_RETURN）。
		Duel.SendtoGrave(sg,REASON_EFFECT+REASON_RETURN)
	end
end
