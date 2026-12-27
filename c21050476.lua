--ARG☆S－熱闘のパルテ
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：自己·对方回合，把手卡的这张卡给对方观看才能发动。自己场上1张表侧表示的「阿尔戈☆群星」永续陷阱卡回到手卡，这张卡特殊召唤。
-- ②：这张卡的攻击力·守备力上升自己场上的其他的「阿尔戈☆群星」怪兽种类×700。
-- ③：把场上的这张卡除外才能发动。从手卡把1张永续陷阱卡盖放。这个效果盖放的卡在盖放的回合也能发动。
local s,id,o=GetID()
-- 注册卡片「阿尔戈☆群星-热斗之帕耳忒」的4个效果实例：①手卡展示二速回手永续陷阱并特召自身，②按自己场上其他「阿尔戈☆群星」怪兽种类上升攻击力·守备力（e2/e3），③除外自身从手卡盖放可当回合发动的永续陷阱。
function s.initial_effect(c)
	-- ①：自己·对方回合，把手卡的这张卡给对方观看才能发动。自己场上1张表侧表示的「阿尔戈☆群星」永续陷阱卡回到手卡，这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的攻击力·守备力上升自己场上的其他的「阿尔戈☆群星」怪兽种类×700。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	-- ③：把场上的这张卡除外才能发动。从手卡把1张永续陷阱卡盖放。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"盖放"
	e4:SetCategory(CATEGORY_SSET)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o)
	-- 设置e4的发动代价为aux.bfgcost：将场上的这张卡除外。
	e4:SetCost(aux.bfgcost)
	e4:SetTarget(s.settg)
	e4:SetOperation(s.setop)
	c:RegisterEffect(e4)
end
-- 效果e1的发动代价：检查手卡的这张卡尚未处于公开状态（作为给对方观看发动的检查）。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 过滤函数：筛选自己场上表侧表示、可回手的「阿尔戈☆群星」(0x1c1)永续陷阱卡，并按chk参数决定是否要求回手后腾出怪兽区空位。
function s.spfilter(c,tp,chk)
	return c:IsSetCard(0x1c1) and c:IsAllTypes(TYPE_CONTINUOUS|TYPE_TRAP) and c:IsFaceup() and c:IsAbleToHand()
		-- 当chk为true时，额外检查将该卡移出场地后自己怪兽区至少有1个空位（用于兼顾永续陷阱作为怪兽存在时的格子腾空判定）。
		and (Duel.GetMZoneCount(tp,c)>0 or not chk)
end
-- 效果e1的target函数：检查场上是否存在满足spfilter的卡以及自身能否被特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己场上是否存在至少1张满足spfilter且回手后能保证怪兽区空位的表侧「阿尔戈☆群星」永续陷阱。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_ONFIELD,0,1,nil,tp,true)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记本次连锁的回手操作信息（1张卡）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,0)
	-- 登记本次连锁从自己手卡特殊召唤自身的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
end
-- 效果e1的处理函数：优先选择回手后能保证怪兽区空位的「阿尔戈☆群星」永续陷阱回到手卡，若成功回手且自身仍与连锁相关并可特召则特殊召唤自身。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向发动玩家tp发送提示（"请选择要加入手牌的卡"）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	local rg=nil
	-- 检查场上是否仍存在回手后能保证怪兽区空位的「阿尔戈☆群星」永续陷阱。
	if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_ONFIELD,0,1,nil,tp,true) then
		-- 若有满足空位要求的卡，则从中选择1张准备回手。
		rg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp,true)
	else
		-- 若不存在满足空位要求的卡（例如效果处理时怪兽区被锁），则放宽条件选择1张「阿尔戈☆群星」永续陷阱仅执行回手。
		rg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp,false)
	end
	if rg and rg:GetCount()>0 then
		-- 为选中的卡rg播放对象选择高亮提示动画。
		Duel.HintSelection(rg)
		-- 【真实脚本缺陷·YGO402】将选中的卡rg以效果原因送回手卡并确认其实际进入手卡。问题：e1在initial_effect中仅设置了SetCategory(CATEGORY_SPECIAL_SUMMON)，漏写了CATEGORY_TOHAND（尽管sptg中已登记SetOperationInfo(0,CATEGORY_TOHAND,...)）。影响：依赖Effect:IsHasCategory(CATEGORY_TOHAND)检测的卡片或系统逻辑无法正确识别e1包含回手效果。修复：将e1的SetCategory改为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND。
		if Duel.SendtoHand(rg,nil,REASON_EFFECT)~=0 and rg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)>0
			and c:IsRelateToChain() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
			-- 将手卡的这张卡以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 计算e2/e3的攻守增益：统计自己怪兽区除自身外所有表侧表示「阿尔戈☆群星」怪兽的不同卡名数量并乘以700。
function s.atkval(e,c)
	-- 获取控制者怪兽区中除这张卡自身外的所有满足bfilter的表侧「阿尔戈☆群星」怪兽组。
	local g=Duel.GetMatchingGroup(s.bfilter,c:GetControler(),LOCATION_MZONE,0,c)
	return g:GetClassCount(Card.GetCode)*700
end
-- 过滤函数：筛选表侧表示且属于「阿尔戈☆群星」(0x1c1)字段的卡。
function s.bfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1c1)
end
-- 过滤函数：筛选可盖放的永续陷阱卡。
function s.setfilter(c)
	return c:IsAllTypes(TYPE_TRAP+TYPE_CONTINUOUS) and c:IsSSetable()
end
-- 效果e4的target函数：检查自己手卡中是否存在至少1张可盖放的永续陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张满足setfilter的可盖放永续陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_HAND,0,1,nil) end
end
-- 效果e4的处理函数：从自己手卡选择1张永续陷阱卡盖放，并为其赋予在盖放的回合也能发动的效果。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家tp发送提示（"请选择要盖放的卡"）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让tp从自己手卡选择1张满足setfilter的永续陷阱卡。
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_HAND,0,1,1,nil)
	local tc=g:GetFirst()
	-- 若选中了卡tc，则将其盖放到tp场上并检查盖放成功。
	if tc and Duel.SSet(tp,tc)~=0 then
		-- 这个效果盖放的卡在盖放的回合也能发动。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,3))  --"适用「阿尔戈☆群星-热斗之帕耳忒」的效果来发动"
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
