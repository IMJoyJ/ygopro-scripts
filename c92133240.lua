--ダイノルフィア・テリジア
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合才能发动。从卡组选1张「恐啡肽狂龙」陷阱卡在自己的魔法与陷阱区域盖放。自己基本分是2000以下的场合，再让这张卡的攻击力上升500。
-- ②：这张卡被战斗·效果破坏的场合，从自己墓地把1张陷阱卡除外才能发动。从自己墓地选「恐啡肽狂龙·镰刀龙」以外的1只4星以下的「恐啡肽狂龙」怪兽特殊召唤。
function c92133240.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡召唤·特殊召唤成功的场合才能发动。从卡组选1张「恐啡肽狂龙」陷阱卡在自己的魔法与陷阱区域盖放。自己基本分是2000以下的场合，再让这张卡的攻击力上升500。（注：第8行误将CATEGORY_SSET传入SetType，导致e1及克隆的e2均丢失Category，详见id 2）
	local e1=Effect.CreateEffect(c)
	-- 【真实缺陷/YGO101（错域常量+高位截断）】CATEGORY_SSET（0x200000000，超出32位范围）属于Category而非EffectType；依据ocgcore/effect.h:270与libeffect.cpp:203，effect_set_type执行(uint32_t)强转会将高位截断为0，故e1（以及Clone出的e2）的实际type仍为EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O，但CATEGORY_SSET标志完全丢失且未调用SetCategory。依赖GetCategory()识别盖放魔陷效果的卡片或引擎检查将无法识别该效果。应从SetType移除+CATEGORY_SSET，并另补e1:SetCategory(CATEGORY_SSET)（可按需一并包含CATEGORY_ATKCHANGE）。
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O+CATEGORY_SSET)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,92133240)
	e1:SetTarget(c92133240.sstg)
	e1:SetOperation(c92133240.ssop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡被战斗·效果破坏的场合，从自己墓地把1张陷阱卡除外才能发动。从自己墓地选「恐啡肽狂龙·镰刀龙」以外的1只4星以下的「恐啡肽狂龙」怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,92133241)
	e3:SetCondition(c92133240.spcon)
	e3:SetCost(c92133240.spcost)
	e3:SetTarget(c92133240.sptg)
	e3:SetOperation(c92133240.spop)
	c:RegisterEffect(e3)
end
-- 过滤条件：筛选卡组中卡名含有「恐啡肽狂龙」（0x173）、类型为陷阱卡且可以盖放的卡。
function c92133240.ssfilter(c)
	return c:IsSetCard(0x173) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- ①效果发动合法性检查：确认自己魔陷区有空位且卡组存在可盖放的「恐啡肽狂龙」陷阱卡。
function c92133240.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己卡组是否存在至少1张满足条件的可盖放「恐啡肽狂龙」陷阱卡。
		and Duel.IsExistingMatchingCard(c92133240.ssfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- ①效果处理：从卡组选1张「恐啡肽狂龙」陷阱卡盖放至自己魔陷区；盖放成功且自己LP在2000以下时，再使自身攻击力上升500（两者非同时处理，符合官方裁定）。
function c92133240.ssop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己魔法与陷阱区域是否仍有空位，若无则结束处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local c=e:GetHandler()
	-- 向发动方提示选择要盖放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让发动方从自己卡组中选择1张可盖放的「恐啡肽狂龙」陷阱卡。
	local g=Duel.SelectMatchingCard(tp,c92133240.ssfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	-- 执行盖放并检查是否盖放成功、发动方基本分是否2000以下，以及自身是否仍与效果关联并呈表侧表示。
	if tc and Duel.SSet(tp,tc)~=0 and Duel.GetLP(tp)<=2000 and c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 中断效果处理时点，使后续攻击力上升与前面的盖放视为不同时处理（与官方FAQ裁定一致）。
		Duel.BreakEffect()
		-- 自己基本分是2000以下的场合，再让这张卡的攻击力上升500。（已正确包含RESET_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- 定义②效果的发动条件：这张卡是被效果破坏或战斗破坏。
function c92133240.spcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0
end
-- 过滤条件：筛选墓地中类型为陷阱卡且可作为代价除外的卡。
function c92133240.costfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsAbleToRemoveAsCost()
end
-- ②效果的发动代价：检查并从自己墓地选择1张陷阱卡表侧表示除外。
function c92133240.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1张可作为代价除外的陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c92133240.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动方提示选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动方从自己墓地选择1张可作为代价除外的陷阱卡。
	local g=Duel.SelectMatchingCard(tp,c92133240.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的陷阱卡以代价原因表侧表示除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 过滤条件：筛选卡名含有「恐啡肽狂龙」（0x173）、非「恐啡肽狂龙·镰刀龙」自身、等级4以下且可被该效果特殊召唤的怪兽。
function c92133240.spfilter(c,e,tp)
	return c:IsSetCard(0x173) and not c:IsCode(92133240) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动合法性检查与操作信息声明：确认自己怪兽区有空位且墓地存在符合条件的怪兽。
function c92133240.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1张满足条件的4星以下「恐啡肽狂龙」怪兽。
		and Duel.IsExistingMatchingCard(c92133240.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 声明本效果会从自己墓地特殊召唤1只怪兽（不取对象）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果处理：确认怪兽区有空位后，从自己墓地选1只满足条件的「恐啡肽狂龙」怪兽表侧表示特殊召唤。
function c92133240.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区域是否仍有空位，若无则结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动方提示选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动方从自己墓地选择1只满足条件的4星以下「恐啡肽狂龙」怪兽。
	local g=Duel.SelectMatchingCard(tp,c92133240.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
