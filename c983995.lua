--リ・バウンド
-- 效果：
-- 要让场上的卡回到手卡的效果由对方发动时才能发动。那个效果无效，从对方的手卡·场上选1张卡送去墓地。此外，盖放的这张卡被对方破坏送去墓地时，从卡组抽1张卡。
function c983995.initial_effect(c)
	-- 要让场上的卡回到手卡的效果由对方发动时才能发动。那个效果无效，从对方的手卡·场上选1张卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c983995.condition)
	e1:SetTarget(c983995.target)
	e1:SetOperation(c983995.operation)
	c:RegisterEffect(e1)
	-- 此外，盖放的这张卡被对方破坏送去墓地时，从卡组抽1张卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(983995,0))  --"抽卡"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c983995.drcon)
	e2:SetTarget(c983995.drtg)
	e2:SetOperation(c983995.drop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：校验对方发动且连锁可被无效，排除已在处理无效魔法·陷阱发动的连锁（避免把无效发动本身当作回手卡），并确认对方效果确实要把场上的卡回到手卡。
function c983995.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 【缺陷警告 / YGO347 确认属真实缺陷】限制仅在对方发动且Duel.IsChainNegatable(ev)为真时可发动；但卡文为“那个效果无效”且结算调用的是Duel.NegateEffect(ev)（检查EFFECT_CANNOT_DISEFFECT），而IsChainNegatable检查的是发动无效（EFFECT_CANNOT_INACTIVATE，见ocgcore field.cpp:3435与3466），两者校验不匹配会导致该发动时不能发动、不该发动时反而可发动并空发提前return，应改用Duel.IsChainDisablable(ev)。
	if rp==tp or not Duel.IsChainNegatable(ev) then return false end
	if re:IsHasCategory(CATEGORY_NEGATE)
		-- 检查若前一个连锁是魔法·陷阱卡的发动且当前连锁含CATEGORY_NEGATE，则不满足发动条件（返回false）。
		and Duel.GetChainInfo(ev-1,CHAININFO_TRIGGERING_EFFECT):IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	-- 读取当前待处理连锁ev中CATEGORY_TOHAND分类的操作信息（是否存在ex、目标组tg、目标数量tc）。
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_TOHAND)
	return ex and tg~=nil and tc+tg:FilterCount(Card.IsOnField,nil)-tg:GetCount()>0
end
-- ①效果的目标与操作信息函数：确认对方手卡或场上至少有1张卡，并登记效果无效化与对方手卡·场上1张卡送墓的操作信息。
function c983995.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：确认对方的手卡与场上合计至少有1张卡可供送去墓地。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD+LOCATION_HAND)>0 end
	-- 登记操作信息：预计使触发连锁的卡片eg的效果无效化。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	-- 登记操作信息：预计从对方的手卡·场上选择1张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_HAND)
end
-- ①效果的结算处理函数：先使触发连锁的效果无效，无效成功后再从对方手卡·场上不取对象选1张卡送去墓地。
function c983995.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使触发连锁ev的效果无效，若无效失败则直接结束结算，不执行后续送墓处理。
	if not Duel.NegateEffect(ev) then return end
	-- 提示玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从对方手卡·场上不取对象选择1张卡记为g。
	local g=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_ONFIELD+LOCATION_HAND,1,1,nil)
	if g:GetCount()~=0 then
		-- 将所选卡g以效果原因送去墓地。
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ②效果的发动条件函数：确认这张卡是自己场上里侧盖放状态下被对方效果破坏而送去墓地的。
function c983995.drcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return bit.band(r,REASON_DESTROY)~=0 and rp==1-tp and c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEDOWN)
end
-- ②效果的目标与操作信息函数：必发效果始终可通过发动检测，指定自己为对象玩家、抽卡参数为1并登记抽卡操作信息。
function c983995.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的对象玩家为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 设置当前连锁的参数值为1（抽1张卡）。
	Duel.SetTargetParam(1)
	-- 登记操作信息：预计自己从卡组抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的结算处理函数：读取对象玩家与抽卡数量参数并执行抽卡。
function c983995.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与抽卡数量参数d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让对象玩家p以效果原因从卡组抽d张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
