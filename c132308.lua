--六花のしらひめ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。这张卡从手卡特殊召唤。只要这个效果特殊召唤的这张卡在怪兽区域表侧表示存在，自己不是植物族怪兽不能特殊召唤。
-- ②：自己场上有「六花」怪兽存在，对方把怪兽的效果发动时，让手卡·墓地的这张卡回到卡组，把自己场上1只植物族怪兽解放才能发动。那个发动的效果无效。
function c132308.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己主要阶段才能发动。这张卡从手卡特殊召唤。只要这个效果特殊召唤的这张卡在怪兽区域表侧表示存在，自己不是植物族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,132308)
	e1:SetTarget(c132308.sptg)
	e1:SetOperation(c132308.spop)
	c:RegisterEffect(e1)
	-- ②：自己场上有「六花」怪兽存在，对方把怪兽的效果发动时，让手卡·墓地的这张卡回到卡组，把自己场上1只植物族怪兽解放才能发动。那个发动的效果无效。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e2:SetCountLimit(1,132309)
	e2:SetCondition(c132308.discon)
	e2:SetCost(c132308.discost)
	e2:SetTarget(c132308.distg)
	e2:SetOperation(c132308.disop)
	c:RegisterEffect(e2)
end
-- 定义①效果的目标函数：检查自己怪兽区有空位且手卡中的这张卡可被特殊召唤
function c132308.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己怪兽区至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置连锁操作信息：预计特殊召唤手卡中的这张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数：从手卡特殊召唤自身，成功后给自己附加「只要表侧存在就不能特召植物族以外怪兽」的永续限制
function c132308.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与效果关联，并成功以表侧表示特殊召唤到自己怪兽区
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 只要这个效果特殊召唤的这张卡在怪兽区域表侧表示存在，自己不是植物族怪兽不能特殊召唤。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetAbsoluteRange(tp,1,0)
		e1:SetTarget(c132308.splimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1,true)
	end
end
-- 定义特殊召唤限制函数：禁止特殊召唤非植物族怪兽
function c132308.splimit(e,c)
	return not c:IsRace(RACE_PLANT)
end
-- 定义场上「六花」怪兽筛选函数：表侧表示且卡名字段属于「六花」（0x141）
function c132308.filter(c)
	return c:IsSetCard(0x141) and c:IsFaceup()
end
-- 定义②效果的发动条件函数：对方发动可被无效的怪兽效果，且自己怪兽区存在表侧表示「六花」怪兽
function c132308.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动玩家为对方、连锁 ev 可被无效且发动的是怪兽效果（[防御性建议 / 实际非缺陷 / YGO104] 此处处于 EVENT_CHAINING 回调，据 ocgcore processor.cpp:4286，rp 恒为触发玩家 clit.triggering_player，取值必为 0 或 1 而不会是 PLAYER_NONE，故 rp~=tp 在实际对局中与 rp==1-tp 等价；改写为 rp==1-tp 属防御性规范建议）
	return rp~=tp and Duel.IsChainDisablable(ev) and re:IsActiveType(TYPE_MONSTER)
		-- 继续检查自己怪兽区是否存在至少1只表侧表示「六花」怪兽
		and Duel.IsExistingMatchingCard(c132308.filter,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义解放代价筛选函数：自己场上或对方表侧表示的植物族怪兽（并兼容「六花来来」76869711 允许解放对方表侧怪兽的效果）
function c132308.costfilter(c,tp)
	return (c:IsControler(tp) or c:IsFaceup())
		and (c:IsRace(RACE_PLANT) or c:IsHasEffect(76869711,tp) and c:IsControler(1-tp))
end
-- 定义②效果的发动代价函数：检查并支付将自身回卡组洗切以及解放1只满足条件怪兽的代价
function c132308.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认这张卡可作为代价回到卡组，且存在1只符合条件的怪兽可被解放
	if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() and Duel.CheckReleaseGroup(tp,c132308.costfilter,1,nil,tp) end
	-- 将这张卡展示给对方确认（注：在墓地发动时墓地本身为公开情报，此处 ConfirmCards 属冗余但无害）
	Duel.ConfirmCards(1-tp,e:GetHandler())
	-- 以代价原因（REASON_COST）将这张卡返回卡组并洗牌（SEQ_DECKSHUFFLE）
	Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_COST)
	-- 向发动玩家发送提示信息：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让发动玩家选择1只符合条件的怪兽准备解放
	local g=Duel.SelectReleaseGroup(tp,c132308.costfilter,1,1,nil,tp)
	-- 以代价原因（REASON_COST）解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- 定义②效果的目标函数：必发类代价后无额外条件检查（chk==0 恒返回 true），登记无效连锁操作信息
function c132308.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：预计使触发连锁的卡片效果（eg）无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- 定义②效果的处理函数：使对方发动的怪兽效果无效
function c132308.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使对方连锁 ev 的效果无效
	Duel.NegateEffect(ev)
end
