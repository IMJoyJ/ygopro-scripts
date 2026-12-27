--ドラグニティナイト－ロムルス
-- 效果：
-- 衍生物以外的龙族·鸟兽族怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡连接召唤的场合才能发动。从卡组把1张「龙骑兵团」魔法·陷阱卡或「龙之溪谷」加入手卡。
-- ②：龙族怪兽从额外卡组往这张卡所连接区特殊召唤的场合才能发动。从手卡把1只龙族·鸟兽族怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽在这个回合效果无效化，不能作为连接素材。
function c11969228.initial_effect(c)
	-- 记录这张卡的文本上记载了「龙之溪谷」（62265044）的卡名
	aux.AddCodeList(c,62265044)
	-- 添加连接召唤手续：需要2只满足mfilter条件的怪兽作为连接素材
	aux.AddLinkProcedure(c,c11969228.mfilter,2,2)
	c:EnableReviveLimit()
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡连接召唤的场合才能发动。从卡组把1张「龙骑兵团」魔法·陷阱卡或「龙之溪谷」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(11969228,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,11969228)
	e1:SetCondition(c11969228.thcon)
	e1:SetTarget(c11969228.thtg)
	e1:SetOperation(c11969228.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：龙族怪兽从额外卡组往这张卡所连接区特殊召唤的场合才能发动。从手卡把1只龙族·鸟兽族怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽在这个回合效果无效化，不能作为连接素材。（注：spcon仅用GetLinkedGroup检测，存在召唤后立刻离场漏触发隐患，见第60行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(11969228,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,11969229)
	e2:SetCondition(c11969228.spcon)
	e2:SetTarget(c11969228.sptg)
	e2:SetOperation(c11969228.spop)
	c:RegisterEffect(e2)
end
-- 连接素材过滤函数：衍生物以外的龙族或鸟兽族怪兽
function c11969228.mfilter(c)
	return not c:IsLinkType(TYPE_TOKEN) and c:IsLinkRace(RACE_DRAGON+RACE_WINDBEAST)
end
-- ①效果的发动条件函数：确认这张卡是以连接召唤方式特殊召唤的
function c11969228.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- ①效果的检索过滤函数：「龙骑兵团」（0x29）魔法·陷阱卡或「龙之溪谷」（62265044），且可以加入手卡
function c11969228.thfilter(c)
	return ((c:IsSetCard(0x29) and c:IsType(TYPE_SPELL+TYPE_TRAP)) or c:IsCode(62265044)) and c:IsAbleToHand()
end
-- ①效果的target函数：确认卡组存在可检索的卡并登记加入手卡操作信息
function c11969228.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己卡组是否存在至少1张满足条件的「龙骑兵团」魔陷或「龙之溪谷」
	if chk==0 then return Duel.IsExistingMatchingCard(c11969228.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁的操作信息：从自己卡组把1张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的operation函数：从卡组选择1张符合条件的卡加入手卡并向对方展示确认
function c11969228.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送「请选择要加入手牌的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张符合条件的卡
	local g=Duel.SelectMatchingCard(tp,c11969228.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果触发事件过滤函数：龙族、从额外卡组特殊召唤且包含在连接区卡片组lg内
function c11969228.cfilter(c,lg)
	return c:IsRace(RACE_DRAGON) and c:IsSummonLocation(LOCATION_EXTRA) and lg:IsContains(c)
end
-- ②效果的发动条件函数：检查事件组eg中是否存在满足条件的连接端特殊召唤怪兽（注：仅用GetLinkedGroup检测，怪兽若立刻离场会漏触发，见第60行）
function c11969228.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 YGO396】GetLinkedGroup()仅返回当前仍在场上的连接端怪兽，未配合GetLinkedZone与GetPreviousSequence处理已离场的怪兽；当龙族怪兽从额外卡组特殊召唤到本卡所连接区后在连锁处理中立刻自爆或离场时，lg:IsContains(c)返回false，会导致②效果漏触发
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c11969228.cfilter,1,nil,lg)
end
-- ②效果特殊召唤怪兽过滤函数：龙族或鸟兽族且可以表侧守备表示特殊召唤
function c11969228.spfilter(c,e,tp)
	return c:IsRace(RACE_DRAGON+RACE_WINDBEAST) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果的target函数：确认自己主要怪兽区有空位且手卡存在可特殊召唤的龙族·鸟兽族怪兽
function c11969228.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己手卡是否存在至少1只可守备表示特殊召唤的龙族·鸟兽族怪兽
		and Duel.IsExistingMatchingCard(c11969228.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记当前连锁的操作信息：从自己手卡特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的operation函数：从手卡表侧守备表示特殊召唤1只龙族·鸟兽族怪兽，并赋予其本回合效果无效且不能作为连接素材的限制
function c11969228.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认自己主要怪兽区仍有空位，否则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送「请选择要特殊召唤的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡选择1只符合条件的龙族·鸟兽族怪兽
	local g=Duel.SelectMatchingCard(tp,c11969228.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 以分解特殊召唤方式将该怪兽表侧守备表示特殊召唤到自己场上
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 这个效果特殊召唤的怪兽在这个回合效果无效化（注册EFFECT_DISABLE至回合结束）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽在这个回合效果无效化（注册EFFECT_DISABLE_EFFECT至回合结束）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 不能作为连接素材。（注册EFFECT_CANNOT_BE_LINK_MATERIAL至回合结束）
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
		e3:SetValue(1)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
	end
	-- 完成分解特殊召唤流程并统一处理召唤成功时点
	Duel.SpecialSummonComplete()
end
