--Angelechy Verdict
local s,id,o=GetID()
-- 初始化卡片效果，注册①按「具象天使」数量无效或全除外、②墓地除外送墓并贴额外卡的效果
function s.initial_effect(c)
	-- ①：根据双方场上的表侧表示「具象天使」怪兽数量适用以下效果。●1～4只：选对方场上1张表侧表示的卡使其效果无效。●5只以上：对方场上的卡全部除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。从自己的手卡·场上（表侧表示）选1张「具象天使」卡送去墓地。那之后，可以从自己的额外卡组把1张同名卡不在自己魔法与陷阱区域表侧表示存在的「具象天使」卡当作永续魔法卡在自己的魔法与陷阱区域表侧表示放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价为将墓地的这张卡表侧表示除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选场上原本或当前属于怪兽卡的表侧表示「具象天使」卡
function s.tefilter(c)
	return c:IsSetCard(0x1e2) and c:IsCardType(TYPE_MONSTER) and c:IsFaceup()
end
-- ①效果目标检查：统计双方场上「具象天使」怪兽数并验证对应分歧条件是否满足
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 统计双方场上表侧表示「具象天使」怪兽的数量ct
	local ct=Duel.GetMatchingGroupCount(s.tefilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 获取对方场上可被无效化效果的卡片组sg
	local sg=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	-- 获取对方场上可被除外的卡片组g
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,nil)
	if chk==0 then return ct>0 and ct<5 and sg:GetCount()>0
		or ct>4 and g:GetCount()>0 end
	if ct<5 then
		-- 当场上有少于5只时，设置无效1张卡效果的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,sg,1,0,0)
	else
		-- 当场上有5只以上时，设置将对方场上卡片全部除外的操作信息
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
	end
end
-- ①效果处理：若为1～4只则选对方场上1张卡使其效果无效；若为5只以上则除外对方场上全部可除外的卡
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 重新统计双方场上表侧表示「具象天使」怪兽的数量ct
	local ct=Duel.GetMatchingGroupCount(s.tefilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if ct>0 and ct<5 then
		-- 获取对方场上符合aux.NegateAnyFilter条件的卡片组sg
		local sg=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
		if sg:GetCount()>0 then
			-- 发送提示信息，让玩家选择要无效的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
			local tg=sg:Select(tp,1,1,nil)
			-- 向双方展示被选中要无效的卡
			Duel.HintSelection(tg)
			local sc=tg:GetFirst()
			if not sc:IsCanBeDisabledByEffect(e) then return end
			-- 使与目标卡相关的当前连锁无效化
			Duel.NegateRelatedChain(sc,RESET_TURN_SET)
			-- 使选中的对方场上1张表侧表示卡的效果无效化。
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e2)
			local e3=e2:Clone()
			e3:SetCode(EFFECT_DISABLE_EFFECT)
			e3:SetValue(RESET_TURN_SET)
			sc:RegisterEffect(e3)
			if sc:IsType(TYPE_TRAPMONSTER) then
				local e4=e2:Clone()
				e4:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				sc:RegisterEffect(e4)
			end
		end
	elseif ct>4 then
		-- 获取对方场上可被除外的卡片组g
		local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,nil)
		-- 将对方场上可除外的卡全部表侧表示除外
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end
-- 过滤函数：筛选手卡或场上表侧表示且可送去墓地的「具象天使」卡
function s.tgfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x1e2) and c:IsAbleToGrave()
end
-- 过滤函数：筛选额外卡组中可放置且自己魔陷区没有同名表侧卡的「具象天使」卡
function s.setfilter(c,tp)
	return c:IsSetCard(0x1e2) and not c:IsForbidden()
		and c:CheckUniqueOnField(tp,LOCATION_SZONE)
		-- 检查自己魔法与陷阱区域是否已存在同名表侧表示卡
		and not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_SZONE,0,1,nil,c:GetCode())
end
-- ②效果目标检查：确认自己手卡或场上存在可送去墓地的「具象天使」卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡或场上是否有符合s.tgfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil) end
end
-- ②效果处理：从手卡·场上选1张「具象天使」卡送墓，之后可选将额外卡组1张「具象天使」卡当作永续魔法放置到魔陷区
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示信息，让玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从手卡或自己场上选择1张符合s.tgfilter条件的卡
	local gg=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil)
	if gg:GetCount()==0 then return end
	if gg:IsExists(Card.IsLocation,1,nil,LOCATION_ONFIELD) then
		-- 若所选的卡在场上，向双方展示被选中的卡
		Duel.HintSelection(gg)
	end
	-- 将所选卡送去墓地并确认其已进入墓地，同时检查自己魔陷区是否有空位
	if Duel.SendtoGrave(gg,REASON_EFFECT)~=0 and gg:GetFirst():IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 获取额外卡组中满足s.setfilter条件可放置到魔陷区的卡片组pg
		local pg=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_EXTRA,0,nil,tp)
		-- 若额外卡组有符合条件的卡，则询问玩家是否将其放置到场上
		if pg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			-- 中断当前效果连贯性，使送墓与放置额外卡视为不同时处理
			Duel.BreakEffect()
			-- 发送提示信息，让玩家选择要放置到场上的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
			-- 从自己额外卡组选择1张符合s.setfilter条件的卡
			local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_EXTRA,0,1,1,nil,tp)
			local tc=g:GetFirst()
			if tc then
				-- 将所选卡表侧表示移动放置到自己的魔法与陷阱区域
				Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
				-- 使放置到魔法与陷阱区域的「具象天使」卡当作永续魔法卡使用。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetCode(EFFECT_CHANGE_TYPE)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
				e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
				tc:RegisterEffect(e1)
			end
		end
	end
end
