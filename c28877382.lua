--終刻竜機Ⅴ－アマルテ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合或者被效果破坏的场合才能发动。从卡组把「终刻龙机5-阿玛尔忒」以外的1只「终刻」怪兽加入手卡。
-- ②：自己·对方回合，这张卡有装备卡装备的场合才能发动。把持有和这张卡的等级相同数值的阶级的1只机械族·风属性超量怪兽当作超量召唤从额外卡组特殊召唤，把这张卡以及这张卡的装备卡全部作为那超量素材。
local s,id,o=GetID()
-- 初始化卡片效果：注册①效果（召唤/特殊召唤/被效果破坏时的检索效果，e1/e2/e3 共享 1 回合 1 次限制 id）与②效果（自己·对方回合有装备卡时当作超量召唤从额外卡组特召机械族·风属性超量怪兽的二速效果，e4 限制 id+o）。
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合或者被效果破坏的场合才能发动。从卡组把「终刻龙机5-阿玛尔忒」以外的1只「终刻」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"加入手卡"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(s.thcon)
	c:RegisterEffect(e3)
	-- ②：自己·对方回合，这张卡有装备卡装备的场合才能发动。把持有和这张卡的等级相同数值的阶级的1只机械族·风属性超量怪兽当作超量召唤从额外卡组特殊召唤，把这张卡以及这张卡的装备卡全部作为那超量素材。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"超量召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.xyzcon)
	e4:SetTarget(s.xyztg)
	e4:SetOperation(s.xyzop)
	c:RegisterEffect(e4)
end
-- ①效果（e3 被破坏分支）的发动条件：检查这张卡是否是因效果而被破坏（REASON_EFFECT）。
function s.thcon(e,tp,eg,ep,ev,re,r,rp,chk)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 定义检索过滤条件：卡名不是「终刻龙机5-阿玛尔忒」、字段为「终刻」（0x1d2）、属于怪兽卡且可以加入手卡。
function s.thfilter(c)
	return not c:IsCode(id) and c:IsSetCard(0x1d2) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的目标函数：检查卡组是否存在可检索的「终刻」怪兽，设置操作信息并向对方提示所选效果描述。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件校验（chk==0）：确认自己卡组中至少存在1只满足 thfilter 的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：宣告本效果将从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 向对方提示发动了哪个效果描述（「加入手卡」）。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ①效果的处理函数：从卡组选择1只满足条件的「终刻」怪兽加入手卡并给对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送提示信息：提示「请选择要加入手牌的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己卡组选择1只满足 thfilter 的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的怪兽因效果加入发动玩家的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽向对方玩家确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果的发动条件：获取这张卡当前的所有装备卡，确认至少有1张且所有装备卡都可以作为超量素材（IsCanOverlay）。
function s.xyzcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetHandler():GetEquipGroup()
	-- 检查装备卡组 g 非空，且不存在任何不能作为超量素材（aux.NOT(Card.IsCanOverlay)）的装备卡。
	return g:GetCount()>0 and not g:IsExists(aux.NOT(Card.IsCanOverlay),1,nil)
end
-- 定义额外卡组特召过滤条件：机械族、风属性、阶级等于本卡等级 lv、超量怪兽，能当作超量召唤特殊召唤，且有可用的额外卡组特召格子。
function s.spfilter(c,e,tp,lv)
	return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRank(lv) and c:IsAllTypes(TYPE_XYZ+TYPE_MONSTER)
		-- 检查目标超量怪兽是否能被本效果当作超量召唤特殊召唤，以及玩家在额外卡组特召时是否有可用位置。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果的目标函数：校验自身可作为超量素材、满足 MustMaterialCheck，且额外卡组存在符合条件的机械族·风属性超量怪兽。
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanOverlay()
		-- 检查玩家是否受到「必须作为超量素材」（EFFECT_MUST_BE_XMATERIAL）之类的限制效果影响。
		and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_XMATERIAL)
		-- 确认自己额外卡组存在至少1只阶级等于本卡当前等级且满足 spfilter 的超量怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetLevel()) end
	-- 设置操作信息：宣告本效果将从自己额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 向对方提示发动了哪个效果描述（「超量召唤」）。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ②效果的处理函数：校验自身关联与 MustMaterialCheck，从额外卡组选择符合条件的超量怪兽当作超量召唤特召，完成召唤手续后将自身与所有装备卡作为其超量素材叠放。
function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() or c:IsFacedown() then return end
	-- 效果处理前再次检查 MustMaterialCheck，防止连锁中出现新的素材限制导致非法处理。
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	-- 向发动玩家发送提示信息：提示「请选择要特殊召唤的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从自己额外卡组选择1只满足 spfilter 的超量怪兽。
	local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c:GetLevel())
	local sc=sg:GetFirst()
	-- 【真实脚本缺陷 / YGO395】使用 SUMMON_TYPE_XYZ 将额外卡组怪兽 sc 当作正规超量召唤特殊召唤，但在调用 Duel.SpecialSummon 之前未调用 sc:SetMaterial(nil)（或先取素材组调用 sc:SetMaterial(g)）。若 sc 本局曾被正规召唤过并被弹回额外卡组，其 GetMaterial() 仍会残留上一次召唤时的旧素材引用（参见 YGOPro #1863）。正确写法应在 Duel.SpecialSummon 前补上 sc:SetMaterial(nil)（或 sc:SetMaterial(g) 后再特召并 Overlay）。
	if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)~=0 then
		sc:CompleteProcedure()
		local g=c:GetEquipGroup()
		g:AddCard(c)
		-- 将这张卡以及这张卡的所有装备卡组 g 叠放为超量怪兽 sc 的超量素材。
		Duel.Overlay(sc,g)
	end
end
