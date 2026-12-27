--見えざる神ゼノ
-- 效果：
-- 「不可见之手」怪兽×3
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段才能发动。把对方的额外卡组的里侧的卡随机2张确认。可以从那之中选1张在自己场上特殊召唤。
-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
-- ③：融合召唤的这张卡被对方的效果破坏的场合才能发动。选对方场上的怪兽任意数量，得到那些控制权。
local s,id,o=GetID()
-- 初始化「不可见之神 宙斯异手」的融合召唤手续、苏生限制以及①②③三个效果的注册。
function s.initial_effect(c)
	-- 设置融合素材条件：需要3只满足 s.ffilter（融合字段「不可见之手」0x1d3）的怪兽，允许使用替代融合素材（insf=true）。
	aux.AddFusionProcFunRep(c,s.ffilter,3,true)
	c:EnableReviveLimit()
	-- 「不可见之手」怪兽×3；这个卡名的①的效果1回合只能使用1次。①：自己·对方的主要阶段才能发动。把对方的额外卡组的里侧的卡随机2张确认。可以从那之中选1张在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：融合召唤的这张卡被对方的效果破坏的场合才能发动。选对方场上的怪兽任意数量，得到那些控制权。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"获得控制权"
	e3:SetCategory(CATEGORY_CONTROL)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.ctcon)
	e3:SetTarget(s.cttg)
	e3:SetOperation(s.ctop)
	c:RegisterEffect(e3)
end
-- 定义融合素材过滤函数 ffilter：判断卡片是否属于「不可见之手」（0x1d3）融合字段。
function s.ffilter(c)
	return c:IsFusionSetCard(0x1d3)
end
-- 定义①效果的发动条件函数 spcon：仅限自己或对方的主要阶段发动。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于主要阶段1或主要阶段2（Duel.IsMainPhase()）。
	return Duel.IsMainPhase()
end
-- 定义①效果的 target 函数：发动时确认对方额外卡组至少存在2张里侧表示的卡。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在 chk==0 校验阶段确认对方额外卡组至少有2张里侧表示的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_EXTRA,2,nil) end
end
-- 定义特殊召唤过滤函数 spfilter：判断被确认的额外卡组怪兽能否被通常特召到自己场上且有可用位置。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己场上是否存在可用于从额外卡组特殊召唤该怪兽 c 的空位（额外怪兽区或链接端，符合官方裁定 cid=21937）。
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 定义①效果的 operation 函数：随机选对方额外卡组2张里侧卡确认，若存在可特召怪兽则可任选1张在自己场上表侧特召。注：第59行写作 g:GetCount()<1，但官方裁定（cid=21937）明确「处理时对方额外卡组1张以下的场合什么都不进行」，故该边界应改为 g:GetCount()<2。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方额外卡组中所有里侧表示的卡片集合 hg。
	local hg=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA):Filter(Card.IsFacedown,nil)
	local g=hg:RandomSelect(tp,2)
	if g:GetCount()<1 then return end
	-- 向玩家 tp 展示随机选出的对方额外卡组里侧卡 g。
	Duel.ConfirmCards(tp,g)
	if g:IsExists(s.spfilter,1,nil,e,tp)
		-- 询问玩家 tp 是否从确认的卡片中选择1张特殊召唤。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否特殊召唤？"
		-- 向玩家 tp 发送提示信息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:FilterSelect(tp,s.spfilter,1,1,nil,e,tp)
		if sg:GetCount()>0 then
			-- 将选中的怪兽 sg 在自己场上表侧表示特殊召唤。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 定义②效果的适用范围函数 indtg：当本卡处于怪兽区时，适用对象为本卡自身以及正在与本卡进行战斗的怪兽。
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
-- 定义③效果的发动条件函数 ctcon：检查是否为对方效果（rp==1-tp、REASON_EFFECT）破坏了此前在自己怪兽区控制且经过融合召唤的这张卡。
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsReason(REASON_EFFECT)
end
-- 定义③效果的 target 函数：检查对方怪兽区是否存在至少1只可变更控制权的怪兽，并登记改变控制权的操作信息。
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在 chk==0 校验阶段确认对方怪兽区至少有1只可转移控制权的怪兽（Card.IsControlerCanBeChanged 内部已按 LOCATION_REASON_CONTROL 检查自己空位，ocgcore/card.cpp:4036）。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区所有当前可变更控制权的怪兽集合 g。
	local g=Duel.GetMatchingGroup(Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,nil)
	-- 设置连锁0的操作信息：声明预计变更对方至少1只怪兽的控制权（CATEGORY_CONTROL）。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
end
-- 定义③效果的 operation 函数：计算自己可用怪兽区空位数，选择对方任意数量（1至ct）可转控怪兽并得到其控制权。注：第86行 local c=e:GetHandler() 为未使用变量，第87行存在 YGO117 缺陷。
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实缺陷 / YGO117】控制权转移效果调用 Duel.GetLocationCount(tp,LOCATION_MZONE) 缺少第4参 LOCATION_REASON_CONTROL。经核对 ocgcore（libduel.cpp:1960、field.cpp:706-708），省略第4参默认使用 LOCATION_REASON_TOFIELD，会错误触发 filter_must_use_mzone 召唤格子限制并向 EFFECT_MAX_MZONE 回调传入错误原因；而 Duel.GetControl（operations.cpp:901）按 LOCATION_REASON_CONTROL 判定，可能导致空位计算不一致。修正思路：改为 Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_CONTROL)，并在第89行选卡前补充 if ct<=0 then return end 防止 ct 为负时在 playerop.cpp 强转为 uint8_t 回绕。
	local ct=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 向玩家 tp 发送提示信息：请选择要改变控制权的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让玩家 tp 从对方怪兽区选择 1 到 ct 只可变更控制权的怪兽（注：依赖第87行的 ct；若 ct<=0 提前返回更稳妥）。
	local g=Duel.SelectMatchingCard(tp,Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,1,ct,nil)
	if g:GetCount()>0 then
		-- 向双方显示玩家 tp 选中的怪兽动画提示（不取对象效果处理时选卡）。
		Duel.HintSelection(g)
		-- 使玩家 tp 永久获得所选对方怪兽 g 的控制权。
		Duel.GetControl(g,tp)
	end
end
