--希望皇オノマトピア
-- 效果：
-- 这个卡名在规则上也当作「刷拉拉」、「我我我」、「隆隆隆」、「怒怒怒」卡使用。这个卡名的效果1回合只能使用1次。
-- ①：自己主要阶段才能发动。从手卡把「希望皇 拟声乌托邦」以外的以下怪兽各最多1只守备表示特殊召唤。这个效果的发动后，直到回合结束时自己不是超量怪兽不能从额外卡组特殊召唤。
-- ●「刷拉拉」怪兽
-- ●「我我我」怪兽
-- ●「隆隆隆」怪兽
-- ●「怒怒怒」怪兽
function c8512558.initial_effect(c)
	-- 这个卡名在规则上也当作「刷拉拉」、「我我我」、「隆隆隆」、「怒怒怒」卡使用。这个卡名的效果1回合只能使用1次。①：自己主要阶段才能发动。从手卡把「希望皇 拟声乌托邦」以外的以下怪兽各最多1只守备表示特殊召唤。●「刷拉拉」怪兽 ●「我我我」怪兽 ●「隆隆隆」怪兽 ●「怒怒怒」怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(8512558,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1,8512558)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c8512558.sptg)
	e1:SetOperation(c8512558.spop)
	c:RegisterEffect(e1)
end
c8512558.combination2={}
-- 构造2只组合检查表第1项：分别包含「我我我」(0x54)与「隆隆隆」(0x59)的检查函数列表。
c8512558.combination2[1]=aux.CreateChecks(Card.IsSetCard,{0x54,0x59})
-- 构造2只组合检查表第2项：分别包含「我我我」(0x54)与「怒怒怒」(0x82)的检查函数列表。
c8512558.combination2[2]=aux.CreateChecks(Card.IsSetCard,{0x54,0x82})
-- 构造2只组合检查表第3项：分别包含「我我我」(0x54)与「刷拉拉」(0x8f)的检查函数列表。
c8512558.combination2[3]=aux.CreateChecks(Card.IsSetCard,{0x54,0x8f})
-- 构造2只组合检查表第4项：分别包含「隆隆隆」(0x59)与「怒怒怒」(0x82)的检查函数列表。
c8512558.combination2[4]=aux.CreateChecks(Card.IsSetCard,{0x59,0x82})
-- 构造2只组合检查表第5项：分别包含「隆隆隆」(0x59)与「刷拉拉」(0x8f)的检查函数列表。
c8512558.combination2[5]=aux.CreateChecks(Card.IsSetCard,{0x59,0x8f})
-- 构造2只组合检查表第6项：分别包含「怒怒怒」(0x82)与「刷拉拉」(0x8f)的检查函数列表。
c8512558.combination2[6]=aux.CreateChecks(Card.IsSetCard,{0x82,0x8f})
c8512558.combination3={}
-- 构造3只组合检查表第1项：分别包含「隆隆隆」(0x59)、「怒怒怒」(0x82)、「刷拉拉」(0x8f)的检查函数列表。
c8512558.combination3[1]=aux.CreateChecks(Card.IsSetCard,{0x59,0x82,0x8f})
-- 构造3只组合检查表第2项：分别包含「我我我」(0x54)、「怒怒怒」(0x82)、「刷拉拉」(0x8f)的检查函数列表。
c8512558.combination3[2]=aux.CreateChecks(Card.IsSetCard,{0x54,0x82,0x8f})
-- 构造3只组合检查表第3项：分别包含「我我我」(0x54)、「隆隆隆」(0x59)、「刷拉拉」(0x8f)的检查函数列表。
c8512558.combination3[3]=aux.CreateChecks(Card.IsSetCard,{0x54,0x59,0x8f})
-- 构造3只组合检查表第4项：分别包含「我我我」(0x54)、「隆隆隆」(0x59)、「怒怒怒」(0x82)的检查函数列表。
c8512558.combination3[4]=aux.CreateChecks(Card.IsSetCard,{0x54,0x59,0x82})
-- 构造4只组合检查表：分别包含「我我我」(0x54)、「隆隆隆」(0x59)、「怒怒怒」(0x82)、「刷拉拉」(0x8f)的检查函数列表。
c8512558.combination4=aux.CreateChecks(Card.IsSetCard,{0x54,0x59,0x82,0x8f})
-- 手卡特殊召唤过滤函数：筛选「我我我」「隆隆隆」「怒怒怒」「刷拉拉」字段且非同名、可特殊召唤的怪兽（详见下一行YGO311缺陷说明）。
function c8512558.spfilter(c,e,tp)
	-- 判定卡片属于四个指定字段之一、不是「希望皇 拟声乌托邦」且可特殊召唤。【脚本缺陷/YGO311】本效果spop仅以POS_FACEUP_DEFENSE守备表示特殊召唤，此处IsCanBeSpecialSummoned省略了第6参数sumpos（默认POS_FACEUP，包含攻击表示），在禁止守备表示特殊召唤等表示形式封锁下会误判为可特招；应补充为c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
	return c:IsSetCard(0x54,0x59,0x82,0x8f) and not c:IsCode(8512558) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果目标判定：检查自己怪兽区有空位且手卡存在至少1只符合spfilter条件的怪兽。
function c8512558.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己主要怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查（chk==0）：确认自己手卡存在至少1只满足spfilter条件的怪兽。
		and Duel.IsExistingMatchingCard(c8512558.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
	end
	-- 设置连锁操作信息：预计从自己手卡特殊召唤至少1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 组合合法性检查函数：按所选怪兽数量（1至4只），确保每只怪兽可分别对应到不同的指定字段（各最多1只）。
function c8512558.gcheck(g)
	if #g==1 then
		return true
	elseif #g==2 then
		return g:CheckSubGroupEach(c8512558.combination2[1])
			or g:CheckSubGroupEach(c8512558.combination2[2])
			or g:CheckSubGroupEach(c8512558.combination2[3])
			or g:CheckSubGroupEach(c8512558.combination2[4])
			or g:CheckSubGroupEach(c8512558.combination2[5])
			or g:CheckSubGroupEach(c8512558.combination2[6])
	elseif #g==3 then
		return g:CheckSubGroupEach(c8512558.combination3[1])
			or g:CheckSubGroupEach(c8512558.combination3[2])
			or g:CheckSubGroupEach(c8512558.combination3[3])
			or g:CheckSubGroupEach(c8512558.combination3[4])
	elseif #g==4 then
		return g:CheckSubGroupEach(c8512558.combination4)
	end
end
-- 效果处理：在怪兽区空位与同时特招限制允许范围内，从手卡选出1至4只分属不同指定字段的怪兽守备表示特殊召唤，随后施加本回合只能从额外卡组特招超量怪兽的自肃。
function c8512558.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己手卡中所有符合spfilter条件的候选怪兽。
	local g=Duel.GetMatchingGroup(c8512558.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
	-- 获取自己主要怪兽区的当前可用空位数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft>0 and #g>0 then
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		-- 向自己玩家显示“请选择要特殊召唤的卡”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:SelectSubGroup(tp,c8512558.gcheck,false,1,math.min(4,ft))
		-- 将选出的怪兽以表侧守备表示特殊召唤到自己场上。
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
	-- 这个效果的发动后，直到回合结束时自己不是超量怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c8512558.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 对玩家tp注册直到回合结束时生效的额外卡组特殊召唤自肃效果。
	Duel.RegisterEffect(e1,tp)
end
-- 自肃限制函数：禁止从额外卡组特殊召唤超量怪兽以外的怪兽。
function c8512558.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsType(TYPE_XYZ) and c:IsLocation(LOCATION_EXTRA)
end
