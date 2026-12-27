--魔導召喚士 テンペル
-- 效果：
-- 自己把名字带有「魔导书」的魔法卡发动的自己回合的主要阶段时，把这张卡解放才能发动。从卡组把1只光属性或者暗属性的魔法师族·5星以上的怪兽特殊召唤。这个效果发动的回合，自己不能把其他的5星以上的怪兽特殊召唤。
-- 【静态诊断核查：误报】YGO252 提示未出现 ATTRIBUTE_LIGHT/ATTRIBUTE_DARK 常量，但第 42 行 spfilter 中实际以组合十六进制字面量 c:IsAttribute(0x30) 过滤（0x10 光 + 0x20 暗 = 0x30），运行时功能完全正确，仅属魔法数字写法影响可读性，建议改为 ATTRIBUTE_LIGHT+ATTRIBUTE_DARK
function c87608852.initial_effect(c)
	-- 自己把名字带有「魔导书」的魔法卡发动的自己回合的主要阶段时，把这张卡解放才能发动。从卡组把1只光属性或者暗属性的魔法师族·5星以上的怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(87608852,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c87608852.spcost)
	e1:SetTarget(c87608852.sptg)
	e1:SetOperation(c87608852.spop)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器（ACTIVITY_SPSUMMON），记录本回合玩家是否特殊召唤过 5 星以上的怪兽
	Duel.AddCustomActivityCounter(87608852,ACTIVITY_SPSUMMON,c87608852.counterfilter)
	-- 注册自定义活动计数器（ACTIVITY_CHAIN），记录本回合玩家是否发动过名字带有「魔导书」的魔法卡
	Duel.AddCustomActivityCounter(87608852,ACTIVITY_CHAIN,c87608852.chainfilter)
end
-- 特殊召唤计数器过滤函数：返回 false 时（即特殊召唤了 5 星以上怪兽）计数器加 1
function c87608852.counterfilter(c)
	return not c:IsLevelAbove(5)
end
-- 连锁计数器过滤函数：返回 false 时（即发动了卡名带有「魔导书」（0x106e）的魔法卡）计数器加 1
function c87608852.chainfilter(re,tp,cid)
	return not (re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL) and re:GetHandler():IsSetCard(0x106e))
end
-- 发动代价与条件检查函数：确认自身可解放，满足本回合未特殊召唤过其他 5 星以上怪兽且已发动过「魔导书」魔法卡
function c87608852.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable()
		-- 检查本回合自己特殊召唤 5 星以上怪兽的次数是否为 0（确保誓约限制在发动前未违反）
		and Duel.GetCustomActivityCount(87608852,tp,ACTIVITY_SPSUMMON)==0
		-- 检查本回合自己发动「魔导书」魔法卡的次数是否大于 0
		and Duel.GetCustomActivityCount(87608852,tp,ACTIVITY_CHAIN)>0 end
	-- 作为发动代价（REASON_COST）将自身解放
	Duel.Release(e:GetHandler(),REASON_COST)
	-- 这个效果发动的回合，自己不能把其他的5星以上的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c87608852.splimit)
	e1:SetLabelObject(e)
	-- 向自己玩家注册直至回合结束为止的誓约限制效果 e1（禁止特殊召唤其他 5 星以上怪兽）
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制目标函数：若不是由当前效果 e（LabelObject）引起的特殊召唤，且目标为 5 星以上怪兽，则禁止其特殊召唤
function c87608852.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return e:GetLabelObject()~=se and c:IsLevelAbove(5)
end
-- 过滤从卡组特殊召唤的对象：5 星以上、魔法师族、光或暗属性（0x30 = 0x10+0x20），且可由本效果正常特殊召唤
function c87608852.spfilter(c,e,tp)
	return c:IsLevelAbove(5) and c:IsRace(RACE_SPELLCASTER) and c:IsAttribute(0x30)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动前目标检查：考虑自身解放后空出 1 格，判定怪兽区是否足够且卡组存在符合条件的怪兽
function c87608852.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查怪兽区可用格数大于 -1（因自身作为代价解放后会腾出 1 个位置）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查卡组中至少存在 1 只符合 spfilter 条件的怪兽
		and Duel.IsExistingMatchingCard(c87608852.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 声明当前连锁的操作信息：将从卡组特殊召唤 1 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_DECK)
end
-- 效果处理函数：再次确认有空格后，从卡组选择 1 只符合条件的怪兽以表侧表示特殊召唤
function c87608852.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若怪兽区可用格数小于等于 0（无空位），则直接中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从卡组中选择 1 只符合 spfilter 条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c87608852.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
