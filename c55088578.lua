--オノマトカゲ
-- 效果：
-- 这个卡名在规则上也当作「刷拉拉」、「我我我」、「隆隆隆」、「怒怒怒」卡使用。这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡·墓地存在，自己场上有「刷拉拉」、「我我我」、「隆隆隆」、「怒怒怒」怪兽的其中任意种存在的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
-- ②：把墓地的这张卡除外才能发动。从自己墓地让最多2只超量怪兽回到额外卡组。
local s,id,o=GetID()
-- 注册卡片的两个起动效果：①从手卡·墓地特殊召唤并附加离场除外限制；②除外墓地的自身回收最多2只超量怪兽。
function s.initial_effect(c)
	-- ①：这张卡在手卡·墓地存在，自己场上有「刷拉拉」、「我我我」、「隆隆隆」、「怒怒怒」怪兽的其中任意种存在的场合才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE+LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。从自己墓地让最多2只超量怪兽回到额外卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回收超量怪兽"
	e2:SetCategory(CATEGORY_TOEXTRA)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 使用通用代价函数 aux.bfgcost：检查并把墓地的这张卡除外作为发动代价。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
-- ①效果的场上条件过滤函数：表侧表示且字段为「刷拉拉」（0x8f）、「我我我」（0x54）、「隆隆隆」（0x59）或「怒怒怒」（0x82）之一。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x8f,0x54,0x59,0x82)
end
-- ①效果的发动条件函数：检查自己怪兽区是否存在满足条件的字段怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自己场上存在至少1只表侧表示的指定字段怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的对象检查函数：确认自己场上有空怪兽格且自身可以被特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否有至少1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计特殊召唤自身（1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：在自身仍与连锁有关联且不受王家长眠之谷妨碍时特殊召唤自身，并施加离场除外重定向（注意该重定向效果漏设了 EFFECT_FLAG_CANNOT_DISABLE，见第46行诊断）。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与当前连锁相关联、未受墓地封印效果阻碍，并尝试以表侧表示特殊召唤自身。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷（Warning/YGO340）】动态施加的单卡离场重定向效果 e1 缺少 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。在 ocgcore 中 card::filter_effect(EFFECT_LEAVE_FIELD_REDIRECT) 会过滤被无效的效果，RegisterEffect(e1,true) 仅在注册时无视免疫，不防后续无效；若该卡离场前被效果无效，将无法正确除外而误送墓地。应补充 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
-- ②效果的过滤函数：筛选可返回额外卡组的超量怪兽。
function s.thfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsAbleToExtra()
end
-- ②效果的对象检查函数：检查除自身外自己墓地是否存在至少1只可回额外卡组的超量怪兽。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地（排除自身）是否存在至少1只符合条件的超量怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 设置操作信息：预计从自己墓地使至少1只超量怪兽返回额外卡组。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果的处理函数：从自己墓地选择1～2只不受王家长眠之谷妨碍的超量怪兽返回额外卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要返回额外卡组的超量怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己墓地选择1～2只满足 s.thfilter 且不受王家长眠之谷妨碍的超量怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,2,nil)
	if g:GetCount()>0 then
		-- 向双方展示被选中的超量怪兽。
		Duel.HintSelection(g)
		-- 将选中的超量怪兽以效果返回额外卡组。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
