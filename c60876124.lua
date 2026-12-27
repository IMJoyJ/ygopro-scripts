--レア・ヴァリュー
-- 效果：
-- ①：自己的魔法与陷阱区域有「宝玉兽」卡2张以上存在的场合才能发动。自己的魔法与陷阱区域1张「宝玉兽」卡由对方选出。对方选的卡送去墓地，自己从卡组抽2张。
function c60876124.initial_effect(c)
	-- ①：自己的魔法与陷阱区域有「宝玉兽」卡2张以上存在的场合才能发动。自己的魔法与陷阱区域1张「宝玉兽」卡由对方选出。对方选的卡送去墓地，自己从卡组抽2张。（注：真实缺陷 YGO402，e1 的 SetCategory 仅写了 CATEGORY_DRAW，漏写了 CATEGORY_TOGRAVE，且 target 也未为送墓操作调用 SetOperationInfo）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c60876124.condition)
	e1:SetTarget(c60876124.target)
	e1:SetOperation(c60876124.activate)
	c:RegisterEffect(e1)
end
-- 过滤器：检查卡片是否为表侧表示的「宝玉兽」（0x1034）卡
function c60876124.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x1034)
end
-- 发动条件：检查自己的魔法与陷阱区域是否存在2张以上表侧表示的「宝玉兽」卡
function c60876124.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔陷区是否有至少2张满足条件的表侧表示「宝玉兽」卡
	return Duel.IsExistingMatchingCard(c60876124.filter,tp,LOCATION_SZONE,0,2,nil)
end
-- 目标设置函数（target）：发动确认时检查自己是否能抽2张卡，并设置抽2张卡的操作信息（漏设 CATEGORY_TOGRAVE 的操作信息）
function c60876124.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：判断自己是否能够通过效果抽2张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 设置当前连锁的操作信息：自己从卡组抽2张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 效果处理函数：获取自己魔陷区表侧表示的「宝玉兽」卡，由对方选择1张送去墓地；若该卡确实被送去墓地，自己从卡组抽2张
function c60876124.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔陷区所有表侧表示的「宝玉兽」卡组成的卡片组
	local g=Duel.GetMatchingGroup(c60876124.filter,tp,LOCATION_SZONE,0,nil)
	if g:GetCount()>0 then
		-- 向对方玩家提示「请选择要送去墓地的卡」
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local sg=g:Select(1-tp,1,1,nil)
		-- 将对方选出的1张「宝玉兽」卡以效果送去墓地（真实缺陷 YGO402：e1 的 SetCategory 仅写了 CATEGORY_DRAW，未包含 CATEGORY_TOGRAVE，且 target 未声明 CATEGORY_TOGRAVE 的 SetOperationInfo；导致依赖 IsHasCategory(CATEGORY_TOGRAVE) 的判定无法识别本卡会把场上的卡送去墓地。正确写法应为 e1:SetCategory(CATEGORY_DRAW+CATEGORY_TOGRAVE) 并在 target 中补充对应的 SetOperationInfo）
		Duel.SendtoGrave(sg,REASON_EFFECT)
		if sg:GetFirst():IsLocation(LOCATION_GRAVE) then
			-- 确认所选卡片已进入墓地后，自己以效果从卡组抽2张卡
			Duel.Draw(tp,2,REASON_EFFECT)
		end
	end
end
