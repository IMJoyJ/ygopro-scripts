--竜剣士マジェスティP
-- 效果：
-- ←2 【灵摆】 2→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：另一边的自己的灵摆区域有「龙剑士」卡或「威风妖怪」卡存在的场合才能发动。原本卡名和那张卡不同的1只「龙剑士」灵摆怪兽从卡组加入手卡。那之后，可以把自己的灵摆区域1张卡破坏。
-- 【怪兽效果】
-- 这个卡名在规则上也当作「威风妖怪」卡使用。这个卡名的②的怪兽效果1回合只能使用1次。
-- ①：自己·对方回合，把这张卡从手卡丢弃才能发动。这个回合中，自己场上的「龙剑士」怪兽不会被对方的效果破坏，对方不能把那些作为效果的对象。
-- ②：这张卡灵摆召唤或者用「龙剑士」卡的效果特殊召唤的场合才能发动。从卡组把1张场地魔法卡加入手卡。那之后，选自己1张手卡丢弃。
function c92332424.initial_effect(c)
	-- ←2 【灵摆】 2→ 为卡片添加灵摆怪兽属性（灵摆召唤与作为魔法卡的发动）
	aux.EnablePendulumAttribute(c)
	-- 这个卡名的灵摆效果1回合只能使用1次。①：另一边的自己的灵摆区域有「龙剑士」卡或「威风妖怪」卡存在的场合才能发动。原本卡名和那张卡不同的1只「龙剑士」灵摆怪兽从卡组加入手卡。那之后，可以把自己的灵摆区域1张卡破坏。（缺陷：srop 未用 aux.ExceptThisCard(e)，见第60行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(92332424,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,92332424)
	e1:SetCondition(c92332424.srcon)
	e1:SetTarget(c92332424.srtg)
	e1:SetOperation(c92332424.srop)
	c:RegisterEffect(e1)
	-- ①：自己·对方回合，把这张卡从手卡丢弃才能发动。这个回合中，自己场上的「龙剑士」怪兽不会被对方的效果破坏，对方不能把那些作为效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92332424,2))  --"把这张卡从手卡丢弃"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND)
	e2:SetCost(c92332424.cost)
	e2:SetTarget(c92332424.target)
	e2:SetOperation(c92332424.operation)
	c:RegisterEffect(e2)
	-- 这个卡名的②的怪兽效果1回合只能使用1次。②：这张卡灵摆召唤或者用「龙剑士」卡的效果特殊召唤的场合才能发动。从卡组把1张场地魔法卡加入手卡。那之后，选自己1张手卡丢弃。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(92332424,3))
	e3:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_HANDES_SELF)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,92332425)
	e3:SetCondition(c92332424.thcon)
	e3:SetTarget(c92332424.thtg)
	e3:SetOperation(c92332424.thop)
	c:RegisterEffect(e3)
end
-- 过滤条件：检查卡片是否是「龙剑士」（0xc7）或「威风妖怪」（0xd0）卡
function c92332424.cfilter(c)
	return c:IsSetCard(0xc7,0xd0)
end
-- 灵摆①效果发动条件：检查另一边的自己灵摆区域是否存在「龙剑士」卡或「威风妖怪」卡
function c92332424.srcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查除本卡自身以外的自己灵摆区域是否存在至少 1 张满足 cfilter 的卡
	return Duel.IsExistingMatchingCard(c92332424.cfilter,tp,LOCATION_PZONE,0,1,e:GetHandler())
end
-- 检索过滤条件：检查卡片是否是与 oc 原本卡名不同、可加入手卡的「龙剑士」灵摆怪兽
function c92332424.srfilter(c,oc)
	return not c:IsOriginalCodeRule(oc:GetOriginalCodeRule()) and c:IsSetCard(0xc7) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
-- 灵摆①效果发动时处理：取得另一边灵摆区域的卡 oc，检查卡组是否有符合条件的检索目标并声明回手卡操作信息
function c92332424.srtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己灵摆区域中除本卡以外的另一张卡 oc
		local oc=Duel.GetFirstMatchingCard(nil,tp,LOCATION_PZONE,0,e:GetHandler())
		-- 检查自己卡组中是否存在至少 1 只原本卡名与 oc 不同的「龙剑士」灵摆怪兽可加入手卡
		return Duel.IsExistingMatchingCard(c92332424.srfilter,tp,LOCATION_DECK,0,1,nil,oc)
	end
	-- 设置操作信息：预计从自己卡组将 1 张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 灵摆①效果处理：取得另一边灵摆区域的卡 oc，检索 1 只原本卡名与 oc 不同的「龙剑士」灵摆怪兽加入手卡，那之后可任意破坏自己灵摆区域的 1 张卡
