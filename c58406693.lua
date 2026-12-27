--不死なる太陽神
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己的墓地·除外状态的1只「拉之翼神龙」怪兽无视召唤条件特殊召唤。这个效果把「拉之翼神龙」特殊召唤的场合，可以再把那只怪兽送去墓地，从额外卡组把1只「拉之翼神龙」怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段送去墓地。
-- ②：自己主要阶段有这张卡在墓地存在的场合，从手卡丢弃1张「太阳神」卡才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 初始化「不死的太阳神」的卡面记载卡名以及①②效果
function s.initial_effect(c)
	-- 记录本卡卡文上记载了「拉之翼神龙」(10000010)
	aux.AddCodeList(c,10000010)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己的墓地·除外状态的1只「拉之翼神龙」怪兽无视召唤条件特殊召唤。这个效果把「拉之翼神龙」特殊召唤的场合，可以再把那只怪兽送去墓地，从额外卡组把1只「拉之翼神龙」怪兽特殊召唤。（真实缺陷[YGO402]：activate中可选分支调用了Duel.SendtoGrave(tc,REASON_EFFECT)把怪兽送去墓地，但e1的SetCategory只设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己主要阶段有这张卡在墓地存在的场合，从手卡丢弃1张「太阳神」卡才能发动。这张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回到手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- 筛选自己墓地或除外状态中表侧表示、卡名包含「拉之翼神龙」(0x1f0)且能无视召唤条件特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1f0) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and c:IsFaceup()
end
-- ①效果发动时的对象检测函数：检查自己怪兽区有空位且墓地或除外区有满足条件的怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地·除外区是否存在至少1张满足spfilter条件的「拉之翼神龙」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 设置当前连锁将从自己墓地·除外区特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- 筛选额外卡组中卡名包含「拉之翼神龙」(0x1f0)、可正常特殊召唤且在指定怪兽离场后仍有可用额外怪兽位置（含主要怪兽区/额外怪兽区）的怪兽
function s.spfilter2(c,e,tp,mc)
	return c:IsSetCard(0x1f0) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查假设mc离场后，从额外卡组特殊召唤该怪兽是否有可用的格子
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- ①效果处理函数：从墓地·除外区选1只「拉之翼神龙」怪兽无视召唤条件特殊召唤；若特召的是「拉之翼神龙」(10000010)，可选将其送墓再从额外卡组特召1只「拉之翼神龙」怪兽；最后对最终特召的怪兽注册结束阶段送墓的永续效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 如果处理时自己主要怪兽区已没有空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示发动玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地·除外区选择1张不受王家长眠之谷阻拦且满足spfilter的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 如果成功选到卡且无视召唤条件以表侧表示特殊召唤成功
	if g:GetCount()>0 and Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)~=0 then
		local fsc=tc
		if tc:IsCode(10000010)
			and tc:IsAbleToGrave()
			-- 检查额外卡组是否存在假设tc离场后可特殊召唤的「拉之翼神龙」怪兽
			and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,tc)
			-- 询问发动玩家是否将刚特殊召唤的「拉之翼神龙」送去墓地并从额外卡组特殊召唤
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否送墓并特殊召唤？"
			-- 插入时点中断，使后续送墓及额外特召视为不同时处理
			Duel.BreakEffect()
			-- 以效果原因把那只「拉之翼神龙」送去墓地并确认其确实进入墓地（真实缺陷[YGO402]：效果处理调用了Duel.SendtoGrave(tc,REASON_EFFECT)，但e1的SetCategory未包含CATEGORY_TOGRAVE，仅声明了CATEGORY_SPECIAL_SUMMON，应补上CATEGORY_TOGRAVE）
			if Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE) then
				-- 提示发动玩家选择要特殊召唤的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				-- 从自己额外卡组选择1张满足spfilter2条件且当前有格子可特召的「拉之翼神龙」怪兽
				local sg=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
				local sc=sg:GetFirst()
				if sc then
					-- 以表侧表示将该额外卡组怪兽特殊召唤到自己场上
					Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
					fsc=sc
				end
			end
		end
		local fid=e:GetHandler():GetFieldID()
		fsc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 这个效果特殊召唤的怪兽在结束阶段送去墓地。②：自己主要阶段有这张卡在墓地存在的场合，从手卡丢弃1张「太阳神」卡才能发动。这张卡加入手卡。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetLabel(fid)
		e1:SetLabelObject(fsc)
		e1:SetCondition(s.tgcon)
		e1:SetOperation(s.tgop)
		-- 将结束阶段送墓的永续效果注册到发动玩家tp上
		Duel.RegisterEffect(e1,tp)
	end
end
-- 结束阶段送墓效果的条件检查：若记录的怪兽已不再带有匹配的标记（如已离场），则自行注销效果并返回false
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(id)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段送墓效果的处理函数：将记录的那只怪兽以效果原因送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 将通过①效果特殊召唤的怪兽在结束阶段以效果原因送去墓地
	Duel.SendtoGrave(e:GetLabelObject(),REASON_EFFECT)
end
-- 筛选手卡中卡名包含「太阳神」(0x1ef)且可以丢弃的卡
function s.cfilter(c)
	return c:IsSetCard(0x1ef) and c:IsDiscardable()
end
-- ②效果的发动代价函数：检查并从手卡丢弃除自身外的1张「太阳神」卡
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡中除这张卡外是否存在至少1张可丢弃的「太阳神」卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 以丢弃代价的原因从手卡选择并丢弃1张满足cfilter条件的「太阳神」卡
	Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
-- ②效果发动时的检测与信息设置：确认这张卡能加入手卡并声明回手操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置当前连锁将这张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果处理函数：若这张卡仍在连锁中且不受王家长眠之谷影响，则将其加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否仍与当前连锁相关联且未被王家长眠之谷阻止从墓地移动
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 以效果原因把这张卡加入持有者手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的这张卡
		Duel.ConfirmCards(1-tp,c)
	end
end
