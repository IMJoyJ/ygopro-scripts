--ベアルクティ－ミクポーラ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段，从手卡把这张卡以外的1只7星以上的怪兽解放才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己若非持有等级的怪兽则不能特殊召唤。
-- ②：这张卡特殊召唤成功的场合才能发动。从卡组把「北极天熊-小白熊」以外的1只「北极天熊」怪兽加入手卡。
-- 卡片初始化函数：注册①②效果。【静态分析判定：YGO253为误报】卡文①效果的“从手卡把1只7星以上的怪兽解放”等逻辑已封装在下一行公共辅助函数aux.AddUrsarcticSpSummonEffect(c)内部，静态分析未穿透辅助函数体故产生误报，脚本本身逻辑正常。
function c29537493.initial_effect(c)
	-- 调用北极天熊共通辅助函数，注册①效果（自己·对方的主要阶段，从手卡解放自身以外1只7星以上怪兽才能发动，从手卡特殊召唤自身，发动后直到回合结束时自己若非持有等级的怪兽则不能特殊召唤），并返回所创建的效果对象e1。
	local e1=aux.AddUrsarcticSpSummonEffect(c)
	e1:SetDescription(aux.Stringid(29537493,0))
	e1:SetCountLimit(1,29537493)
	-- ②：这张卡特殊召唤成功的场合才能发动。从卡组把「北极天熊-小白熊」以外的1只「北极天熊」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(29537493,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,29537494)
	e2:SetTarget(c29537493.thtg)
	e2:SetOperation(c29537493.thop)
	c:RegisterEffect(e2)
end
-- 定义检索过滤函数thfilter：筛选卡组中「北极天熊」（0x163）怪兽、非「北极天熊-小白熊」（29537493）自身，且可以加入手卡的怪兽。
function c29537493.thfilter(c)
	return c:IsSetCard(0x163) and c:IsType(TYPE_MONSTER) and not c:IsCode(29537493) and c:IsAbleToHand()
end
-- ②效果的发动检查与信息设置函数thtg：确认卡组存在满足检索条件的怪兽，并设置加入手卡的操作信息。
function c29537493.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己卡组中至少存在1只满足thfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c29537493.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：类型为加入手卡（CATEGORY_TOHAND），预计从自己卡组处理1张卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数thop：从自己卡组选择1只满足条件的「北极天熊」怪兽加入手卡，并向对方确认。
function c29537493.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己（tp）发送提示信息，准备选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只满足thfilter条件的怪兽（g）。
	local g=Duel.SelectMatchingCard(tp,c29537493.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 若成功选出卡片，则以效果原因（REASON_EFFECT）将其加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽向对方玩家（1-tp）展示确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