function c92332424.srop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 YGO345】在连锁效果处理中扫描己方灵摆区时直接传入 e:GetHandler() 排除自身而未校验 IsRelateToEffect；若本卡在连锁中被离场又重新放回灵摆区，规则上应视为不同的卡，直接排除会导致错误跳过该卡。应改用 aux.ExceptThisCard(e)（当本卡仍与效果 e 关联时返回自身，否则返回 nil）。
	local oc=Duel.GetFirstMatchingCard(nil,tp,LOCATION_PZONE,0,e:GetHandler())
	if not oc then return end
	-- 向玩家发送提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择 1 只符合检索条件的「龙剑士」灵摆怪兽
	local tc=Duel.SelectMatchingCard(tp,c92332424.srfilter,tp,LOCATION_DECK,0,1,1,nil,oc):GetFirst()
	-- 将选中的怪兽加入手卡，并确认其实际加入成功且位于手卡中
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
		-- 向对方玩家展示检索加入手卡的卡片
		Duel.ConfirmCards(1-tp,tc)
		-- 手动洗切自己手卡
		Duel.ShuffleHand(tp)
		-- 获取自己灵摆区域中的所有卡片组 g
		local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
		-- 若自己灵摆区域有卡，询问玩家是否选 1 张破坏
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(92332424,1)) then  --"是否选自己的灵摆区域1张卡破坏？"
			-- 向玩家发送提示消息：请选择要破坏的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 中断当前效果，使破坏处理与检索处理视为不同时进行
			Duel.BreakEffect()
			-- 为选中的灵摆区卡片显示被选中的高亮提示动画
			Duel.HintSelection(sg)
			-- 以效果原因破坏选中的灵摆区域卡片
			Duel.Destroy(sg,REASON_EFFECT)
		end
	end
end
-- 怪兽①效果代价：检查本卡能否丢弃，并将自身从手卡丢弃作为发动代价
function c92332424.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	-- 将本卡以代价及丢弃原因从手卡送去墓地
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end
-- 怪兽①效果发动时处理：检查本回合玩家 tp 是否尚未适用过该保护效果标识
function c92332424.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查（chk==0）：确认玩家 tp 的 92332424 标识效果数量为 0
	if chk==0 then return Duel.GetFlagEffect(tp,92332424)==0 end
end
-- 怪兽①效果处理：注册本回合内自己场上「龙剑士」怪兽不能成为对方效果对象且不会被对方效果破坏的全局效果，并记录玩家标识防止重复发动
function c92332424.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合中，自己场上的「龙剑士」怪兽不会被对方的效果破坏，对方不能把那些作为效果的对象。这个卡名的②的怪兽效果1回合只能使用1次。②：这张卡灵摆召唤或者用「龙剑士」卡的效果特殊召唤的场合才能发动。从卡组把1张场地魔法卡加入手卡。那之后，选自己1张手卡丢弃。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c92332424.efftg)
	-- 设置过滤值：仅禁止对方的效果将其选为对象
	e1:SetValue(aux.tgoval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家 tp 注册不能成为对方效果对象的全局效果 e1
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 设置过滤值：仅不会被对方的效果破坏
	e2:SetValue(aux.indoval)
	-- 为玩家 tp 注册不会被对方效果破坏的全局效果 e2
	Duel.RegisterEffect(e2,tp)
	-- 为玩家 tp 注册本回合的标识效果（92332424），避免同回合重复发动手卡丢弃保护效果
	Duel.RegisterFlagEffect(tp,92332424,RESET_PHASE+PHASE_END,0,1)
end
-- 保护效果范围过滤：仅适用于「龙剑士」（0xc7）怪兽
function c92332424.efftg(e,c)
	return c:IsSetCard(0xc7)
end
-- 怪兽②效果发动条件：本卡必须是通过灵摆召唤，或者用「龙剑士」（0xc7）卡的效果特殊召唤登场
function c92332424.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_PENDULUM) or c:IsSpecialSummonSetCard(0xc7)
end
-- 过滤条件：检查卡片是否是可加入手卡的场地魔法卡
function c92332424.thfilter(c)
	return c:IsType(TYPE_FIELD) and c:IsAbleToHand()
end
-- 怪兽②效果发动时处理：检查卡组是否存在可检索的场地魔法卡，并声明回手卡与丢弃自己手卡的操作信息
function c92332424.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查（chk==0）：确认自己卡组存在至少 1 张可加入手卡的场地魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c92332424.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组将 1 张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 设置操作信息：预计从自己手卡丢弃 1 张卡（CATEGORY_HANDES_SELF）
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- 怪兽②效果处理：从自己卡组检索 1 张场地魔法卡加入手卡并展示洗切，那之后隔开时点并选自己 1 张手卡丢弃
function c92332424.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择 1 张场地魔法卡
	local tc=Duel.SelectMatchingCard(tp,c92332424.thfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	-- 将选中的场地魔法卡加入手卡，并确认其实际加入成功且位于手卡中
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
		-- 向对方玩家展示检索加入手卡的场地魔法卡
		Duel.ConfirmCards(1-tp,tc)
		-- 手动洗切自己手卡
		Duel.ShuffleHand(tp)
		-- 中断当前效果，使之后的丢弃手卡与检索视为不同时进行
		Duel.BreakEffect()
		-- 让玩家选择自己 1 张手卡以效果原因丢弃
		Duel.DiscardHand(tp,nil,1,1,REASON_DISCARD+REASON_EFFECT,nil)
	end
end
