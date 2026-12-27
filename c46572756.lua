--レアル・ジェネクス・ウルティマム
-- 效果：
-- ①：场上的表侧表示的这张卡被破坏送去墓地时，以自己墓地2只「次世代」怪兽为对象才能发动。那些怪兽回到卡组。
function c46572756.initial_effect(c)
	-- ①：场上的表侧表示的这张卡被破坏送去墓地时，以自己墓地2只「次世代」怪兽为对象才能发动。那些怪兽回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(46572756,0))  --"返回卡组"
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c46572756.condition)
	e1:SetTarget(c46572756.target)
	e1:SetOperation(c46572756.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：这张卡从场上送去墓地、送墓原因包含破坏，且离场前为表侧表示
function c46572756.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_DESTROY) and c:IsPreviousPosition(POS_FACEUP)
end
-- 筛选墓地中「次世代」字段且可返回卡组的卡（缺陷：缺少 c:IsType(TYPE_MONSTER) 限定）
function c46572756.filter(c)
	-- 【真实潜在缺陷·YGO264】卡文限定对象为「次世代」怪兽，但此处仅判定 c:IsSetCard(0x2) and c:IsAbleToDeck() 而未限定 c:IsType(TYPE_MONSTER)；实际影响是一旦「次世代」(0x2) 字段存在或未来扩充魔法·陷阱卡时，该函数会将墓地中的「次世代」魔陷卡误判为合法对象；正确写法应改为 return c:IsSetCard(0x2) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
	return c:IsSetCard(0x2) and c:IsAbleToDeck()
end
-- 取对象检查与登记：确认自己墓地至少有2张符合条件的「次世代」卡，选择2张作为对象并登记返回卡组的操作信息
function c46572756.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c46572756.filter(chkc) end
	-- 检查自己墓地是否存在至少2张可作为对象的符合条件卡片
	if chk==0 then return Duel.IsExistingTarget(c46572756.filter,tp,LOCATION_GRAVE,0,2,nil) end
	-- 提示发动方选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地恰好选择2张符合条件的卡作为对象
	local g=Duel.SelectTarget(tp,c46572756.filter,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 登记将所选的2张卡返回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,2,0,0)
end
-- 效果处理：从所有连锁对象中筛出仍与本效果相关联的卡，若数量大于0则洗回卡组
function c46572756.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁登记的全部对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	if sg:GetCount()>0 then
		-- 将仍与本效果相关联的对象卡返回持有者卡组并洗牌
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
