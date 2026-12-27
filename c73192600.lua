--星遺物の対焉
-- 效果：
-- ①：连接怪兽之间进行战斗的攻击宣言时才能发动。双方的场上·墓地的怪兽全部回到持有者卡组。这张卡发动过的回合，双方不能连接召唤。
function c73192600.initial_effect(c)
	-- ①：连接怪兽之间进行战斗的攻击宣言时才能发动。双方的场上·墓地的怪兽全部回到持有者卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c73192600.condition)
	e1:SetTarget(c73192600.target)
	e1:SetOperation(c73192600.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：判断当前是否为表侧表示的连接怪兽之间的战斗攻击宣言。
function c73192600.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次攻击宣言的攻击怪兽。
	local a=Duel.GetAttacker()
	-- 获取此次攻击宣言的攻击目标怪兽（直接攻击时为nil）。
	local d=Duel.GetAttackTarget()
	return a and d and a:IsFaceup() and a:IsType(TYPE_LINK) and d:IsFaceup() and d:IsType(TYPE_LINK)
end
-- 过滤条件：是怪兽卡且能够回到卡组。
function c73192600.tdfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- 发动检查与操作信息设置函数：汇总双方场上及墓地的可回卡组怪兽并登记回卡组操作信息。
function c73192600.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方场上（怪兽区）和墓地所有满足回卡组条件的怪兽。
	local g=Duel.GetMatchingGroup(c73192600.tdfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 设置操作信息：预计将双方场上·墓地的这些怪兽全部回到卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- 效果处理函数：将双方场上·墓地的怪兽全部回到持有者卡组，并在作为卡片发动时附加双方本回合不能连接召唤的限制。
function c73192600.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次获取双方场上和墓地的可回卡组怪兽。【真实缺陷/YGO384】：混合区域（LOCATION_MZONE+LOCATION_GRAVE）非取对象结算未做王家长眠之谷判定，王家长眠之谷的disop仅在操作信息区域严格等于LOCATION_GRAVE时自动无效；依据官方裁定（FAQ fid=22387），处理时只要双方墓地存在1只以上怪兽且王家长眠之谷适用，整个效果都会被无效（场上与墓地的怪兽都不回卡组），脚本漏写aux.NecroValleyNegateCheck等检查会导致仍错误将双方场上与墓地怪兽弹回卡组，需补充相关校验。
	local g=Duel.GetMatchingGroup(c73192600.tdfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,nil)
	if g:GetCount()>0 then
		-- 将获取到的怪兽全部以效果原因回到持有者的卡组（额外怪兽回额外卡组）并洗牌。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡发动过的回合，双方不能连接召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,1)
	e1:SetTarget(c73192600.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向当前决斗全局注册该不能连接召唤的永续自肃效果。
	Duel.RegisterEffect(e1,tp)
end
-- 召唤限制过滤函数：禁止双方进行连接召唤（SUMMON_TYPE_LINK）。
function c73192600.splimit(e,c,tp,sumtp,sumpos)
	return bit.band(sumtp,SUMMON_TYPE_LINK)==SUMMON_TYPE_LINK
end
