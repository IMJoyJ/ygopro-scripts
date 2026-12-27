--スターライト・ロード
-- 效果：
-- ①：要让自己场上的卡2张以上破坏的魔法·陷阱·怪兽的效果发动时才能发动。那个效果无效并破坏。那之后，可以把1只「星尘龙」从额外卡组特殊召唤。
function c58120309.initial_effect(c)
	-- 登记此卡效果文本中记载了卡名「星尘龙」（44508094）
	aux.AddCodeList(c,44508094)
	-- ①：要让自己场上的卡2张以上破坏的魔法·陷阱·怪兽的效果发动时才能发动。那个效果无效并破坏。那之后，可以把1只「星尘龙」从额外卡组特殊召唤。（缺陷：第19行误用Duel.IsChainNegatable检查发动可否被无效，与第34行Duel.NegateEffect不匹配）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c58120309.condition)
	e1:SetTarget(c58120309.target)
	e1:SetOperation(c58120309.activate)
	c:RegisterEffect(e1)
end
-- 辅助过滤函数：判断卡片c是否为玩家p场上控制着的卡
function c58120309.filter(c,p)
	return c:GetControler()==p and c:IsOnField()
end
-- 发动条件函数：校验当前连锁ev能否被无效，并通过Duel.GetOperationInfo计算其是否包含破坏自己场上2张以上卡片的操作信息（缺陷：第19行误用IsChainNegatable而非IsChainDisablable）
function c58120309.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷/YGO347】此处用Duel.IsChainNegatable(ev)检查「发动能否被无效」（对应EFFECT_CANNOT_INACTIVATE），但本卡第34行结算调用的是Duel.NegateEffect(ev)使「效果无效」（对应EFFECT_CANNOT_DISEFFECT），两者检查标志不匹配；面对禁止发动无效或禁止效果无效的状态时会误判可否发动/结算，应改用Duel.IsChainDisablable(ev)
	if not Duel.IsChainNegatable(ev) then return false end
	-- 读取当前连锁ev中CATEGORY_DESTROY分类对应的操作信息（是否存在、目标卡组tg、目标数量tc）
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	return ex and tg~=nil and tc+tg:FilterCount(c58120309.filter,nil,tp)-tg:GetCount()>1
end
-- 辅助过滤函数：筛选额外卡组中可被特殊召唤且有可用额外出格的「星尘龙」
function c58120309.sfilter(c,e,tp)
	-- 判断卡片是否为「星尘龙」（44508094）、能否由当前效果正常特殊召唤，以及自己场上是否有可供其从额外卡组出场的怪兽区
	return c:IsCode(44508094) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 发动目标函数：无额外发动前提，登记使ev无效以及在发动源可被破坏且仍与效果相关时将其破坏的操作信息
function c58120309.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记CATEGORY_DISABLE操作信息，预计使触发连锁的卡eg的效果无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若发动源仍在场且可被破坏，登记CATEGORY_DESTROY操作信息，预计破坏触发连锁的卡eg
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果处理函数：使ev的效果无效并破坏发动源后，可自愿从额外卡组特殊召唤1只「星尘龙」
function c58120309.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的效果无效，且确认发动源卡仍与该效果建立联系并成功将其以效果破坏
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)~=0 then
		-- 在自己额外卡组中查找第一只满足条件的「星尘龙」
		local sc=Duel.GetFirstMatchingCard(c58120309.sfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
		-- 若存在可特召的「星尘龙」，询问控制者是否要特殊召唤（aux.Stringid(58120309,0)）
		if sc and Duel.SelectYesNo(tp,aux.Stringid(58120309,0)) then  --"是否要特殊召唤？"
			-- 中断当前效果处理，使之后的特殊召唤与前面的无效并破坏视为不同时处理
			Duel.BreakEffect()
			-- 将选中的「星尘龙」以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
