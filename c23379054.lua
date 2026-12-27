--劫火の舟守 ゴースト・カロン
-- 效果：
-- 「劫火之舟守 幽鬼冥船夫」的效果1回合只能使用1次，这个效果发动的回合，自己不是龙族怪兽不能特殊召唤。
-- ①：对方场上有怪兽存在，自己场上没有这张卡以外的怪兽存在的场合，以自己墓地1只融合怪兽为对象才能发动。墓地的那只怪兽和场上的这张卡除外，把持有和那2只的等级合计相同等级的1只龙族同调怪兽从额外卡组特殊召唤。
function c23379054.initial_effect(c)
	-- ①：对方场上有怪兽存在，自己场上没有这张卡以外的怪兽存在的场合，以自己墓地1只融合怪兽为对象才能发动。墓地的那只怪兽和场上的这张卡除外，把持有和那2只的等级合计相同等级的1只龙族同调怪兽从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,23379054)
	e1:SetCondition(c23379054.condition)
	e1:SetCost(c23379054.cost)
	e1:SetTarget(c23379054.target)
	e1:SetOperation(c23379054.operation)
	c:RegisterEffect(e1)
	-- 注册自定义行动计数器(23379054)，记录玩家本回合是否进行过不符合counterfilter条件的特殊召唤。
	Duel.AddCustomActivityCounter(23379054,ACTIVITY_SPSUMMON,c23379054.counterfilter)
end
-- 计数器过滤函数：仅表侧表示的龙族怪兽视为合法（其余特殊召唤会计入违例次数）。
function c23379054.counterfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsFaceup()
end
-- ①效果发动条件：对方场上有怪兽存在，且自己怪兽区只有这张卡1只怪兽。
function c23379054.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方怪兽区是否存在至少1只怪兽。
	return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
		-- 检查自己怪兽区怪兽数量是否恰好为1（即没有这张卡以外的怪兽）。
		and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==1
end
-- ①效果誓约代价函数：检查本回合自己尚未特殊召唤过非龙族怪兽，并施加本回合只能特殊召唤龙族怪兽的限制。
function c23379054.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自定义行动计数器，确认本回合自己没有特殊召唤过非龙族怪兽。
	if chk==0 then return Duel.GetCustomActivityCount(23379054,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不是龙族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c23379054.splimit)
	-- 将龙族特殊召唤限制的誓约效果注册到自己玩家上。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制函数：禁止特殊召唤种族不是龙族的怪兽。
function c23379054.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:GetRace()~=RACE_DRAGON
end
-- 对象过滤函数：筛选自己墓地中可被除外且额外卡组存在对应合计等级龙族同调怪兽的融合怪兽。
function c23379054.filter1(c,e,tp,lv,mc)
	return c:IsType(TYPE_FUSION) and c:IsAbleToRemove()
		-- 检查额外卡组是否存在等级等于自身与目标融合怪兽等级之和的符合条件的龙族同调怪兽（并预估自身离场后的额外出场空位）。
		and Duel.IsExistingMatchingCard(c23379054.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,lv+c:GetLevel(),mc)
end
-- 特召过滤函数：筛选额外卡组中等级为lv的龙族同调怪兽，且可被特殊召唤并有足够额外怪兽区/连接端空位。
function c23379054.filter2(c,e,tp,lv,mc)
	return c:IsLevel(lv) and c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO)
		-- 检查怪兽能否被本效果特殊召唤，以及将mc（自身）离场后额外卡组出场空位是否大于0。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- ①效果目标选择函数：检查自身是否可除外且墓地存在满足条件的融合怪兽对象。
function c23379054.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c23379054.filter1(chkc,e,tp,c:GetLevel(),c) end
	if chk==0 then return c:IsAbleToRemove()
		-- 检查自己墓地是否存在至少1只符合filter1条件的融合怪兽可作为对象。
		and Duel.IsExistingTarget(c23379054.filter1,tp,LOCATION_GRAVE,0,1,nil,e,tp,c:GetLevel(),c) end
	-- 提示玩家选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1只符合条件的融合怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c23379054.filter1,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,c:GetLevel(),c)
	g:AddCard(e:GetHandler())
	-- 设置除外的操作信息（目标为对象融合怪兽与自身共2张）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,2,tp,LOCATION_GRAVE)
	-- 设置特殊召唤的操作信息（预计从额外卡组特殊召唤1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果处理函数：若自身和对象融合怪兽仍与效果保持联系，则将2只除外并从额外卡组特召等级等于两者等级合计的1只龙族同调怪兽。
function c23379054.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本效果连锁指定的融合怪兽对象。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
	local lv=c:GetLevel()+tc:GetLevel()
	local g=Group.FromCards(c,tc)
	-- 【脚本缺陷/YGO402】将这张卡和对象融合怪兽以效果表侧表示除外，若成功除外2张则继续执行特殊召唤；但效果 e1 的 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE（虽在 target 中已设置 CATEGORY_REMOVE 的 SetOperationInfo，仍会导致依赖 Effect:IsHasCategory 的判定无法识别除外分类）。
	if Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==2 then
		-- 提示玩家选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从额外卡组选择1只等级等于原2只等级合计的龙族同调怪兽（此时2只已离场，mc传nil）。
		local sg=Duel.SelectMatchingCard(tp,c23379054.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,lv,nil)
		if sg:GetCount()>0 then
			-- 将选中的龙族同调怪兽以效果表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
