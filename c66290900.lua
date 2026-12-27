--団結する剣闘獣
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不用「剑斗兽」怪兽不能攻击宣言。
-- ①：自己·对方的战斗阶段才能发动。从自己的手卡·场上·墓地让「剑斗兽」融合怪兽卡决定的融合素材怪兽回到持有者卡组，把那1只融合怪兽从额外卡组无视召唤条件特殊召唤。
function c66290900.initial_effect(c)
	-- ①：自己·对方的战斗阶段才能发动。从自己的手卡·场上·墓地让「剑斗兽」融合怪兽卡决定的融合素材怪兽回到持有者卡组，把那1只融合怪兽从额外卡组无视召唤条件特殊召唤。【问题】e1的SetCategory漏写CATEGORY_TODECK。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,66290900+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c66290900.cost)
	e1:SetCondition(c66290900.condition)
	e1:SetTarget(c66290900.target)
	e1:SetOperation(c66290900.activate)
	c:RegisterEffect(e1)
	-- 注册自定义行为计数器：记录玩家本回合是否使用非「剑斗兽」怪兽进行过攻击宣言
	Duel.AddCustomActivityCounter(66290900,ACTIVITY_ATTACK,c66290900.counterfilter)
end
-- 定义计数器过滤函数：只有「剑斗兽」(0x1019)怪兽的攻击宣言不计入违规
function c66290900.counterfilter(c)
	return c:IsSetCard(0x1019)
end
-- 定义发动代价：检查本回合尚未用非「剑斗兽」怪兽攻击宣言，并适用直到回合结束时不能用「剑斗兽」以外怪兽攻击宣言的誓约限制
function c66290900.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家本回合用非「剑斗兽」怪兽攻击宣言的次数是否为0
	if chk==0 then return Duel.GetCustomActivityCount(66290900,tp,ACTIVITY_ATTACK)==0 end
	-- 这张卡发动的回合，自己不用「剑斗兽」怪兽不能攻击宣言。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c66290900.atktg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家tp注册直到回合结束时的攻击宣言限制誓约效果
	Duel.RegisterEffect(e1,tp)
end
-- 定义攻击限制目标函数：限制所有不是「剑斗兽」(0x1019)的怪兽
function c66290900.atktg(e,c)
	return not c:IsSetCard(0x1019)
end
-- 定义发动条件：当前阶段必须处于战斗阶段内
function c66290900.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的决斗阶段ph
	local ph=Duel.GetCurrentPhase()
	return ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE
end
-- 定义融合素材过滤函数：筛选能回到卡组、属于怪兽且不受本效果影响的卡
function c66290900.filter1(c,e)
	return c:IsAbleToDeck() and c:IsType(TYPE_MONSTER) and not c:IsImmuneToEffect(e)
end
-- 定义额外卡组融合怪兽过滤函数：筛选「剑斗兽」融合怪兽、能无视召唤条件特殊召唤且现有素材组m可满足其融合素材要求
function c66290900.filter2(c,e,tp,m,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x1019) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and c:CheckFusionMaterial(m,nil,chkf,true)
end
-- 定义发动目标：检查是否存在满足条件的「剑斗兽」融合怪兽与对应素材，并登记特殊召唤及回卡组的操作信息
function c66290900.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp|0x200
		-- 获取自己手卡·墓地·怪兽区所有满足filter1的融合素材候选卡组mg
		local mg=Duel.GetMatchingGroup(c66290900.filter1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE,0,nil,e)
		-- 检查自己额外卡组是否存在至少1只满足filter2条件的「剑斗兽」融合怪兽
		return Duel.IsExistingMatchingCard(c66290900.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,chkf)
	end
	-- 登记当前连锁将从额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 登记当前连锁将从手卡·墓地·怪兽区使至少1张卡回到卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE)
end
-- 定义需要给对方确认的素材过滤函数：筛选位于手卡或场上里侧表示的怪兽
function c66290900.cffilter(c)
	return c:IsLocation(LOCATION_HAND) or (c:IsLocation(LOCATION_MZONE) and c:IsFacedown())
end
-- 定义结算处理：选择「剑斗兽」融合怪兽与对应素材，必要时向对方确认非公开信息素材，将素材洗回卡组后中断并无视召唤条件特殊召唤该融合怪兽
function c66290900.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp|0x200
	-- 获取自己手卡·墓地·怪兽区受王家长眠之谷过滤且满足filter1的素材卡组mg
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c66290900.filter1),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE,0,nil,e)
	-- 获取自己额外卡组当前满足filter2条件的「剑斗兽」融合怪兽组sg
	local sg=Duel.GetMatchingGroup(c66290900.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg,chkf)
	if sg:GetCount()>0 then
		-- 提示玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 让玩家按所选融合怪兽tc的素材要求从mg中选择融合素材mat
		local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf,true)
		local cf=mat:Filter(c66290900.cffilter,nil)
		if cf:GetCount()>0 then
			-- 将素材中来自手卡或场上里侧表示的非公开卡片展示给对方确认
			Duel.ConfirmCards(1-tp,cf)
		end
		-- 将所选融合素材mat以效果原因洗回持有者卡组。【确认真实缺陷 / YGO402】本行调用Duel.SendtoDeck且target第52行也显式登记了CATEGORY_TODECK操作信息，但第7行e1:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了CATEGORY_TODECK。影响：依赖e:IsHasCategory(CATEGORY_TODECK)等效果分类检测的卡片无法识别本卡包含回卡组效果；修正思路：第7行应改为e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)。
		Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		-- 中断当前效果，使回卡组与后续特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 将所选的「剑斗兽」融合怪兽tc以表侧表示无视召唤条件特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)
	end
end
