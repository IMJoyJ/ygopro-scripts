--花札衛－柳－
-- 效果：
-- ①：自己场上有10星以下的「花札卫」怪兽存在的场合才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己不是「花札卫」怪兽不能召唤·特殊召唤。
-- ②：1回合1次，以自己墓地1只「花札卫」怪兽为对象才能发动。那只怪兽加入卡组洗切。那之后，自己从卡组抽1张。
function c54135423.initial_effect(c)
	-- ①：自己场上有10星以下的「花札卫」怪兽存在的场合才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己不是「花札卫」怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c54135423.spcon)
	e1:SetTarget(c54135423.sptg)
	e1:SetOperation(c54135423.spop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，以自己墓地1只「花札卫」怪兽为对象才能发动。那只怪兽加入卡组洗切。那之后，自己从卡组抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c54135423.target)
	e2:SetOperation(c54135423.operation)
	c:RegisterEffect(e2)
end
-- 过滤函数：判断卡片是否为表侧表示、属于「花札卫」(0xe6)字段且等级在10星以下的怪兽
function c54135423.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe6) and c:IsLevelBelow(10)
end
-- ①效果发动条件：检查自己怪兽区是否存在满足 cfilter 条件的怪兽
function c54135423.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自己场上怪兽区是否存在至少1只10星以下的「花札卫」表侧表示怪兽
	return Duel.IsExistingMatchingCard(c54135423.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果发动检测与信息设置：确认自己怪兽区有空位且自身可以特殊召唤
function c54135423.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己怪兽区是否有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置连锁操作信息：预计将这张卡本身特殊召唤（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：将自身特殊召唤，并在本回合内附加只能召唤·特殊召唤「花札卫」怪兽的限制
function c54135423.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个效果的发动后，直到回合结束时自己不是「花札卫」怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c54135423.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己注册直到回合结束时生效的特殊召唤限制效果 e1
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	-- 向自己注册克隆自 e1 的通常召唤限制效果 e2
	Duel.RegisterEffect(e2,tp)
end
-- 召唤·特殊召唤限制目标函数：禁止召唤或特殊召唤不属于「花札卫」(0xe6)字段的怪兽
function c54135423.splimit(e,c)
	return not c:IsSetCard(0xe6)
end
-- ②效果墓地对象过滤函数（存在缺陷）：仅判定了 IsSetCard(0xe6) 和 IsAbleToDeck()，漏写了 c:IsType(TYPE_MONSTER)，若墓地存在或后续扩充「花札卫」字段魔陷卡会被误选
function c54135423.filter(c)
	-- 【真实脚本缺陷 / YGO264】卡文②明确限定为「花札卫」怪兽，但此处仅判定 c:IsSetCard(0xe6) and c:IsAbleToDeck()，缺少 c:IsType(TYPE_MONSTER)；实际影响是一旦墓地存在「花札卫」字段的魔法·陷阱卡（或通过效果追加该字段的魔陷卡）将被错误视为合法回收对象。正确写法应补充 and c:IsType(TYPE_MONSTER)。
	return c:IsSetCard(0xe6) and c:IsAbleToDeck()
end
-- ②效果取对象函数：确认自己能抽1张卡且墓地有满足 filter 的卡后，选取1张作为对象并设置回卡组与抽卡操作信息
function c54135423.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c54135423.filter(chkc) end
	-- 发动前检查自己当前是否可以效果抽1张卡，且自己墓地是否存在至少1张可作为对象的卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingTarget(c54135423.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择提示：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己墓地选择1张满足 filter 条件的卡作为此效果的对象（受 filter 漏判 TYPE_MONSTER 缺陷影响）
	local g=Duel.SelectTarget(tp,c54135423.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置连锁操作信息：预计将所选对象卡返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
	-- 设置连锁操作信息：预计自己从卡组抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果处理：确认对象仍与效果相关联后将其洗回卡组（同调等回额外），成功返回卡组/额外时中断处理并抽1张卡
function c54135423.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象卡片组
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not tg or tg:FilterCount(Card.IsRelateToEffect,nil,e)~=1 then return end
	-- 将对象卡以洗切方式（SEQ_DECKSHUFFLE）送回持有者卡组（额外怪兽则返回额外卡组）
	Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 获取上一次 SendtoDeck 实际操作成功的卡片组
	local g=Duel.GetOperatedGroup()
	-- 若实际有卡片返回了主卡组，则执行洗切自己卡组的操作
	if g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then Duel.ShuffleDeck(tp) end
	local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_EXTRA)
	if ct==1 then
		-- 中断效果处理，使“回卡组洗切”与“那之后抽1张”视为不同时处理
		Duel.BreakEffect()
		-- 作为效果处理让自己在卡组抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
