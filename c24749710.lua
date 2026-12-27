--二つの心
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次，①②的效果在同一连锁上不能发动。
-- ①：自己·对方回合可以发动。从卡组把有「光与暗的仪式」的卡名记述的1只怪兽加入手卡。那之后，选自己1张手卡丢弃。
-- ②：对方把卡的效果发动时，让自己场上1只7星以上的怪兽回到手卡才能发动。把和回去的怪兽卡名不同的有「光与暗的仪式」的卡名记述的1只怪兽从手卡无视召唤条件特殊召唤。
local s,id,o=GetID()
-- 注册卡片初始效果：声明卡名记述「光与暗的仪式」(33599853)，并注册永续陷阱的发动效果(e1)、检索并丢弃手卡的①效果(e2)以及回手特召的②效果(e3)。
function s.initial_effect(c)
	-- 记录本卡效果文本中记述了「光与暗的仪式」(33599853)的卡名，供aux.IsCodeListed等判定使用。
	aux.AddCodeList(c,33599853)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次，①②的效果在同一连锁上不能发动。①：自己·对方回合可以发动。从卡组把有「光与暗的仪式」的卡名记述的1只怪兽加入手卡。那之后，选自己1张手卡丢弃。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"检索效果"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_HANDES_SELF)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(TIMING_DRAW_PHASE,TIMING_DRAW_PHASE+TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ①②的效果在同一连锁上不能发动。②：对方把卡的效果发动时，让自己场上1只7星以上的怪兽回到手卡才能发动。把和回去的怪兽卡名不同的有「光与暗的仪式」的卡名记述的1只怪兽从手卡无视召唤条件特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 定义①效果的检索过滤函数thfilter：筛选记述有「光与暗的仪式」、属于怪兽且可加入手卡的卡。
function s.thfilter(c)
	-- 判定候选卡效果文本记述了「光与暗的仪式」(33599853)、属于怪兽卡且可以被加入手卡。
	return aux.IsCodeListed(c,33599853) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的target函数：检查卡组是否存在可检索怪兽且本连锁未发动过②效果，随后登记①效果连锁标记并设置操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时，确认自己卡组中存在至少1只满足thfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		-- 确认自己在本连锁上未获得id+o标记（即②效果未在同一连锁上发动过）。
		and Duel.GetFlagEffect(tp,id+o)==0 end
	-- 为自己注册id标记（RESET_CHAIN，连锁结束重置），用于阻止同一连锁上再发动②效果。
	Duel.RegisterFlagEffect(tp,id,RESET_CHAIN,0,1)
	-- 设置本次连锁包含从自己卡组将1张卡加入手卡的操作信息（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 设置本次连锁包含丢弃自己1张手卡的操作信息（CATEGORY_HANDES_SELF）。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- ①效果的operation函数：从卡组选1只符合条件的怪兽加入手卡并向对方展示，若成功加入手卡则继续选自己1张手卡丢弃。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要加入手卡的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只满足thfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 以效果原因将所选怪兽加入其持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽向对方玩家展示确认。
		Duel.ConfirmCards(1-tp,g)
		if g:IsExists(Card.IsLocation,1,nil,LOCATION_HAND) then
			-- 向自己发送选择要丢弃的手卡的提示信息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
			-- 让玩家从自己手卡选择1张可因效果丢弃的卡。
			local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil,REASON_EFFECT)
			-- 插入BreakEffect，使「加入手卡」与「那之后丢弃手卡」视为不同时处理。
			Duel.BreakEffect()
			-- 手动洗切自己的手卡。
			Duel.ShuffleHand(tp)
			-- 以效果丢弃原因（REASON_EFFECT+REASON_DISCARD）将所选1张手卡送去墓地。
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
		end
	end
