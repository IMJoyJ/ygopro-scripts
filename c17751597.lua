--烙印断罪
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：包含把怪兽特殊召唤效果的怪兽的效果·魔法·陷阱卡发动时才能发动。需以「阿不思的落胤」为融合素材的融合怪兽从自己场上的表侧表示怪兽之中选1只或者从自己墓地选2只回到额外卡组，那个发动无效并破坏。
-- ②：把墓地的这张卡除外，以「烙印断罪」以外的自己墓地1张「烙印」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
function c17751597.initial_effect(c)
	-- 登记卡片文本中提及了卡号 68468459（「阿不思的落胤」）。
	aux.AddCodeList(c,68468459)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：包含把怪兽特殊召唤效果的怪兽的效果·魔法·陷阱卡发动时才能发动。需以「阿不思的落胤」为融合素材的融合怪兽从自己场上的表侧表示怪兽之中选1只或者从自己墓地选2只回到额外卡组，那个发动无效并破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,17751597)
	e1:SetCondition(c17751597.condition)
	e1:SetTarget(c17751597.target)
	e1:SetOperation(c17751597.operation)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：把墓地的这张卡除外，以「烙印断罪」以外的自己墓地1张「烙印」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,17751597)
	-- 设置发动代价：将墓地的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c17751597.thtg)
	e2:SetOperation(c17751597.thop)
	c:RegisterEffect(e2)
end
-- 检查①效果的发动条件：当前连锁可以被无效，且是怪兽效果或魔法·陷阱卡的发动，并包含特殊召唤效果分类。
function c17751597.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查连锁 ev 的发动能否被无效，不能则无法发动。
	if not Duel.IsChainNegatable(ev) then return false end
	if not re:IsActiveType(TYPE_MONSTER) and not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	return re:IsHasCategory(CATEGORY_SPECIAL_SUMMON)
end
-- 过滤器：筛选场上表侧表示、需以「阿不思的落胤」为融合素材且能回到额外卡组的融合怪兽。
function c17751597.filter1(c)
	-- 判断卡片是否为表侧表示、融合怪兽、素材记述含 68468459（「阿不思的落胤」）且可以回到额外卡组。
	return c:IsFaceup() and c:IsType(TYPE_FUSION) and aux.IsMaterialListCode(c,68468459) and c:IsAbleToExtra()
end
-- 过滤器：筛选墓地中需以「阿不思的落胤」为融合素材且能回到额外卡组的融合怪兽。
function c17751597.filter2(c)
	-- 判断卡片是否为融合怪兽、素材记述含 68468459（「阿不思的落胤」）且可以回到额外卡组。
	return c:IsType(TYPE_FUSION) and aux.IsMaterialListCode(c,68468459) and c:IsAbleToExtra()
end
-- ①效果的发动检查与操作信息设置：确认自己场上有1只满足条件的融合怪兽或墓地有2只满足条件的融合怪兽，并声明无效与破坏信息。
function c17751597.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只满足 filter1 条件的融合怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c17751597.filter1,tp,LOCATION_MZONE,0,1,nil)
		-- 或者检查自己墓地是否存在至少2只满足 filter2 条件的融合怪兽。
		or Duel.IsExistingMatchingCard(c17751597.filter2,tp,LOCATION_GRAVE,0,2,nil) end
	-- 声明当前连锁包含对连锁源 eg 的发动无效（CATEGORY_NEGATE）操作。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若连锁源卡仍与该效果相关联且可破坏，则声明破坏（CATEGORY_DESTROY）操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 子组选择校验函数：选1只时必须位于怪兽区；选2只时两张卡都必须位于墓地。
function c17751597.fselect(sg)
	if #sg==1 then
		return sg:GetFirst():IsLocation(LOCATION_MZONE)
	else
		return sg:GetFirst():IsLocation(LOCATION_GRAVE) and sg:GetNext():IsLocation(LOCATION_GRAVE)
	end
end
-- ①效果处理：合并场上与墓地（经王家长眠之谷过滤）候选融合怪兽，让玩家选出1只场上或2只墓地的融合怪兽回到额外卡组；若全部成功回到额外卡组，则无效该发动并破坏对方卡。（缺陷提示：第60行仅判 #g1==0 and #g2==0，若处理时只剩 #g1==0 且 #g2==1 会导致 SelectSubGroup 返回 nil，从而在第64行 HintSelection 起触发 nil 报错；此外 e1 漏设 CATEGORY_TODECK/CATEGORY_TOEXTRA。）
function c17751597.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区满足 filter1 条件的融合怪兽组 g1。
	local g1=Duel.GetMatchingGroup(c17751597.filter1,tp,LOCATION_MZONE,0,nil)
	-- 获取自己墓地满足 filter2 且不受王家长眠之谷影响的融合怪兽组 g2。
	local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(c17751597.filter2),tp,LOCATION_GRAVE,0,nil)
	if #g1==0 and #g2==0 then return end
	g1:Merge(g2)
	-- 向自己玩家发送选择要返回卡组/额外卡组的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local g=g1:SelectSubGroup(tp,c17751597.fselect,false,1,2)
	-- 对选出的融合怪兽组 g 显示被选中的动画提示。
	Duel.HintSelection(g)
	-- 将选出的融合怪兽组 g 按效果返回额外卡组。（脚本缺陷/YGO402：e1 的 SetCategory 仅包含 CATEGORY_NEGATE+CATEGORY_DESTROY，未包含 CATEGORY_TODECK，且 target 未声明对应 SetOperationInfo；同时前一行 SelectSubGroup 在 #g1==0 且 #g2==1 时可能返回 nil。）
	Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT)
	local fg=g:Filter(Card.IsLocation,nil,LOCATION_EXTRA)
	-- 检查实际回到额外卡组的数量是否与所选数量一致，不一致则中止后续处理。（确认真实脚本缺陷/YGO308：第60行仅判断 #g1==0 and #g2==0 而未判断 #g1==0 and #g2<2，连锁中若墓地只剩1只符合条件的融合怪兽且场上无候选时，SelectSubGroup 会返回 nil，且此处未判空，实际在第64行 HintSelection(g) 起就会直接触发 nil 报错。）
	if #fg~=#g then return end
	-- 使连锁 ev 的发动无效，若成功且对方发动卡仍与效果 re 相关联则进入破坏分支。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因破坏被无效的连锁源卡 eg。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 过滤器：筛选「烙印断罪」以外、卡名含「烙印」（0x15d）、可加入手卡的魔法·陷阱卡。
function c17751597.thfilter(c)
	return not c:IsCode(17751597) and c:IsSetCard(0x15d) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果取对象与检查：验证或选择自己墓地（排除自身）1张满足 thfilter 条件的「烙印」魔陷作为对象，并声明回手卡操作信息。
function c17751597.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c17751597.thfilter(chkc) end
	-- 检查自己墓地（排除自身）是否存在至少1张可作为对象的满足 thfilter 条件的卡。
	if chk==0 then return Duel.IsExistingTarget(c17751597.thfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向自己玩家发送选择要加入手卡的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地（排除自身）选择1张满足 thfilter 条件的卡作为连锁对象。
	local g=Duel.SelectTarget(tp,c17751597.thfilter,tp,LOCATION_GRAVE,0,1,1,e:GetHandler())
	-- 声明当前连锁包含将对象卡 g 加入手卡（CATEGORY_TOHAND）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果处理：获取对象卡，若仍与本效果相关联则加入手卡。
function c17751597.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第一个对象卡 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象卡 tc 加入手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
