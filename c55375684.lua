--召喚雲
-- 效果：
-- 自己场上没有怪兽存在的场合，可以从自己的手卡或者墓地把1只4星以下的名字带有「云魔物」的怪兽特殊召唤。这个效果1回合只有1次在自己的主要阶段才能使用。从墓地特殊召唤的场合这张卡破坏。
function c55375684.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 自己场上没有怪兽存在的场合，可以从自己的手卡或者墓地把1只4星以下的名字带有「云魔物」的怪兽特殊召唤。这个效果1回合只有1次在自己的主要阶段才能使用。从墓地特殊召唤的场合这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55375684,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c55375684.condition)
	e2:SetTarget(c55375684.target)
	e2:SetOperation(c55375684.operation)
	c:RegisterEffect(e2)
end
-- 效果②的发动条件函数：判断自己怪兽区是否没有怪兽存在。
function c55375684.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上主要及额外怪兽区域的怪兽数量是否为0。
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
-- 过滤函数：筛选4星以下、卡名带有「云魔物」且可以被该效果特殊召唤的怪兽。
function c55375684.filter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsSetCard(0x18) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标与发动检查函数：检查自己怪兽区有空位且手卡或墓地存在满足条件的「云魔物」怪兽，并登记特殊召唤操作信息。
function c55375684.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上怪兽区是否有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡和墓地中是否存在至少1只满足filter条件的「云魔物」怪兽。
		and Duel.IsExistingMatchingCard(c55375684.filter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息（不取对象，从自己手卡或墓地特殊召唤1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 效果②的处理函数：再次确认自己怪兽区有空位且无怪兽存在后，选择1只满足条件的怪兽特殊召唤；若来自墓地则破坏这张卡。
function c55375684.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 若效果处理时自己怪兽区没有可用空位，则中断处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 若效果处理时自己场上已存在怪兽，则不进行特殊召唤并中断处理。
	if Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>0 then return end
	-- 提示自己玩家选择要特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡和墓地中（经王家长眠之谷过滤）选择1只满足条件的「云魔物」怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c55375684.filter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		local grav=g:GetFirst():IsLocation(LOCATION_GRAVE)
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		-- 如果刚才特殊召唤的怪兽来自墓地，则以效果原因破坏这张卡。注：[YGO402]e2:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON而未包含CATEGORY_DESTROY；虽发动时不确定是否从墓地特召属于条件分支，但未标注CATEGORY_DESTROY可能导致仅依赖e:GetCategory()检测破坏效果的判定或AI漏判。
		if grav then Duel.Destroy(e:GetHandler(),REASON_EFFECT) end
	end
end