end
-- ②效果的发动条件spcon：确认触发当前连锁（EVENT_CHAINING）的玩家ep是对方（1-tp）。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp
end
-- 定义②效果的cost过滤函数cfilter：筛选表侧、7星以上、可作为cost回手、回手后留有可用怪兽格且手卡存在可特召的异名记述怪兽的卡（注：此处传给spfilter的c:GetCode()仅取主卡名，若场上怪兽具有双卡名也会漏传第二卡名）。
function s.cfilter(c,e,tp)
	-- 判定候选怪兽为表侧表示、等级7星以上、可作为cost返回手卡，且该怪兽离场后自己怪兽区至少有1个空位。
	return c:IsFaceup() and c:IsLevelAbove(7) and c:IsAbleToHandAsCost() and Duel.GetMZoneCount(tp,c)>0
		-- 检查手卡是否存在符合spfilter条件且与候选怪兽卡名不同的怪兽（注：c:GetCode()只传入主卡名，双卡名怪兽存在漏判隐患）。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp,c:GetCode())
end
-- ②效果的cost函数：选自己场上1只符合cfilter条件的怪兽，展示选择提示并记录其主卡名到TargetParam后返回手卡（注：SetTargetParam仅存单个整数主卡名，双卡名怪兽时第二卡名会丢失）。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时，确认自己怪兽区存在至少1只满足cfilter条件的怪兽可供返回手卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向自己发送选择要返回手卡的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从自己怪兽区选择1只满足cfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 手动播放所选怪兽被选中的高亮提示动画。
	Duel.HintSelection(g)
	-- 将所选怪兽的卡名通过SetTargetParam写入当前连锁的参数供处理时读取（注：c:GetCode()在多卡名时仅保留主卡名）。
	Duel.SetTargetParam(g:GetFirst():GetCode())
	-- 以cost原因（REASON_COST）将所选怪兽返回其持有者手卡。
	Duel.SendtoHand(g,nil,REASON_COST)
end
-- 定义②效果的手卡特召过滤函数spfilter：筛选记述「光与暗的仪式」、为怪兽、与回手怪兽卡名不同且可无视召唤条件特召的卡（注：第79行使用GetCode()~=存在多卡名漏判缺陷）。
function s.spfilter(c,e,tp,code)
	-- 判定候选卡效果文本记述了「光与暗的仪式」(33599853)且属于怪兽卡。
	return aux.IsCodeListed(c,33599853) and c:IsType(TYPE_MONSTER)
		-- 【真实缺陷 / YGO103】此处使用 c:GetCode()~=code 判定异名存在多卡名漏判：据 ocgcore/libcard.cpp 与 card.cpp，GetCode() 返回(主卡名, 第二卡名)两个值，直接参与 ~= 比较时 Lua 会丢弃第二卡名，导致手卡怪兽若因 EFFECT_ADD_CODE 等拥有追加卡名且与回手怪兽同名，仍会误判为异名并被非法特殊召唤；应改用 not c:IsCode(code)（同时核对主卡名与第二卡名），且若需完整支持场上双卡名怪兽回手，上游第67/74行传参也不能仅存单个 c:GetCode()。
		and (not code or c:GetCode()~=code)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ②效果的target函数：确认cost已检查（e:IsCostChecked()）且本连锁未发动过①效果，然后登记②效果连锁标记并设置特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 确认自己在本连锁上未获得id标记（即①效果未在同一连锁上发动过）。
		and Duel.GetFlagEffect(tp,id)==0 end
	-- 为自己注册id+o标记（RESET_CHAIN，连锁结束重置），用于阻止同一连锁上再发动①效果。
	Duel.RegisterFlagEffect(tp,id+o,RESET_CHAIN,0,1)
	-- 设置本次连锁包含从自己手卡特殊召唤1只怪兽的操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的operation函数：若自己怪兽区仍有空位，则读取cost记录的卡名，从手卡选1只满足spfilter条件的怪兽无视召唤条件表侧特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否至少还有1个空位，无空位则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从当前连锁信息读取cost阶段通过SetTargetParam保存的回手怪兽卡名。
	local code=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	-- 让玩家从自己手卡选择1只满足spfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp,code)
	if g:GetCount()>0 then
		-- 以效果将所选怪兽无视召唤条件（但仍遵守苏生限制）表侧特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end
