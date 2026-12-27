--バックグランド・ドラゴン
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡在墓地存在，自己场上没有卡存在的场合才能发动。墓地的这张卡和手卡1只4星以下的龙族怪兽守备表示特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
function c84976088.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：这张卡在墓地存在，自己场上没有卡存在的场合才能发动。墓地的这张卡和手卡1只4星以下的龙族怪兽守备表示特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84976088,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,84976088)
	e1:SetCondition(c84976088.spcon)
	e1:SetTarget(c84976088.sptg)
	e1:SetOperation(c84976088.spop)
	c:RegisterEffect(e1)
end
-- 发动条件：检查自己场上是否没有任何卡。
function c84976088.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己场上（怪兽区与魔陷区）的卡片数量是否为0。
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)==0
end
-- 手卡特殊召唤对象过滤函数：筛选4星以下、龙族且可被特殊召唤的怪兽。
function c84976088.filter(c,e,tp)
	-- 筛选4星以下龙族且可特殊召唤的怪兽。【脚本缺陷/YGO311】本效果spop仅以POS_FACEUP_DEFENSE守备表示特殊召唤，此处IsCanBeSpecialSummoned省略了第6参数sumpos（默认POS_FACEUP，包含攻击表示），在禁止守备表示特殊召唤等表示形式封锁下会误判为可特招；应补充为c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
	return c:IsLevelBelow(4) and c:IsRace(RACE_DRAGON) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果目标判定：在非青眼精灵龙封锁下，检查自己怪兽区至少有2个空位、自身可从墓地特招，且手卡存在满足条件的龙族怪兽。
function c84976088.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区可用空位是否大于1（至少2个空位，用于同时特招自身与手卡怪兽）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查墓地自身是否可特殊召唤。【脚本缺陷/YGO311】spop仅以POS_FACEUP_DEFENSE守备表示特殊召唤，此处IsCanBeSpecialSummoned省略了第6参数sumpos（默认POS_FACEUP），在禁止守备表示特殊召唤等表示形式封锁下会误判；应改为e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己手卡中是否存在至少1只满足filter条件的4星以下龙族怪兽（排除自身）。
		and Duel.IsExistingMatchingCard(c84976088.filter,tp,LOCATION_HAND,0,1,e:GetHandler(),e,tp) end
	-- 设置连锁操作信息：预计从自己手卡特殊召唤2只怪兽（注：实际为手卡1只+墓地自身1只，此处未把墓地位置或自身卡片计入操作信息，建议补充LOCATION_GRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND)
end
-- 效果处理：再次确认自身与效果关联、无同时特招封锁且空位不少于2后，从手卡选1只4星以下龙族怪兽与墓地的自身一同表侧守备表示特殊召唤，并给自身赋予离场除外效果。
function c84976088.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与效果关联且可特殊召唤，否则中止处理。【脚本缺陷/YGO311】后续Duel.SpecialSummon仅以POS_FACEUP_DEFENSE守备表示特殊召唤，此处IsCanBeSpecialSummoned省略了第6参数sumpos（默认POS_FACEUP），在禁止守备表示特殊召唤等表示形式封锁下会误判；应改为c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
	if not c:IsRelateToEffect(e) or not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 处理时重新检查自己主要怪兽区可用空位，若不足2个则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	-- 向自己玩家显示“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡中选择1只满足filter条件的4星以下龙族怪兽（排除自身）。
	local g=Duel.SelectMatchingCard(tp,c84976088.filter,tp,LOCATION_HAND,0,1,1,c,e,tp)
	if g:GetCount()>0 then
		g:AddCard(c)
		-- 将选中的手卡怪兽与墓地的自身同时以表侧守备表示特殊召唤到自己场上，若至少成功特招1只则继续附加离场除外效果。
		if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 then
			-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e2:SetValue(LOCATION_REMOVED)
			c:RegisterEffect(e2,true)
		end
	end
end
