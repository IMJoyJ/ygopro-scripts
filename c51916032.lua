--人造人間－サイコ・ジャッカー
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡的卡名只要在场上·墓地存在当作「人造人-念力震慑者」使用。
-- ②：把这张卡解放才能发动。从卡组把「人造人-念力插孔者」以外的1只「人造人」怪兽加入手卡。那之后，对方的魔法与陷阱区域有盖放的卡的场合，那些全部确认。可以把最多有那之中的陷阱卡数量的「人造人」怪兽从手卡特殊召唤。
function c51916032.initial_effect(c)
	-- 使这张卡在怪兽区域·墓地存在时卡名当作「人造人-念力震慑者」（77585513）使用（对应效果①）
	aux.EnableChangeCode(c,77585513,LOCATION_MZONE+LOCATION_GRAVE)
	-- ②：把这张卡解放才能发动。从卡组把「人造人-念力插孔者」以外的1只「人造人」怪兽加入手卡。那之后，对方的魔法与陷阱区域有盖放的卡的场合，那些全部确认。可以把最多有那之中的陷阱卡数量的「人造人」怪兽从手卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(51916032,0))  --"加入手卡"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,51916032)
	e2:SetCost(c51916032.cost)
	e2:SetTarget(c51916032.target)
	e2:SetOperation(c51916032.operation)
	c:RegisterEffect(e2)
end
-- 效果②的发动代价函数：检查自身是否可解放，并在支付时将其解放
function c51916032.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 把发动效果的这张卡作为代价（REASON_COST）解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 检索过滤函数：卡名属于「人造人」（0xbc）、不是「人造人-念力插孔者」自身、为怪兽卡且可以加入手卡
function c51916032.filter(c)
	return c:IsSetCard(0xbc) and not c:IsCode(51916032) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 效果②的对象/操作信息函数：确认卡组中存在可检索的目标并设置加入手卡的操作信息
function c51916032.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己卡组中至少存在1张满足检索条件的「人造人」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c51916032.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 盖放魔陷过滤函数：位于对方魔陷区主格子（序号小于5）且为里侧表示的卡
function c51916032.cffilter(c)
	return c:IsFacedown() and c:GetSequence()<5
end
-- 手卡特召过滤函数：卡名属于「人造人」（0xbc）且可以被此效果特殊召唤
function c51916032.spfilter(c,e,tp)
	return c:IsSetCard(0xbc) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的处理函数：从卡组检索1只「人造人」怪兽加入手卡并洗切，若对方魔陷区有盖放卡则全部确认，随后可从手卡特殊召唤最多等于其中陷阱卡数量的「人造人」怪兽。【真实脚本缺陷 YGO383】多只同时特殊召唤未检查青眼精灵龙（59822133）限制，ct>=2 时仍可能允许选择2只以上尝试特召
function c51916032.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家提示选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足检索条件的「人造人」怪兽
	local g=Duel.SelectMatchingCard(tp,c51916032.filter,tp,LOCATION_DECK,0,1,1,nil)
	-- 若未选到卡或加入手卡失败（返回0）则中止后续处理
	if g:GetCount()==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
	-- 把加入手卡的卡展示给对方确认
	Duel.ConfirmCards(1-tp,g)
	-- 洗切自己的手卡
	Duel.ShuffleHand(tp)
	-- 获取对方魔法与陷阱区域内所有里侧盖放卡（不含场地与灵摆区）组成的卡片组
	local cg=Duel.GetMatchingGroup(c51916032.cffilter,tp,0,LOCATION_SZONE,nil)
	if cg:GetCount()>0 then
		-- 插入时点中断，使检索加手与后续确认盖卡及特召视为不同时处理
		Duel.BreakEffect()
		-- 向发动玩家展示并确认对方魔陷区里侧盖放的所有卡
		Duel.ConfirmCards(tp,cg)
		-- 获取自己怪兽区域的可用空格数，用于限制特殊召唤数量上限
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<=0 then return end
		local ct=cg:FilterCount(Card.IsType,nil,TYPE_TRAP)
		if ct>ft then ct=ft end
		-- 获取自己手卡中所有可被此效果特殊召唤的「人造人」怪兽
		local sg=Duel.GetMatchingGroup(c51916032.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
		-- 若可特召数量上限大于0、手卡有符合条件的怪兽且玩家选择发动后续特召，则进入选择特召流程
		if ct>0 and sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(51916032,1)) then  --"是否特殊召唤「人造人」怪兽？"
			-- 向发动玩家提示选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tg=sg:Select(tp,1,ct,nil)
			-- 【真实脚本缺陷 YGO383】将选中的「人造人」怪兽以表侧表示同时特殊召唤到自己场上。缺陷：前文仅用场地空格数 ft 限制了 ct，未检查青眼精灵龙（59822133）的 Duel.IsPlayerAffectedByEffect(tp,59822133)（官方 FAQ fid=18176/24150）。当对方盖放2张以上陷阱卡、自己有2个以上空位且手卡有2只以上「人造人」怪兽时，受青眼精灵龙影响期间仍可选择2只以上尝试同时特召，违背裁定；应在 Select 前加入 if Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=1 end
			Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
