--クロシープ
-- 效果：
-- 卡名不同的怪兽2只
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡所连接区有怪兽特殊召唤的场合才能发动。这张卡所连接区的怪兽种类的以下效果各适用。
-- ●仪式：自己抽2张。那之后，选自己2张手卡丢弃。
-- ●融合：从自己墓地把1只4星以下的怪兽特殊召唤。
-- ●同调：自己场上的全部怪兽的攻击力上升700。
-- ●超量：对方场上的全部怪兽的攻击力下降700。
function c50277355.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加连接召唤手续：使用2只满足 lcheck（卡名不同）的怪兽作为连接素材
	aux.AddLinkProcedure(c,nil,2,2,c50277355.lcheck)
	-- 这个卡名的效果1回合只能使用1次。①：这张卡所连接区有怪兽特殊召唤的场合才能发动。这张卡所连接区的怪兽种类的以下效果各适用。●仪式：自己抽2张。那之后，选自己2张手卡丢弃。●融合：从自己墓地把1只4星以下的怪兽特殊召唤。●同调：自己场上的全部怪兽的攻击力上升700。●超量：对方场上的全部怪兽的攻击力下降700。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_HANDES_SELF+CATEGORY_SPECIAL_SUMMON+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,50277355)
	e1:SetCondition(c50277355.condition)
	e1:SetTarget(c50277355.target)
	e1:SetOperation(c50277355.activate)
	c:RegisterEffect(e1)
end
-- 连接素材检查函数：要求所选素材的卡名各不相同（按 GetLinkCode 去重数量等于素材总数）
function c50277355.lcheck(g,lc)
	return g:GetClassCount(Card.GetLinkCode)==g:GetCount()
end
-- 连接区特召匹配函数：检查怪兽是否包含在连接端怪兽组 lg 中
function c50277355.cfilter(c,lg)
	return lg:IsContains(c)
end
-- 融合适用效果的过滤函数：等级4星以下且可被特殊召唤的怪兽
function c50277355.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果发动条件：判断本次特殊召唤事件 eg 中是否存在位于这张卡所连接区的怪兽（存在漏触发缺陷，见第35行说明）
function c50277355.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷/YGO396】仅通过 e:GetHandler():GetLinkedGroup() 获取当前仍在场上的被连接怪兽来检查 eg；若怪兽在连接区特殊召唤后立刻离场（例如彼岸怪兽自爆或被立即作为素材/效果离场），GetLinkedGroup() 将不包含该怪兽，导致本效果漏触发。应配合 GetLinkedZone 与 GetPreviousSequence 等判定（参考 ygopro-scripts #1051）
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c50277355.cfilter,1,nil,lg)
end
-- 连接区种类判定过滤函数：表侧表示且属于指定卡片种类（仪式/融合/同调/超量）
function c50277355.lkfilter(c,type)
	return c:IsFaceup() and c:IsType(type)
end
-- ①效果目标函数：分别检查仪式/融合/同调/超量四项适用条件是否至少有一项满足，并登记抽卡、丢弃手卡与墓地特召的操作信息
function c50277355.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local lg=e:GetHandler():GetLinkedGroup()
	-- 判断仪式效果 b1 是否可适用：自己能抽2张且所连接区有表侧仪式怪兽
	local b1=Duel.IsPlayerCanDraw(tp,2) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_RITUAL)
	-- 判断融合效果 b2 的前置条件：自己主要怪兽区有空位
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续判断融合效果 b2：墓地存在可特召的4星以下怪兽且所连接区有表侧融合怪兽
		and Duel.IsExistingMatchingCard(c50277355.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_FUSION)
	-- 判断同调效果 b3 是否可适用：自己场上有表侧怪兽且所连接区有表侧同调怪兽
	local b3=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_SYNCHRO)
	-- 判断超量效果 b4 是否可适用：对方场上有表侧怪兽且所连接区有表侧超量怪兽
	local b4=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_XYZ)
	if chk==0 then return b1 or b2 or b3 or b4 end
	-- 登记操作信息：预计自己抽2张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
	-- 登记操作信息：预计自己丢弃2张手卡
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,2)
	-- 登记操作信息：预计从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ①效果处理函数：按仪式→融合→同调→超量顺序依次重新检测连接区怪兽种类并适用对应效果，各项之间使用 Duel.BreakEffect 分隔
function c50277355.activate(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	local lg=e:GetHandler():GetLinkedGroup()
	local res=0
	-- 处理时判定仪式效果 b1：自己能抽2张且所连接区存在表侧仪式怪兽
	local b1=Duel.IsPlayerCanDraw(tp,2) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_RITUAL)
	if b1 then
		-- 自己从卡组抽2张卡，记录实际抽卡数量到 res
		res=Duel.Draw(tp,2,REASON_EFFECT)
		if res==2 then
			-- 手动洗切自己手卡
			Duel.ShuffleHand(tp)
			-- 中断当前效果处理，使后续丢弃手卡与抽卡视为不同时处理
			Duel.BreakEffect()
			-- 让自己选择2张手卡以效果丢弃
			Duel.DiscardHand(tp,aux.TRUE,2,2,REASON_EFFECT+REASON_DISCARD)
		end
	end
	lg=e:GetHandler():GetLinkedGroup()
	-- 处理时判定融合效果 b2 前置条件：自己主要怪兽区有空位
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续判定融合效果 b2：墓地存在受王谷过滤后仍可特召的4星以下怪兽且所连接区有表侧融合怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c50277355.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_FUSION)
	if b2 then
		-- 若前面已有效果实际适用（res~=0），则中断效果处理以区分不同时
		if res~=0 then Duel.BreakEffect() end
		-- 向自己玩家发送提示信息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让自己在自己墓地选择1只符合条件的4星以下怪兽（受王谷过滤）
		local g1=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c50277355.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		if g1:GetCount()>0 then
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上，并更新 res
			res=Duel.SpecialSummon(g1,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	lg=e:GetHandler():GetLinkedGroup()
	-- 处理时判定同调效果 b3：自己场上有表侧怪兽且所连接区有表侧同调怪兽
	local b3=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_SYNCHRO)
	if b3 then
		-- 若前面已有效果实际适用（res~=0），则中断效果处理以区分不同时
		if res~=0 then Duel.BreakEffect() end
		-- 获取自己场上全部表侧表示怪兽
		local g2=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
		local tc1=g2:GetFirst()
		while tc1 do
			-- ●同调：自己场上的全部怪兽的攻击力上升700。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(700)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc1:RegisterEffect(e1)
			res=res+1
			tc1=g2:GetNext()
		end
	end
	lg=e:GetHandler():GetLinkedGroup()
	-- 处理时判定超量效果 b4：对方场上有表侧怪兽且所连接区有表侧超量怪兽
	local b4=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) and lg:IsExists(c50277355.lkfilter,1,nil,TYPE_XYZ)
	if b4 then
		-- 若前面已有效果实际适用（res~=0），则中断效果处理以区分不同时
		if res~=0 then Duel.BreakEffect() end
		-- 获取对方场上全部表侧表示怪兽
		local g3=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		local tc2=g3:GetFirst()
		while tc2 do
			-- ●超量：对方场上的全部怪兽的攻击力下降700。
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetValue(-700)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc2:RegisterEffect(e2)
			tc2=g3:GetNext()
		end
	end
end
