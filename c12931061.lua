--U.A.ハイパー・スタジアム
-- 效果：
-- 这个卡名在规则上也当作「方程式运动员」卡使用。这个卡名的卡在1回合只能发动1张。
-- ①：作为这张卡的发动时的效果处理，可以从卡组把1只「超级运动员」怪兽或者「方程式运动员」怪兽加入手卡或从自己墓地选1张「超级运动员体育场」加入手卡。
-- ②：把手卡1张场地魔法卡给对方观看，支付1000基本分才能发动。这个回合，自己在通常召唤外加上只有1次，可以把1只「超级运动员」怪兽或者「方程式运动员」怪兽召唤。
function c12931061.initial_effect(c)
	-- 记录这张卡的文本中记载了「超级运动员体育场」（19814508）
	aux.AddCodeList(c,19814508)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，可以从卡组把1只「超级运动员」怪兽或者「方程式运动员」怪兽加入手卡或从自己墓地选1张「超级运动员体育场」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCountLimit(1,12931061+EFFECT_COUNT_CODE_OATH)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c12931061.target)
	e1:SetOperation(c12931061.activate)
	c:RegisterEffect(e1)
	-- ②：把手卡1张场地魔法卡给对方观看，支付1000基本分才能发动。这个回合，自己在通常召唤外加上只有1次，可以把1只「超级运动员」怪兽或者「方程式运动员」怪兽召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12931061,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCost(c12931061.excost)
	e2:SetTarget(c12931061.extg)
	e2:SetOperation(c12931061.exop)
	c:RegisterEffect(e2)
end
-- 效果①的发动检测：卡的发动本身总是允许发动（检索/回收为可选处理）
function c12931061.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 筛选可加入手卡的卡组内「超级运动员」/「方程式运动员」怪兽或自己墓地内的「超级运动员体育场」（19814508）
function c12931061.thfilter(c)
	if not c:IsAbleToHand() then return false end
	return c:IsLocation(LOCATION_DECK) and c:IsSetCard(0xb2,0x107) and c:IsType(TYPE_MONSTER)
		or c:IsLocation(LOCATION_GRAVE) and c:IsCode(19814508)
end
-- 效果①的处理：从卡组或墓地选符合条件的卡加入手卡
function c12931061.activate(e,tp,eg,ep,ev,re,r,rp)
	-- [YGO384 真实脚本缺陷] 获取卡组和墓地中满足 thfilter 的卡片组；因混合区域含 LOCATION_GRAVE 且未用 aux.NecroValleyFilter 过滤，同时 target 未设 OperationInfo（王家长眠之谷 disop 仅在参数严格等于 LOCATION_GRAVE 时自动无效），导致王家长眠之谷适用时仍可非法将墓地的「超级运动员体育场」加入手卡，违反裁定
	local g=Duel.GetMatchingGroup(c12931061.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	local sel=1
	-- 提示玩家选择是否将符合条件的卡加入手卡
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(12931061,0))  --"是否把卡加入手卡？"
	if g:GetCount()>0 then
		-- 若有符合条件的卡，让玩家在「是」（1213）与「否」（1214）之间选择
		sel=Duel.SelectOption(tp,1213,1214)
	else
		-- 若无符合条件的卡，仅显示「否」（1214）并映射结果为1
		sel=Duel.SelectOption(tp,1214)+1
	end
	if sel==0 then
		-- 提示玩家选择要加入手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将玩家选择的1张卡加入手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的卡片
		Duel.ConfirmCards(1-tp,sg)
	end
end
-- 筛选手卡中未公开的场地魔法卡
function c12931061.cfilter(c)
	return c:IsType(TYPE_FIELD) and not c:IsPublic()
end
-- 检查并支付效果②的发动代价
function c12931061.excost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡是否存在未公开的场地魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c12931061.cfilter,tp,LOCATION_HAND,0,1,nil)
		-- 检查自己是否能支付1000基本分
		and Duel.CheckLPCost(tp,1000)
	end
	-- 提示玩家选择给对方确认的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让玩家从手卡选择1张未公开的场地魔法卡
	local g=Duel.SelectMatchingCard(tp,c12931061.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 向对方公开确认所选场地魔法卡
	Duel.ConfirmCards(1-tp,g)
	-- 洗切自己的手卡
	Duel.ShuffleHand(tp)
	-- 支付1000基本分作为代价
	Duel.PayLPCost(tp,1000)
end
-- 检查效果②的发动条件：本回合未适用过该效果且能进行通常召唤及追加召唤
function c12931061.extg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合玩家是否尚未获得过本卡的追加召唤次数标识
	if chk==0 then return Duel.GetFlagEffect(tp,12931061)==0
		-- 检查玩家是否可以通常召唤及使用通常召唤外的追加召唤次数
		and Duel.IsPlayerCanSummon(tp) and Duel.IsPlayerCanAdditionalSummon(tp) end
end
-- 效果②的处理：本回合赋予自己1次「超级运动员」/「方程式运动员」怪兽的追加召唤次数
function c12931061.exop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，自己在通常召唤外加上只有1次，可以把1只「超级运动员」怪兽或者「方程式运动员」怪兽召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(12931061,2))  --"使用「超级运动员高超体育场」的效果召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
	e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	e1:SetTarget(c12931061.estg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己注册赋予额外1次通常召唤机会的全局效果
	Duel.RegisterEffect(e1,tp)
	-- 为自己注册标识效果，防止本回合重复发动效果②
	Duel.RegisterFlagEffect(tp,12931061,RESET_PHASE+PHASE_END,0,1)
end
-- 限定额外召唤的对象必须是「超级运动员」（0xb2）或「方程式运动员」（0x107）怪兽
function c12931061.estg(e,c)
	return c:IsSetCard(0xb2,0x107)
end
