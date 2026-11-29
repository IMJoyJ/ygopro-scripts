--Just Flip a Coin
local s,id,o=GetID()
-- 初始化卡片效果：注册本卡的①（发动）以及②效果
function s.initial_effect(c)
	-- ①：自己场上的表侧表示的卡被对方的效果破坏的场合才能发动。宣言硬币的正反面投1次硬币。猜中的场合，从自己墓地把1只怪兽特殊召唤。猜错的场合，从自己墓地把1张陷阱卡在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_COIN+CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被对方的效果破坏的场合，可以从以下效果选择1个发动。●从自己墓地把1只怪兽特殊召唤。●从自己墓地把1张陷阱卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- ①效果的触发过滤条件：原本在自己场上表侧表示存在且被对方效果破坏的卡
function s.sfilter(c,tp,rp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp)
		and c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_ONFIELD) and rp==1-tp
end
-- ①效果的发动条件判断：被破坏的卡片组中存在符合条件的前自己场上表侧表示的卡
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.sfilter,1,nil,tp,rp)
end
-- 过滤条件：可以从墓地特殊召唤的怪兽
function s.rfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 过滤条件：可以从墓地盖放到场上的陷阱卡
function s.setfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- ①效果的目标检查与信息登记：确认自己墓地存在可特召的怪兽或可盖放的陷阱卡，并登记涉及墓地的操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区有空位且墓地存在可特殊召唤的怪兽
	local a=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	-- 检查自己墓地是否存在可盖放的陷阱卡
	local b=Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_GRAVE,0,1,nil)
	if chk==0 then return a or b end
	-- 登记从自己墓地移动1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)
end
-- ①效果的效果处理：宣言正反面并投掷硬币，猜中则从墓地特召1只怪兽，猜错则从墓地盖放1张陷阱卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送「请选择硬币的正反面」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COIN)  --"请选择硬币的正反面"
	-- 让玩家宣言硬币的正反面（正面为0，反面为1）
	local coin=Duel.AnnounceCoin(tp)
	-- 让玩家投掷1次硬币获取结果（正面为1，反面为0）
	local res=Duel.TossCoin(tp,1)
	if coin~=res then
		-- 检查自己怪兽区是否没有可用空位，若无空位则终止处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向自己发送「请选择要特殊召唤的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地选择1只不受王家长眠之谷影响的可特召怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		local tc=g:GetFirst()
		if tc then
			-- 将选择的怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	else
		-- 向自己发送「请选择要盖放的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		-- 从自己墓地选择1张不受王家长眠之谷影响的可盖放陷阱卡
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_GRAVE,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			-- 将选择的陷阱卡盖放到自己场上
			Duel.SSet(tp,tc)
		end
	end
end
-- ②效果的发动条件判断：原本由自己控制的这张卡因对方效果被破坏
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and rp==1-tp and c:IsPreviousControler(tp)
end
-- ②效果的目标检查与选项选择：检查可特召怪兽或可盖放陷阱的条件，让玩家选择选项并登记对应操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区有空位且墓地存在可特殊召唤的怪兽
	local a=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	-- 检查自己墓地是否存在可盖放的陷阱卡
	local b=Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_GRAVE,0,1,nil)
	if chk==0 then return a or b end
	-- 让玩家根据可执行条件在特召怪兽或盖放陷阱卡之间选择1项
	local op=aux.SelectFromOptions(tp,
		{a,aux.Stringid(id,2),1},
		{b,aux.Stringid(id,3),2}
	)
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
		-- 登记从自己墓地特殊召唤1只怪兽的操作信息
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	elseif op==2 then
		e:SetCategory(CATEGORY_SSET)
		-- 登记从自己墓地盖放1张陷阱卡的操作信息
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)
	end
end
-- ②效果的效果处理：根据发动时选择的选项，从墓地特召1只怪兽或盖放1张陷阱卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		-- 检查自己怪兽区是否没有可用空位，若无空位则终止处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向自己发送「请选择要特殊召唤的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地选择1只不受王家长眠之谷影响的可特召怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		local tc=g:GetFirst()
		if tc then
			-- 将选择的怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	elseif e:GetLabel()==2 then
		-- 向自己发送「请选择要盖放的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		-- 从自己墓地选择1张不受王家长眠之谷影响的可盖放陷阱卡
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_GRAVE,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			-- 将选择的陷阱卡盖放到自己场上
			Duel.SSet(tp,tc)
		end
	end
end
