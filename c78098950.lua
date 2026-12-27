--刀皇－都牟羽沓薙
-- 效果：
-- 这张卡不能特殊召唤。这张卡可以把1只通常召唤的怪兽解放作上级召唤。
-- ①：这张卡召唤·反转的场合发动。对方可以选自身场上的卡任意数量送去墓地。那个场合，双方从卡组抽出那个数量。这个效果发动的回合的结束阶段，双方的场上·墓地的卡以及除外中的卡全部回到持有者卡组。
-- ②：这张卡召唤·反转的回合的结束阶段发动。这张卡回到持有者手卡。
function c78098950.initial_effect(c)
	-- 这张卡不能特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为aux.FALSE（恒返回false），禁止以任何方式特殊召唤
	e0:SetValue(aux.FALSE)
	c:RegisterEffect(e0)
	-- 为这张卡注册灵魂怪兽通用的②效果：召唤·反转的回合的结束阶段回到持有者手卡
	aux.EnableSpiritReturn(c,EVENT_SUMMON_SUCCESS,EVENT_FLIP)
	-- 这张卡可以把1只通常召唤的怪兽解放作上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(78098950,0))  --"把1只通常召唤的怪兽解放作上级召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c78098950.otcon)
	e1:SetOperation(c78098950.otop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_SET_PROC)
	c:RegisterEffect(e2)
	-- ①：这张卡召唤·反转的场合发动。对方可以选自身场上的卡任意数量送去墓地。那个场合，双方从卡组抽出那个数量。【真实缺陷YGO402】：e2:SetCategory仅写了CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION，漏写了CATEGORY_TOGRAVE（效果处理中包含对方选卡送去墓地的Duel.SendtoGrave操作）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(78098950,1))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(c78098950.tg)
	e2:SetOperation(c78098950.op)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_FLIP)
	c:RegisterEffect(e3)
end
-- 定义可作为1只解放素材的怪兽过滤函数otfilter：判断怪兽是否为通常召唤、上级召唤或二重召唤出场
function c78098950.otfilter(c)
	return c:IsSummonType(SUMMON_TYPE_NORMAL) or c:IsSummonType(SUMMON_TYPE_ADVANCE) or c:IsSummonType(SUMMON_TYPE_DUAL)
end
-- 定义上级召唤手续条件函数otcon：确认自身等级7以上、所需最少解放数<=1且存在至少1只符合otfilter的可解放怪兽
function c78098950.otcon(e,c,minc)
	if c==nil then return true end
	-- 获取双方场上满足otfilter条件（通常召唤出场）的怪兽组
	local mg=Duel.GetMatchingGroup(c78098950.otfilter,0,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 检查这张卡等级7星以上、当前最少解放数<=1且可用1只mg中的怪兽作为祭品
	return c:IsLevelAbove(7) and minc<=1 and Duel.CheckTribute(c,1,1,mg)
end
-- 定义上级召唤手续处理函数otop：选择1只符合条件的怪兽作为素材并解放
function c78098950.otop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取双方场上满足otfilter条件（通常召唤出场）的怪兽组
	local mg=Duel.GetMatchingGroup(c78098950.otfilter,0,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 让自己选择1只mg中的怪兽作为上级召唤这张卡的解放素材
	local sg=Duel.SelectTribute(tp,c,1,1,mg)
	c:SetMaterial(sg)
	-- 以召唤素材为原因解放选中的怪兽
	Duel.Release(sg,REASON_SUMMON+REASON_MATERIAL)
end
-- 定义①效果的发动目标与校验函数tg：必发效果发动检测恒返回true
function c78098950.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 定义①效果的处理函数op：若对方场上有可送墓的卡且双方都能抽卡，则询问对方是否选任意数量送去墓地，若至少1张实际进入墓地则双方各抽所选数量。【真实缺陷YGO402】：此处执行了Duel.SendtoGrave但e2:SetCategory未包含CATEGORY_TOGRAVE
function c78098950.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方场上所有可送去墓地的卡组g
	local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,1-tp,LOCATION_ONFIELD,0,nil)
	-- 检查对方场上有可送墓的卡，且双方玩家均满足抽卡条件
	if #g>0 and Duel.IsPlayerCanDraw(tp) and Duel.IsPlayerCanDraw(1-tp)
		-- 询问对方玩家是否选自身场上的卡送去墓地
		and Duel.SelectYesNo(1-tp,aux.Stringid(78098950,2)) then  --"是否选场上的卡送去墓地？"
		-- 向对方玩家发送选择要送去墓地的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local tg=g:Select(1-tp,1,#g,nil)
		-- 【真实脚本缺陷 / YGO402】：此行调用了 Duel.SendtoGrave 将对方选中的卡送去墓地，但所属发动型效果 e2 的 SetCategory 仅声明了 CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION，漏写了 CATEGORY_TOGRAVE，会导致依赖效果静态分类的检测遗漏该送墓处理。应在 e2:SetCategory 中补充 CATEGORY_TOGRAVE
		if #tg>0 and Duel.SendtoGrave(tg,REASON_EFFECT)>0 and tg:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE) then
			-- 让发动玩家（自己）从卡组抽出对方选择的卡的数量（#tg张）
			Duel.Draw(tp,#tg,REASON_EFFECT)
			-- 让对方玩家从卡组抽出对方选择的卡的数量（#tg张）
			Duel.Draw(1-tp,#tg,REASON_EFFECT)
		end
	end
	-- 这个效果发动的回合的结束阶段，双方的场上·墓地的卡以及除外中的卡全部回到持有者卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetOperation(c78098950.todop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将结束阶段全场·墓地·除外回卡组的延迟持续效果注册到自己玩家
	Duel.RegisterEffect(e1,tp)
end
-- 定义结束阶段回卡组处理函数todop：筛选不受王家长眠之谷限制且可回卡组的双方场上·墓地·除外卡并全部洗回持有者卡组
function c78098950.todop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方场上·墓地·除外区所有可回到卡组（经NecroValleyFilter校验）的卡组g
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(Card.IsAbleToDeck),tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,nil)
	if #g==0 then return end
	-- 提示卡片「刀皇-都牟羽沓薙」（78098950）的不入连锁效果正在适用
	Duel.Hint(HINT_CARD,0,78098950)
	-- 将选出的全部卡回到持有者卡组并洗切
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
