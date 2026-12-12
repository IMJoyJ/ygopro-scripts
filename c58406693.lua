--不死なる太陽神
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己的墓地·除外状态的1只「拉之翼神龙」怪兽无视召唤条件特殊召唤。这个效果把「拉之翼神龙」特殊召唤的场合，可以再把那只怪兽送去墓地，从额外卡组把1只「拉之翼神龙」怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段送去墓地。
-- ②：自己主要阶段有这张卡在墓地存在的场合，从手卡丢弃1张「太阳神」卡才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 卡片初始化函数：声明记述卡名「拉之翼神龙」，并注册①特殊召唤效果与②墓地回收效果，各限制1回合1次
function s.initial_effect(c)
	-- 记录这张卡的卡名记述了「拉之翼神龙」
	aux.AddCodeList(c,10000010)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己的墓地·除外状态的1只「拉之翼神龙」怪兽无视召唤条件特殊召唤。这个效果把「拉之翼神龙」特殊召唤的场合，可以再把那只怪兽送去墓地，从额外卡组把1只「拉之翼神龙」怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段有这张卡在墓地存在的场合，从手卡丢弃1张「太阳神」卡才能发动。这张卡加入手卡。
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
-- 过滤函数：判断卡片是否为自己墓地或表侧除外状态中可无视召唤条件特殊召唤的「拉之翼神龙」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1f0) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and c:IsFaceup()
end
-- ①效果的发动目标检查：确认自己主要怪兽区有空位且墓地·除外状态存在可特召的「拉之翼神龙」怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己墓地或表侧除外状态存在至少1只符合条件的「拉之翼神龙」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 设置操作信息：宣告将从自己墓地·除外区特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- 过滤函数：判断额外卡组的怪兽是否为在mc离场后仍有位置可特殊召唤的「拉之翼神龙」怪兽
function s.spfilter2(c,e,tp,mc)
	return c:IsSetCard(0x1f0) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查将先特召出来的怪兽送去墓地后，自己场上是否仍有能让该额外怪兽出场的空格
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- ①效果的处理函数：无视召唤条件特召「拉之翼神龙」怪兽，若为「拉之翼神龙」则可选送墓并从额外特召「拉之翼神龙」怪兽，最后为最终特召的怪兽预约结束阶段送墓
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时自己主要怪兽区已无空位，则终止效果处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送选择提示：提示控制者选择要特殊召唤的「拉之翼神龙」怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地或除外状态选择1只不受「王家长眠之谷」影响的可特召「拉之翼神龙」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 无视召唤条件将该怪兽表侧表示特殊召唤到自己场上，并确认特殊召唤成功
	if g:GetCount()>0 and Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)~=0 then
		local fsc=tc
		if tc:IsCode(10000010)
			and tc:IsAbleToGrave()
			-- 检查额外卡组中是否存在将刚特召的「拉之翼神龙」送墓后可特殊召唤的「拉之翼神龙」怪兽
			and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,tc)
			-- 询问控制者是否将刚特召的「拉之翼神龙」送去墓地并从额外卡组特殊召唤
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否送墓并特殊召唤？"
			-- 插入效果中断点，使后续送墓并从额外卡组特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 用效果将刚特殊召唤的「拉之翼神龙」送去墓地，并确认其确实进入墓地
			if Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE) then
				-- 发送选择提示：提示控制者选择要从额外卡组特殊召唤的「拉之翼神龙」怪兽
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				-- 从自己额外卡组选择1只可特殊召唤的「拉之翼神龙」怪兽
				local sg=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
				local sc=sg:GetFirst()
				if sc then
					-- 将选中的额外卡组「拉之翼神龙」怪兽表侧表示特殊召唤到自己场上
					Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
					fsc=sc
				end
			end
		end
		local fid=e:GetHandler():GetFieldID()
		fsc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 这个效果特殊召唤的怪兽在结束阶段送去墓地。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetLabel(fid)
		e1:SetLabelObject(fsc)
		e1:SetCondition(s.tgcon)
		e1:SetOperation(s.tgop)
		-- 为控制者注册结束阶段时自动触发的诱发持续处理，在结束阶段将本效果特殊召唤的怪兽送去墓地
		Duel.RegisterEffect(e1,tp)
	end
end
-- 结束阶段送墓的触发条件检查：核对怪兽的标记ID是否仍一致，若已离场或失效则注销该定时效果
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(id)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段送墓的处理函数：将记录的怪兽以效果送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 用效果将本效果特殊召唤出来的怪兽送去墓地
	Duel.SendtoGrave(e:GetLabelObject(),REASON_EFFECT)
end
-- 过滤函数：判断卡片是否为手卡中可被丢弃的「太阳神」卡
function s.cfilter(c)
	return c:IsSetCard(0x1ef) and c:IsDiscardable()
end
-- ②效果的发动代价函数：从手卡选择并丢弃1张「太阳神」卡
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：确认自己手卡中至少存在1张可丢弃的「太阳神」卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让控制者从手卡选择1张「太阳神」卡作为代价丢弃
	Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
-- ②效果的发动目标检查：确认墓地中的这张卡可以加入手卡并设置操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置操作信息：宣告将墓地中的这张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：确认这张卡仍与连锁相关且不受「王家长眠之谷」阻挡后将其加入手卡并向对方展示
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否仍与当前连锁相关且未受「王家长眠之谷」的效果阻碍
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 用效果将这张卡从墓地加入自己的手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家展示加入手卡的这张卡
		Duel.ConfirmCards(1-tp,c)
	end
end
