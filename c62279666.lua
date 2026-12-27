--星遺物が導く果て
-- 效果：
-- ①：「星遗物引导的终点」在自己场上只能有1张表侧表示存在。
-- ②：1回合1次，自己场上的表侧表示的连接怪兽因对方的效果从场上离开的场合或者被战斗破坏的场合才能发动。从手卡·卡组把1只「星遗物」怪兽守备表示特殊召唤。
function c62279666.initial_effect(c)
	c:SetUniqueOnField(1,0,62279666)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己场上的表侧表示的连接怪兽因对方的效果从场上离开的场合或者被战斗破坏的场合才能发动。从手卡·卡组把1只「星遗物」怪兽守备表示特殊召唤。（【真实脚本缺陷 / YGO316】效果 e2 漏设 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(62279666,0))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c62279666.spcon)
	e2:SetTarget(c62279666.sptg)
	e2:SetOperation(c62279666.spop)
	c:RegisterEffect(e2)
end
-- 定义离场筛选函数 c62279666.cfilter：检查卡片离场前是否为自己控制、表侧表示的连接怪兽，且离场原因为战斗破坏或对方的效果。
function c62279666.cfilter(c,tp,rp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp) and bit.band(c:GetPreviousTypeOnField(),TYPE_LINK)~=0
		and (c:IsReason(REASON_BATTLE) or (rp==1-tp and c:IsReason(REASON_EFFECT)))
end
-- 定义效果②的发动条件 c62279666.spcon：检查本次离场卡组 eg 中是否存在至少1张满足 cfilter 的卡片。
function c62279666.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c62279666.cfilter,1,nil,tp,rp)
end
-- 定义特殊召唤筛选函数 c62279666.spfilter：检查卡片是否为「星遗物」字段（0xfe）且能否以表侧守备表示被当前效果特殊召唤。
function c62279666.spfilter(c,e,tp)
	return c:IsSetCard(0xfe) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 定义效果②的发动检查函数 c62279666.sptg：确认自己怪兽区有空位且手卡或卡组存在可守备表示特殊召唤的「星遗物」怪兽。
function c62279666.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前确认自己主要怪兽区域至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己手卡和卡组中存在至少1只满足 spfilter 条件的「星遗物」怪兽。
		and Duel.IsExistingMatchingCard(c62279666.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息声明将从手卡·卡组特殊召唤1只怪兽。【真实脚本缺陷 / YGO316】效果 e2 在 initial_effect 中完全漏掉了 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)，虽然此处写了 SetOperationInfo，但依赖 Effect.IsHasCategory(CATEGORY_SPECIAL_SUMMON) 的效果检测或 AI 将无法识别 e2 为特殊召唤效果；应在 e2 注册前补上 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)
end
-- 定义效果②的处理函数 c62279666.spop：若自己怪兽区仍有空位，从手卡或卡组选1只「星遗物」怪兽以表侧守备表示特殊召唤。
function c62279666.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次检查自己怪兽区是否仍有空位，若无则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡和卡组中选择1只满足 spfilter 的「星遗物」怪兽。
	local g=Duel.SelectMatchingCard(tp,c62279666.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「星遗物」怪兽以表侧守备表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
