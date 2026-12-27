--無欲な壺
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己·对方的墓地的卡合计2张为对象才能发动。那些卡回到持有者卡组。这张卡发动后，不送去墓地而除外。
function c51790181.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己·对方的墓地的卡合计2张为对象才能发动。那些卡回到持有者卡组。这张卡发动后，不送去墓地而除外。【真实缺陷/YGO402】e1 的 SetCategory 仅写了 CATEGORY_TODECK，漏写了 CATEGORY_REMOVE，而 Operation 第28行通过 Duel.Remove 将自身除外。官方 FAQ 亦说明回卡组与自身除外是不同时进行的后续效果处理，建议补充 CATEGORY_REMOVE。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,51790181+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c51790181.target)
	e1:SetOperation(c51790181.activate)
	c:RegisterEffect(e1)
end
-- 发动检查与目标选择函数：确认自己·对方墓地合计存在至少2张可回卡组的卡，让玩家选择其中2张作为对象并设置操作信息
function c51790181.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动合法性检查（chk==0）：确认自己与对方墓地中合计有至少2张能成为对象且可返回卡组的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToDeck,tp,LOCATION_GRAVE,LOCATION_GRAVE,2,nil) end
	-- 向发动玩家发送提示信息“请选择要返回卡组的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从自己·对方墓地合计选择2张可返回卡组的卡作为本效果对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,LOCATION_GRAVE,LOCATION_GRAVE,2,2,nil)
	-- 设置操作信息：声明本效果将使选定的2张对象卡返回卡组（CATEGORY_TODECK）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,2,0,0)
end
-- 效果处理函数：筛选仍与本效果有联系的对象卡并洗回持有者卡组，随后若这张卡仍与效果有联系且作为魔陷发动，则将其除外
function c51790181.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的2张对象卡片组 g
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 将仍与本效果有联系的对象卡片组 sg 以效果原因洗回持有者卡组（SEQ_DECKSHUFFLE）
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	if e:GetHandler():IsRelateToEffect(e) and e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 将这张卡自身以表侧表示效果除外（不送去墓地）。【真实缺陷/YGO402】发动型效果 e1 的 Operation 调用了 Duel.Remove，但 e1:SetCategory 仅声明了 CATEGORY_TODECK 而未包含 CATEGORY_REMOVE。这会导致依赖 SetCategory 进行分类检测的逻辑遗漏该除外行为，应在 SetCategory 中补充 CATEGORY_REMOVE。
		Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
	end
end
