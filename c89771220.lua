--天斗輝巧極
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：从自己的手卡·场上把「北极天熊北斗星」和「龙辉巧-扶筐增二」各1张除外，把1只「天极辉舰-熊斗龙巧」从额外卡组特殊召唤。场上有「北极天熊-勾陈一」或者「龙辉巧-右枢α」存在的场合，也能把要除外的卡之内1张从卡组除外。
-- ②：自己为让「北极天熊」、「龙辉巧」怪兽的效果发动而把怪兽解放的场合，可以作为代替把墓地的这张卡除外。
-- 【静态诊断核查：误报】YGO259 提示未检测到「龙辉巧」字段代码（0x154），实际属于 ygopro 合法的反向标记效果惯用法：本卡在墓地注册 e2（代码 89771220，供「龙辉巧」怪兽检测）和 e3（代码 16471775，供「北极天熊」怪兽检测）两个替代解放标记效果，由各怪兽脚本反向检测，无需在本卡脚本内引用 0x154
function c89771220.initial_effect(c)
	-- 登记卡名关联信息：记录本卡文本记载了「北极天熊北斗星」（89264428）、「龙辉巧-扶筐增二」（58793369）、「龙辉巧-右枢α」（97148796）、「北极天熊-勾陈一」（27693363）
	aux.AddCodeList(c,89264428,58793369,97148796,27693363)
	-- ①：从自己的手卡·场上把「北极天熊北斗星」和「龙辉巧-扶筐增二」各1张除外，把1只「天极辉舰-熊斗龙巧」从额外卡组特殊召唤。场上有「北极天熊-勾陈一」或者「龙辉巧-右枢α」存在的场合，也能把要除外的卡之内1张从卡组除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c89771220.target)
	e1:SetOperation(c89771220.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己为让「北极天熊」、「龙辉巧」怪兽的效果发动而把怪兽解放的场合，可以作为代替把墓地的这张卡除外。（通过墓地注册标记效果 89771220 与克隆效果 16471775 实现）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(89771220)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,89771220)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(16471775)
	c:RegisterEffect(e3)
end
-- 卡组除外条件过滤函数：判定卡片是否为表侧表示的「龙辉巧-右枢α」（97148796）或「北极天熊-勾陈一」（27693363）
function c89771220.deckconfilter(c)
	return c:IsCode(97148796,27693363) and c:IsFaceup()
end
-- 卡组除外条件检查函数：判定双方场上是否存在上述 2 种指定怪兽之一
function c89771220.deckcon(tp)
	-- 检查双方场上（LOCATION_ONFIELD）是否至少存在 1 张满足 deckconfilter 的卡
	return Duel.IsExistingMatchingCard(c89771220.deckconfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
-- 除外素材过滤函数：判定卡片是否为「北极天熊北斗星」（89264428）或「龙辉巧-扶筐增二」（58793369）且可被除外
function c89771220.cfilter(c)
	return c:IsCode(89264428,58793369) and c:IsAbleToRemove()
end
-- 素材组合合法性检查：选出的 2 张卡卡名必须各不相同、来自卡组的最多 1 张，且除外后有额外怪兽区可用以特招「天极辉舰-熊斗龙巧」
function c89771220.fselect(g,e,tp)
	return g:GetClassCount(Card.GetCode)==2 and g:FilterCount(Card.IsLocation,nil,LOCATION_DECK)<=1
		-- 确认额外卡组存在在除外素材组 g 后可合法特殊召唤的「天极辉舰-熊斗龙巧」
		and Duel.IsExistingMatchingCard(c89771220.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,g)
end
-- 额外卡组特招目标过滤函数：判定是否为「天极辉舰-熊斗龙巧」（33250142）、可无视苏生限制（但检查召唤条件）特招，且额外特招格数大于 0
function c89771220.spfilter(c,e,tp,g)
	return c:IsCode(33250142) and c:IsCanBeSpecialSummoned(e,0,tp,false,true)
		-- 计算在让素材组 g 离场后，从额外卡组将 c 特殊召唤的可用格数是否大于 0
		and Duel.GetLocationCountFromEx(tp,tp,g,c)>0
end
-- 发动检查与信息声明：根据 deckcon 决定是否纳入卡组，检查是否存在合法 2 张素材组合，并声明除外与额外特招操作信息
function c89771220.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=LOCATION_HAND+LOCATION_ONFIELD
	if c89771220.deckcon(tp) then loc=loc|LOCATION_DECK end
	-- 获取自己手卡·场上（若满足条件则加上卡组）中所有可作为除外素材的卡片组
	local g=Duel.GetMatchingGroup(c89771220.cfilter,tp,loc,0,nil)
	if chk==0 then return g:CheckSubGroup(c89771220.fselect,2,2,e,tp) end
	-- 声明当前连锁的操作信息：将从自己手卡·场上·卡组除外 2 张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_DECK)
	-- 声明当前连锁的操作信息：将从额外卡组特殊召唤 1 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：选择合法的 2 张素材卡以表侧表示除外，成功后从额外卡组特殊召唤 1 只「天极辉舰-熊斗龙巧」并完成正规召唤手续
function c89771220.activate(e,tp,eg,ep,ev,re,r,rp)
	local loc=LOCATION_HAND+LOCATION_ONFIELD
	if c89771220.deckcon(tp) then loc=loc|LOCATION_DECK end
	-- 获取当前处理时可用的素材卡片组
	local g=Duel.GetMatchingGroup(c89771220.cfilter,tp,loc,0,nil)
	-- 发送选择提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local rg=g:SelectSubGroup(tp,c89771220.fselect,false,2,2,e,tp)
	-- 确认已选出素材组 rg 并成功以表侧表示、效果原因（REASON_EFFECT）将其除外
	if rg and Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)~=0 then
		-- 发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从额外卡组选择 1 只可特殊召唤的「天极辉舰-熊斗龙巧」
		local sg=Duel.SelectMatchingCard(tp,c89771220.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
		if #sg>0 then
			-- 将选中的「天极辉舰-熊斗龙巧」以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(sg,0,tp,tp,false,true,POS_FACEUP)
			sg:GetFirst():CompleteProcedure()
		end
	end
end
