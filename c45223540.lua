--沼地の魔道王
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡在手卡存在的场合才能发动。额外卡组1只融合怪兽给对方观看，那只怪兽有卡名记述的1只融合素材怪兽从卡组除外。那之后，这张卡特殊召唤。这个回合，把这个效果特殊召唤的这张卡作为融合素材的场合，可以当作这个效果除外的怪兽的同名卡使用。
local s,id,o=GetID()
-- 卡片初始化函数，注册从手卡发动的起动效果e1（1回合1次）
function s.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：这张卡在手卡存在的场合才能发动。额外卡组1只融合怪兽给对方观看，那只怪兽有卡名记述的1只融合素材怪兽从卡组除外。那之后，这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end
-- 额外卡组融合怪兽筛选函数：筛选卡组中存在其记述卡名的可除外素材怪兽的融合怪兽
function s.ffilter(c,tp)
	-- 判断卡片是否是融合怪兽，且自己卡组存在至少1只符合s.cfilter条件（即被该融合怪兽记述卡名的可除外怪兽）
	return c:IsType(TYPE_FUSION) and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_DECK,0,1,nil,c)
end
-- 卡组融合素材怪兽筛选函数：筛选被目标融合怪兽记述卡名、可被除外且属于怪兽卡的卡片
function s.cfilter(c,tc)
	-- 检查卡片的卡名是否记述于目标融合怪兽tc的融合素材列表中、是否可被除外以及是否为怪兽卡
	return aux.IsMaterialListCode(tc,c:GetCode()) and c:IsAbleToRemove() and c:IsType(TYPE_MONSTER)
end
-- 效果①的发动检查函数：检查主要怪兽区空位、自身可否特殊召唤以及额外卡组是否有满足条件的融合怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己额外卡组是否存在至少1只满足s.ffilter条件的融合怪兽
		and Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_EXTRA,0,1,nil,tp) end
	-- 设置当前连锁的操作信息：预计将这张卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 设置当前连锁的操作信息：预计从自己卡组除外1张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
-- 效果①的处理函数：展示额外卡组融合怪兽，从卡组除外其记述的素材怪兽后特殊召唤自身，并赋予当回合作为融合素材时可当作被除外怪兽同名卡使用的效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己玩家发送选择给对方确认的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 从自己额外卡组选择1只满足条件的融合怪兽
	local tc=Duel.SelectMatchingCard(tp,s.ffilter,tp,LOCATION_EXTRA,0,1,1,nil,tp):GetFirst()
	if tc then
		-- 把选中的融合怪兽给对方玩家观看确认
		Duel.ConfirmCards(1-tp,tc)
		-- 向自己玩家发送选择要除外的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 从自己卡组选择1只被该融合怪兽记述卡名的可除外素材怪兽
		local sg=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_DECK,0,1,1,nil,tc)
		local sc=sg:GetFirst()
		-- 将该素材怪兽表侧表示作为效果除外，确认除外成功且这张卡自身仍与本次连锁有关联
		if sc and Duel.Remove(sc,POS_FACEUP,REASON_EFFECT)~=0 and c:IsRelateToChain()
			-- 将这张卡自身表侧表示特殊召唤到自己场上，并确认特殊召唤成功
			and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- 这个回合，把这个效果特殊召唤的这张卡作为融合素材的场合，可以当作这个效果除外的怪兽的同名卡使用。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,1))  --"「沼地的魔道王」效果适用中"
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_ADD_FUSION_CODE)
			e1:SetProperty(EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_CANNOT_DISABLE)
			-- 【缺陷提示/YGO302】：此处给EFFECT_TYPE_SINGLE单卡永续效果（EFFECT_ADD_FUSION_CODE）设置了SetRange(LOCATION_MZONE)，但未设置EFFECT_FLAG_SINGLE_RANGE标志。经核查ocgcore源码（effect.cpp:64、card.cpp:2593），缺少EFFECT_FLAG_SINGLE_RANGE时引擎不会检查in_range(phandler)，因此这行SetRange(LOCATION_MZONE)实际上不会生效（属无效配置）；虽然e1带有RESET_EVENT+RESETS_STANDARD在离场与变里侧时会自然重置，常规情况下未造成显性Bug，但从机制上应补上EFFECT_FLAG_SINGLE_RANGE或删除无效的SetRange
			e1:SetRange(LOCATION_MZONE)
			e1:SetValue(sc:GetCode())
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			c:RegisterEffect(e1)
		end
	end
end
