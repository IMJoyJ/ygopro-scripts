--融合破棄
-- 效果：
-- 把1张「融合」从手卡丢弃去墓地发动。把融合卡组存在的1只融合怪兽送去墓地，那只融合怪兽记述的1只融合素材怪兽从手卡特殊召唤。这个效果特殊召唤的怪兽在这个回合的结束阶段时送去墓地。
function c49469105.initial_effect(c)
	-- 把1张「融合」从手卡丢弃去墓地发动。把融合卡组存在的1只融合怪兽送去墓地，那只融合怪兽记述的1只融合素材怪兽从手卡特殊召唤。这个效果特殊召唤的怪兽在这个回合的结束阶段时送去墓地。【真实脚本缺陷/YGO402】e1的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写CATEGORY_TOGRAVE（且target中也漏设对应SetOperationInfo），会影响依赖CATEGORY_TOGRAVE进行拦截判定的卡片
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c49469105.cost)
	e1:SetTarget(c49469105.target)
	e1:SetOperation(c49469105.operation)
	c:RegisterEffect(e1)
end
-- 发动代价筛选函数：筛选卡号为24094653（「融合」）、可以丢弃且可以作为代价送去墓地的手卡
function c49469105.cfilter(c)
	return c:IsCode(24094653) and c:IsDiscardable() and c:IsAbleToGraveAsCost()
end
-- 发动代价函数：检查手卡是否存在可丢弃的「融合」，并丢弃1张作为发动代价
function c49469105.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：确认自己手卡存在至少1张满足cfilter的「融合」
	if chk==0 then return Duel.IsExistingMatchingCard(c49469105.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家从手卡选择1张满足cfilter的「融合」以REASON_COST+REASON_DISCARD丢弃去墓地
	Duel.DiscardHand(tp,c49469105.cfilter,1,1,REASON_COST+REASON_DISCARD)
end
-- 融合怪兽筛选函数：筛选属于融合怪兽且卡片组g中存在至少1只记述在其融合素材卡名列表中的怪兽的卡片
function c49469105.filter1(c,g)
	return c:IsType(TYPE_FUSION) and g:IsExists(c49469105.filter2,1,nil,c)
end
-- 融合素材匹配函数：检查怪兽c的卡名是否记述在融合怪兽fc的融合素材列表中
function c49469105.filter2(c,fc)
	-- 调用aux.IsMaterialListCode判断fc是否记述了c的当前卡号作为融合素材
	return aux.IsMaterialListCode(fc,c:GetCode())
end
-- 手卡特召怪兽筛选函数：检查手卡中的怪兽c是否能被当前效果特殊召唤
function c49469105.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果发动检查与操作信息设置：获取手卡可特召怪兽组g，检查自己怪兽区有空位且额外卡组存在可匹配g的融合怪兽
function c49469105.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己手卡中满足spfilter（可被此效果特殊召唤）的全部怪兽组成卡片组g
	local g=Duel.GetMatchingGroup(c49469105.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
	-- 检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己额外卡组是否存在满足filter1（有手卡可特召素材匹配）的融合怪兽
		and Duel.IsExistingMatchingCard(c49469105.filter1,tp,LOCATION_EXTRA,0,1,nil,g) end
	-- 设置当前连锁的CATEGORY_SPECIAL_SUMMON操作信息（位置手卡，数量1）；【缺陷关联】此处还应补充CATEGORY_TOGRAVE（目标位置额外卡组，数量1）以匹配送墓操作
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 效果处理函数：确认怪兽区仍有空位后，从额外卡组选1只符合条件的融合怪兽送去墓地，再从手卡选1只其记述的融合素材怪兽特殊召唤，并为其附加结束阶段送墓的残存效果
function c49469105.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 再次检查自己怪兽区是否仍有空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 重新获取自己手卡中可被当前效果特殊召唤的怪兽组g
	local g=Duel.GetMatchingGroup(c49469105.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
	-- 向自己玩家发送提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从额外卡组选择1只满足filter1的融合怪兽exg
	local exg=Duel.SelectMatchingCard(tp,c49469105.filter1,tp,LOCATION_EXTRA,0,1,1,nil,g)
	if exg:GetCount()>0 then
		-- 以REASON_EFFECT将选中的额外卡组融合怪兽exg送去墓地；【真实脚本缺陷/YGO402】此处执行了Duel.SendtoGrave，但e1的SetCategory未包含CATEGORY_TOGRAVE（且target未设置CATEGORY_TOGRAVE的SetOperationInfo），会导致依赖送墓分类判定的连锁/拦截效果无法正确识别本卡包含送墓处理
		Duel.SendtoGrave(exg,REASON_EFFECT)
		-- 向自己玩家发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:FilterSelect(tp,c49469105.filter2,1,1,nil,exg:GetFirst())
		-- 将选中的融合素材怪兽sg以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		-- 这个效果特殊召唤的怪兽在这个回合的结束阶段时送去墓地。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetOperation(c49469105.tgop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		sg:GetFirst():RegisterEffect(e1,true)
	end
end
-- 结束阶段送墓回调函数：将该残存效果宿主（即被特殊召唤的怪兽）以效果送去墓地
function c49469105.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 以REASON_EFFECT将e:GetHandler()送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT)
end
